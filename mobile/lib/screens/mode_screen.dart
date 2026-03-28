import 'package:flutter/material.dart';
import '../widgets/app.button.dart';
import 'online_menu_screen.dart';
import 'offline_screen.dart';

class ModeScreen extends StatelessWidget {
  const ModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Pilih Mode", style: TextStyle(color: Colors.white)),

            const SizedBox(height: 30),

            AppButton(
              text: "🌐 Online Game",
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const OnlineMenuScreen(),
                    transitionsBuilder: (_, anim, __, child) {
                      return FadeTransition(opacity: anim, child: child);
                    },
                  ),
                );
              },
            ),
            AppButton(
              text: "🎮 Offline Game",
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const OfflineScreen(),
                    transitionsBuilder: (_, anim, __, child) {
                      return FadeTransition(opacity: anim, child: child);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}