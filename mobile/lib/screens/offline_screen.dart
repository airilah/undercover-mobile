import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../controllers/offline_controller.dart';
import 'game_screen.dart';

import 'reveal_screen.dart';



class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  final controller = OfflineController();

  final nameController = TextEditingController();
  final countController = TextEditingController();

  String error = "";

  Future<void> playSound(String soundPath) async {
    final audioPlayer = AudioPlayer();
    await audioPlayer.play(AssetSource(soundPath));
  }

  void startGame() {
    final namesInput = nameController.text.trim();

    if (namesInput.isEmpty) {
      setState(() => error = "Masukkan nama pemain!");
      return;
    }

    final names = namesInput.split(",").map((e) => e.trim()).toList();

    if (names.length < 3) {
      setState(() => error = "Minimal 3 pemain!");
      return;
    }

    controller.setupOffline(namesInput);
    controller.startGame();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RevealScreen(controller: controller),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Offline Mode"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Masukkan Nama Pemain",
              style: TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Contoh: Player1, Player2, Player3, Player4",
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 10),

            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: Colors.red)),

            const SizedBox(height: 20),

            // PREVIEW PLAYER
            if (nameController.text.isNotEmpty)
              Expanded(
                child: ListView(
                  children: nameController.text
                      .split(",")
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .map(
                        (name) => ListTile(
                          leading: const Icon(Icons.person,
                              color: Colors.white),
                          title: Text(
                            name,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

            const SizedBox(height: 10),

            // START BUTTON
            GestureDetector(
              onTap: () {
                startGame();
                playSound("sounds/tap.mp3");
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.green, Colors.teal],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    "Start Game",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

