import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/game_config.dart';
import '../core/events/game_event.dart';
import '../core/models/match_mode.dart';
import '../core/session/game_session.dart';
import '../game/audio/audio_settings.dart';
import '../game/audio/sfx_controller.dart';
import '../game/rabbit_flame_game.dart';
import '../theme/rabbit_theme.dart';
import 'rabbit_resultado_dialog.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.sesion,
    this.comoPaquete = false,
    this.slotLocal = 0,
    this.onSalir,
    this.textoSalir = 'Volver',
    this.nombres = const [],
  });

  final GameSession sesion;
  final bool comoPaquete;
  final int slotLocal;
  final VoidCallback? onSalir;
  final String textoSalir;
  final List<String> nombres;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final RabbitFlameGame _juego;
  final _sfx = SfxController();
  Timer? _reloj;
  final _foco = FocusNode();
  bool _resultadoMostrado = false;
  DateTime? _ultimoPulso;
  String _hud = '';

  @override
  void initState() {
    super.initState();
    _juego = RabbitFlameGame(
      widget.sesion,
      comoPaquete: widget.comoPaquete,
      slotLocal: widget.slotLocal,
    );
    widget.sesion.addListener(_alCambiar);
    _sfx.preparar(comoPaquete: widget.comoPaquete).then((_) => _sfx.iniciarMusica());
    _reloj = Timer.periodic(
      const Duration(milliseconds: 1000 ~/ GameConfig.ticksPorSegundo),
      (_) => _pulsar(),
    );
  }

  @override
  void dispose() {
    _reloj?.cancel();
    widget.sesion.removeListener(_alCambiar);
    _sfx.detenerMusica();
    _foco.dispose();
    super.dispose();
  }

  void _pulsar() {
    const pasoMs = 1000 ~/ GameConfig.ticksPorSegundo;
    final ahora = DateTime.now();
    _ultimoPulso ??= ahora;
    var pasos = ahora.difference(_ultimoPulso!).inMilliseconds ~/ pasoMs;
    if (pasos <= 0) {
      return;
    }
    if (pasos > 4) {
      pasos = 4;
    }
    _ultimoPulso = _ultimoPulso!.add(Duration(milliseconds: pasos * pasoMs));
    for (var i = 0; i < pasos; i++) {
      widget.sesion.apply(const TickPartida());
    }
  }

  void _alCambiar() {
    _sfx.mirar(widget.sesion.state);
    final estado = widget.sesion.state;
    final hud = [
      estado.fase.name,
      estado.porcentaje.toStringAsFixed(0),
      estado.segundosRestantes,
      for (final jugador in estado.jugadores) '${jugador.vidas}:${jugador.vivo}:${jugador.porcentaje.toStringAsFixed(0)}',
    ].join('|');
    if (mounted && hud != _hud) {
      _hud = hud;
      setState(() {});
    }
    _talVezMostrarResultado();
  }

  void _talVezMostrarResultado() {
    if (_resultadoMostrado || widget.sesion.state.fase == FasePartida.jugando) {
      return;
    }
    _resultadoMostrado = true;
    _sfx.detenerMusica();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogo) => RabbitResultadoDialog.desdeEstado(
          estado: widget.sesion.state,
          textoBoton: widget.textoSalir,
          nombres: widget.nombres,
          slotLocal: widget.slotLocal,
          alCerrar: () {
            Navigator.of(dialogo).pop();
            final salir = widget.onSalir;
            if (salir != null) {
              salir();
            } else if (mounted) {
              Navigator.of(context).pop();
            }
          },
        ),
      );
    });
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
              PadDireccion(onDir: _dir),
            ],
          ),
        ),
      ),
    );
  }
}

class PadDireccion extends StatelessWidget {
  const PadDireccion({super.key, required this.onDir});

  final ValueChanged<Direccion> onDir;

  @override
  Widget build(BuildContext context) {
    Widget boton(IconData icono, Direccion dir) {
      return IconButton.filled(
        onPressed: () {
          HapticFeedback.lightImpact();
          onDir(dir);
        },
        icon: Icon(icono, size: 38),
        style: IconButton.styleFrom(
          backgroundColor: RabbitTheme.lila,
          minimumSize: const Size(68, 68),
          fixedSize: const Size(68, 68),
          padding: EdgeInsets.zero,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          boton(Icons.keyboard_arrow_up_rounded, Direccion.arriba),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              boton(Icons.keyboard_arrow_left_rounded, Direccion.izquierda),
              const SizedBox(width: 56),
              boton(Icons.keyboard_arrow_right_rounded, Direccion.derecha),
            ],
          ),
          const SizedBox(height: 6),
          boton(Icons.keyboard_arrow_down_rounded, Direccion.abajo),
        ],
      ),
    );
  }
}
