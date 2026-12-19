import 'package:flutter/material.dart';

import '../game/audio/audio_settings.dart';
import '../game/audio/sfx_controller.dart';
import '../theme/rabbit_theme.dart';
import 'creditos_screen.dart';
import 'como_jugar_screen.dart';
import 'elegir_partida_local.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key, this.comoPaquete = false});

  final bool comoPaquete;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                'Rabbit Panic',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 36),
              ),
              const SizedBox(height: 8),
              const Text(
                'Revela el picnic antes de que los gatitos te alcancen.',
                textAlign: TextAlign.center,
                style: TextStyle(color: RabbitTheme.suave, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              _BotonMenu(
                texto: 'JUGAR',
                onTap: () {
                  SfxController().tocarTap();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ElegirPartidaLocal(comoPaquete: comoPaquete),
                    ),
                  );
                },
              ),
              _BotonMenu(
                texto: 'CÓMO SE JUEGA',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ComoJugarScreen()),
                ),
              ),
              _BotonMenu(
                texto: 'SONIDO',
                onTap: () {
                  AudioSettings.instance.toggle();
                },
              ),
              _BotonMenu(
                texto: 'CRÉDITOS',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CreditosScreen()),
                ),
              ),
              _BotonMenu(
                texto: 'SALIR',
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonMenu extends StatelessWidget {
  const _BotonMenu({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 52,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: RabbitTheme.rosa,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}
