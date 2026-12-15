import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const SenalApp());

class SenalApp extends StatelessWidget {
  const SenalApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0A0E14);
    const surface = Color(0xFF161C28);
    const accent = Color(0xFFFF6A3D);
    const text = Color(0xFFEEF1F6);
    const textDim = Color(0xFF9AA4B5);

    return MaterialApp(
      title: 'Señal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accent,
          surface: surface,
          onSurface: text,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: text),
          bodyLarge: TextStyle(color: text),
        ).apply(bodyColor: text, displayColor: text),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: text,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: text,
            foregroundColor: bg,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
            padding:
                const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: textDim),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

/// Colores compartidos por las pantallas, para no repetirlos.
class AppColors {
  static const bg = Color(0xFF0A0E14);
  static const bg2 = Color(0xFF10151F);
  static const surface = Color(0xFF161C28);
  static const accent = Color(0xFFFF6A3D);
  static const text = Color(0xFFEEF1F6);
  static const textDim = Color(0xFF9AA4B5);
  static const border = Color(0x14FFFFFF);
}
