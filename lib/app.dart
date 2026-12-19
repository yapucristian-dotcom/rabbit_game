import 'package:flutter/material.dart';

import 'screens/main_menu_screen.dart';
import 'theme/rabbit_theme.dart';

class RabbitApp extends StatelessWidget {
  const RabbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rabbit Panic',
      debugShowCheckedModeBanner: false,
      theme: RabbitTheme.material(),
      home: const MainMenuScreen(),
    );
  }
}

/// Entrada embebida en MiwiChat.
class RabbitPanicShell extends StatelessWidget {
  const RabbitPanicShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: RabbitTheme.material(),
      child: Navigator(
        onGenerateRoute: (settings) {
          return MaterialPageRoute<void>(
            builder: (_) => const MainMenuScreen(comoPaquete: true),
          );
        },
      ),
    );
  }
}
