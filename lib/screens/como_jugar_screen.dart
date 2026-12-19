import 'package:flutter/material.dart';

class ComoJugarScreen extends StatelessWidget {
  const ComoJugarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cómo se juega')),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'Muévete por el borde seguro y entra a la zona cubierta dejando un trazo.\n\n'
          'Vuelve a una zona segura para cerrar el trazo y revelar el lado donde no está el gato jefe.\n\n'
          'Si un gatito toca tu trazo, pierdes una vida. Llega al 80% para ganar.\n\n'
          'La zanahoria acelera, el corazón da una vida, el reloj congela y la estrella protege.',
          style: TextStyle(fontSize: 16, height: 1.4),
        ),
      ),
    );
  }
}
