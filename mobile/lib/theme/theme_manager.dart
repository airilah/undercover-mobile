import 'package:flutter/material.dart';

class GameTheme {
  final Color primary;
  final Color accent;
  final LinearGradient background;

  GameTheme({
    required this.primary,
    required this.accent,
    required this.background,
  });
}

class Themes {
  static final dark = GameTheme(
    primary: Colors.deepPurple,
    accent: Colors.purpleAccent,
    background: const LinearGradient(
      colors: [
        Color(0xFF0F172A),
        Color(0xFF1E1B4B),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  static final neon = GameTheme(
    primary: Colors.cyan,
    accent: Colors.pink,
    background: const LinearGradient(
      colors: [
        Colors.black,
        Colors.cyanAccent,
      ],
    ),
  );
}

// 👉 global current theme
class ThemeManager {
  static GameTheme current = Themes.dark;
}