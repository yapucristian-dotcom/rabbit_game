import 'package:flutter/material.dart';

import '../core/models/match_mode.dart';
import '../core/session/local_game_session.dart';
import '../theme/rabbit_theme.dart';
import 'game_screen.dart';

class ElegirPartidaLocal extends StatefulWidget {
  const ElegirPartidaLocal({super.key, this.comoPaquete = false});

  final bool comoPaquete;

  @override
  State<ElegirPartidaLocal> createState() => _ElegirPartidaLocalState();
}

class _ElegirPartidaLocalState extends State<ElegirPartidaLocal> {
  int _jugadores = 1;
  MatchMode _modo = MatchMode.cooperativo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Partida local')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Jugadores', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final n in [1, 2, 3, 4])
                  ChoiceChip(
                    label: Text('$n'),
                    selected: _jugadores == n,
                    onSelected: (_) => setState(() => _jugadores = n),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Modo', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Cooperativo'),
                  selected: _modo == MatchMode.cooperativo,
                  onSelected: (_) => setState(() => _modo = MatchMode.cooperativo),
                ),
                ChoiceChip(
                  label: const Text('Competitivo'),
                  selected: _modo == MatchMode.competitivo,
                  onSelected: (_) => setState(() => _modo = MatchMode.competitivo),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _jugadores == 1
                  ? 'Juegas solo contra los gatitos.'
                  : 'El conejo 1 usa las flechas. El resto de conejos juega solo.',
              style: const TextStyle(color: RabbitTheme.suave),
            ),
            const Spacer(),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () {
                  final sesion = LocalGameSession(
                    asientos: [
                      for (var i = 0; i < _jugadores; i++)
                        AsientoPartida(slot: i, esBot: i > 0),
                    ],
                    modo: _modo,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GameScreen(
                        sesion: sesion,
                        comoPaquete: widget.comoPaquete,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(backgroundColor: RabbitTheme.rosa),
                child: const Text('EMPEZAR', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
