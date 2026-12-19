import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/game_config.dart';
import '../core/events/game_event.dart';
import '../core/models/match_mode.dart';
import '../core/session/game_session.dart';
import '../core/session/local_game_session.dart';
import '../game/audio/audio_settings.dart';
import '../game/audio/sfx_controller.dart';
import '../game/rabbit_flame_game.dart';
import '../theme/rabbit_theme.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.sesion,
    this.comoPaquete = false,
    this.slotLocal = 0,
    this.onSalir,
    this.textoSalir = 'Volver',
  });

  final GameSession sesion;
  final bool comoPaquete;
  final int slotLocal;
  final VoidCallback? onSalir;
  final String textoSalir;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final RabbitFlameGame _juego;
  final _sfx = SfxController();
  Timer? _reloj;
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    _juego = RabbitFlameGame(widget.sesion, comoPaquete: widget.comoPaquete);
    widget.sesion.addListener(_alCambiar);
    _sfx.preparar(comoPaquete: widget.comoPaquete).then((_) => _sfx.iniciarMusica());
    if (widget.sesion is LocalGameSession) {
      _reloj = Timer.periodic(
        const Duration(milliseconds: 1000 ~/ GameConfig.ticksPorSegundo),
        (_) => widget.sesion.apply(const TickPartida()),
      );
    }
  }

  @override
  void dispose() {
    _reloj?.cancel();
    widget.sesion.removeListener(_alCambiar);
    _sfx.detenerMusica();
    _foco.dispose();
    super.dispose();
  }

  void _alCambiar() {
    _sfx.mirar(widget.sesion.state);
    if (mounted) {
      setState(() {});
    }
  }

  void _dir(Direccion direccion) {
    widget.sesion.apply(CambiarDireccion(slot: widget.slotLocal, direccion: direccion));
  }

  @override
  Widget build(BuildContext context) {
    final estado = widget.sesion.state;
    return Scaffold(
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _foco,
          autofocus: true,
          onKeyEvent: (event) {
            if (event is! KeyDownEvent) {
              return;
            }
            final tecla = event.logicalKey;
            if (tecla == LogicalKeyboardKey.arrowUp || tecla == LogicalKeyboardKey.keyW) {
              _dir(Direccion.arriba);
            } else if (tecla == LogicalKeyboardKey.arrowDown || tecla == LogicalKeyboardKey.keyS) {
              _dir(Direccion.abajo);
            } else if (tecla == LogicalKeyboardKey.arrowLeft || tecla == LogicalKeyboardKey.keyA) {
              _dir(Direccion.izquierda);
            } else if (tecla == LogicalKeyboardKey.arrowRight || tecla == LogicalKeyboardKey.keyD) {
              _dir(Direccion.derecha);
            }
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: widget.onSalir ?? () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        '${estado.porcentaje.toStringAsFixed(0)}%  ·  ${estado.segundosRestantes}s',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        AudioSettings.instance.toggle();
                        if (AudioSettings.instance.muted) {
                          _sfx.detenerMusica();
                        } else {
                          _sfx.iniciarMusica();
                        }
                        setState(() {});
                      },
                      icon: Icon(
                        AudioSettings.instance.muted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: GameWidget(game: _juego),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final jugador in estado.jugadores)
                      Chip(
                        backgroundColor: RabbitTheme.colores[jugador.slot % 4].withValues(alpha: 0.25),
                        label: Text(
                          'P${jugador.slot + 1}  ${jugador.vidas}♥  ${jugador.porcentaje.toStringAsFixed(0)}%'
                          '${jugador.conEscudo(estado.tick) ? '  escudo' : ''}',
                        ),
                      ),
                  ],
                ),
              ),
              _Pad(onDir: _dir),
              if (estado.fase != FasePartida.jugando)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    children: [
                      Text(
                        estado.fase == FasePartida.victoria ? '¡Nivel revelado!' : 'Se acabó la partida',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                      ),
                      TextButton(
                        onPressed: widget.onSalir ?? () => Navigator.of(context).pop(),
                        child: Text(widget.textoSalir),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({required this.onDir});

  final ValueChanged<Direccion> onDir;

  @override
  Widget build(BuildContext context) {
    Widget boton(IconData icono, Direccion dir) {
      return IconButton.filled(
        onPressed: () => onDir(dir),
        icon: Icon(icono),
        style: IconButton.styleFrom(backgroundColor: RabbitTheme.lila),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          boton(Icons.keyboard_arrow_up_rounded, Direccion.arriba),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              boton(Icons.keyboard_arrow_left_rounded, Direccion.izquierda),
              const SizedBox(width: 48),
              boton(Icons.keyboard_arrow_right_rounded, Direccion.derecha),
            ],
          ),
          boton(Icons.keyboard_arrow_down_rounded, Direccion.abajo),
        ],
      ),
    );
  }
}
