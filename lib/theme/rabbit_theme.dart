import 'package:flutter/material.dart';

abstract final class RabbitTheme {
  static const fondo = Color(0xFFFFF4FB);
  static const tinta = Color(0xFF4A3358);
  static const suave = Color(0xFF8A7196);
  static const rosa = Color(0xFFFF8FB3);
  static const lila = Color(0xFFC9B6FF);
  static const crema = Color(0xFFFFF8EE);

  static const colores = [
    Color(0xFFFF7F6E),
    Color(0xFF4FC3F7),
    Color(0xFF3DD68C),
    Color(0xFFFFCA28),
  ];

  static ThemeData material() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: rosa,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: fondo,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: tinta,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: tinta,
          fontWeight: FontWeight.w800,
        ),
        bodyMedium: TextStyle(color: tinta),
      ),
    );
  }
}
