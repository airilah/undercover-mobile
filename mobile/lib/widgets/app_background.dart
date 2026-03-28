import 'package:flutter/material.dart';
import '../theme/theme_manager.dart';

class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeManager.current;

    return Container(
      decoration: BoxDecoration(
        gradient: theme.background,
      ),
      child: child,
    );
  }
}