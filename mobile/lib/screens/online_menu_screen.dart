import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../controllers/online_controller.dart';
import 'waiting_room_screen.dart';

class OnlineMenuScreen extends StatelessWidget {
  const OnlineMenuScreen({super.key});

  void playTap() {
    AudioPlayer().play(AssetSource("sounds/tap.mp3"));
  }

  String generateId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  void createRoom(BuildContext context) {
    playTap();

    final controller = OnlineController();
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nama Kamu"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            hintText: "Masukkan nama",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              playTap();

              final name = nameController.text.trim();
              if (name.isEmpty) return;

              final roomId = generateId();
              final playerId = generateId();

              await controller.createRoom(roomId, playerId, name);

              if (!context.mounted) return;
              Navigator.pop(context); // tutup dialog

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => WaitingRoomScreen(
                    controller: controller,
                  ),
                ),
              );
            },
            child: const Text("Start"),
          )
        ],
      ),
    );
  }

  void joinRoom(BuildContext context) {
    playTap();

    final nameController = TextEditingController();
    final roomController = TextEditingController();
    final controller = OnlineController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Join Room"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: "Masukkan nama",
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: roomController,
              decoration: const InputDecoration(
                hintText: "Masukkan room id",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              playTap();

              final name = nameController.text.trim();
              final roomId = roomController.text.trim();
              final playerId = generateId();

              if (name.isEmpty || roomId.isEmpty) return;

              await controller.joinRoom(roomId, playerId, name);

              if (!context.mounted) return;
              Navigator.pop(context); // tutup dialog

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => WaitingRoomScreen(
                    controller: controller,
                  ),
                ),
              );
            },
            child: const Text("Join"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          onPressed: () {
            playTap();
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "ONLINE MODE",
              style: TextStyle(color: Colors.white, fontSize: 28),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => createRoom(context),
              child: const Text("Create Room"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => joinRoom(context),
              child: const Text("Join Room"),
            ),
          ],
        ),
      ),
    );
  }
}