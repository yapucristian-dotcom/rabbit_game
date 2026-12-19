import 'package:flutter/material.dart';

import '../core/models/game_state.dart';
import '../core/models/match_mode.dart';
import '../theme/rabbit_theme.dart';

class FilaResultadoRabbit {
  const FilaResultadoRabbit({
    required this.nombre,
    required this.slot,
    required this.porcentaje,
    required this.vidas,
    required this.puntaje,
    this.ganador = false,
  });

  final String nombre;
  final int slot;
  final double porcentaje;
  final int vidas;
  final int puntaje;
  final bool ganador;
}

/// Tarjeta de fin de partida: resultado, puntaje y vuelta a la sala.
class RabbitResultadoDialog extends StatelessWidget {
  const RabbitResultadoDialog({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.puntaje,
    required this.filas,
    required this.textoBoton,
    required this.alCerrar,
  });

  final String titulo;
  final String subtitulo;
  final int puntaje;
  final List<FilaResultadoRabbit> filas;
  final String textoBoton;
  final VoidCallback alCerrar;

  factory RabbitResultadoDialog.desdeEstado({
    required GameState estado,
    required String textoBoton,
    required VoidCallback alCerrar,
    List<String> nombres = const [],
    int slotLocal = 0,
  }) {
    final ganador = estado.modo == MatchMode.competitivo ? _ganador(estado) : null;
    final victoria = estado.fase == FasePartida.victoria;
    final titulo = estado.modo == MatchMode.competitivo
        ? (ganador == slotLocal ? '¡VICTORIA!' : 'FIN DE PARTIDA')
        : (victoria ? '¡VICTORIA!' : 'DERROTA');
    final subtitulo = estado.modo == MatchMode.competitivo
        ? 'Ganó ${_nombre(nombres, ganador ?? 0)} con ${_puntos(estado, ganador ?? 0)} pts'
        : (victoria
            ? 'Nivel revelado al ${estado.porcentaje.toStringAsFixed(0)}%'
            : 'Se reveló el ${estado.porcentaje.toStringAsFixed(0)}%');
    final filas = [
      for (final jugador in estado.jugadores)
        FilaResultadoRabbit(
          nombre: _nombre(nombres, jugador.slot),
          slot: jugador.slot,
          porcentaje: jugador.porcentaje,
          vidas: jugador.vidas,
          puntaje: _puntajeJugador(jugador.porcentaje, jugador.vidas),
          ganador: ganador == jugador.slot ||
              (estado.modo == MatchMode.cooperativo && victoria),
        ),
    ]..sort((a, b) => b.puntaje.compareTo(a.puntaje));

    return RabbitResultadoDialog(
      titulo: titulo,
      subtitulo: subtitulo,
      puntaje: estado.modo == MatchMode.competitivo
          ? _puntos(estado, slotLocal)
          : estado.porcentaje.round() * 10,
      filas: filas,
      textoBoton: textoBoton,
      alCerrar: alCerrar,
    );
  }

  static int _puntajeJugador(double porcentaje, int vidas) =>
      porcentaje.round() * 10 + vidas * 25;

  static int _puntos(GameState estado, int slot) {
    for (final jugador in estado.jugadores) {
      if (jugador.slot == slot) {
        return _puntajeJugador(jugador.porcentaje, jugador.vidas);
      }
    }
    return estado.porcentaje.round() * 10;
  }

  static int? _ganador(GameState estado) {
    if (estado.jugadores.isEmpty) {
      return null;
    }
    var mejor = estado.jugadores.first;
    for (final jugador in estado.jugadores.skip(1)) {
      if (jugador.porcentaje > mejor.porcentaje) {
        mejor = jugador;
      }
    }
    return mejor.slot;
  }

  static String _nombre(List<String> nombres, int slot) {
    if (slot >= 0 && slot < nombres.length && nombres[slot].trim().isNotEmpty) {
      return nombres[slot];
    }
    return 'P${slot + 1}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF8FC), Color(0xFFFFF0F7)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFC94D), size: 52),
                  const SizedBox(height: 8),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: RabbitTheme.tinta,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitulo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: RabbitTheme.rosa,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      child: Column(
                        children: [
                          const Text(
                            'PUNTAJE',
                            style: TextStyle(
                              color: RabbitTheme.suave,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Text(
                            '$puntaje',
                            style: const TextStyle(
                              color: RabbitTheme.tinta,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final fila in filas) _Fila(fila: fila),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: alCerrar,
                      style: FilledButton.styleFrom(
                        backgroundColor: RabbitTheme.rosa,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      icon: const Icon(Icons.meeting_room_rounded, size: 20),
                      label: Text(
                        textoBoton,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.fila});

  final FilaResultadoRabbit fila;

  @override
  Widget build(BuildContext context) {
    final color = RabbitTheme.colores[fila.slot % 4];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fila.ganador ? color.withValues(alpha: 0.16) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: color,
                child: Text(
                  '${fila.slot + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fila.nombre,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: RabbitTheme.tinta,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${fila.porcentaje.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: RabbitTheme.tinta,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.favorite_rounded, size: 14, color: RabbitTheme.rosa),
              const SizedBox(width: 2),
              Text(
                '${fila.vidas}',
                style: const TextStyle(
                  color: RabbitTheme.tinta,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${fila.puntaje}',
                style: const TextStyle(
                  color: RabbitTheme.tinta,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
