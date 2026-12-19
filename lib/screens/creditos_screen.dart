import 'package:flutter/material.dart';

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créditos')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Rabbit Panic\n\nConejitos, gatitos y picnic originales.\nHecho con Flutter y Flame.',
          style: TextStyle(fontSize: 16, height: 1.4),
        ),
      ),
    );
  }
}
