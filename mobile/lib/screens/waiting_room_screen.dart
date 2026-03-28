import 'package:flutter/material.dart';
import '../controllers/online_controller.dart';
import 'game_screen.dart';

class WaitingRoomScreen extends StatefulWidget {
  final OnlineController controller;

  const WaitingRoomScreen({
    super.key,
    required this.controller,
  });

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  List<Map<String, dynamic>> players = [];
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    widget.controller.listenRoom((data) {
      if (!mounted) return;

      setState(() {
        players = widget.controller.players.entries
            .map((e) => {
                  "id": e.key,
                  "name": e.value["name"] ?? "",
                })
            .toList();
      });

      // AUTO PINDAH KE GAME
      if (!_hasNavigated && widget.controller.stage != "waiting") {
        _hasNavigated = true;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameScreen(
              onlineController: widget.controller,
            ),
          ),
        );
      }
    });
  }

  Future<void> startGame() async {
    await widget.controller.startGame();
  }

  @override
  Widget build(BuildContext context) {
    final roomId = widget.controller.roomId ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text("Room: $roomId"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text(
            "Players",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: players.length,
              itemBuilder: (_, i) {
                final p = players[i];

                return ListTile(
                  leading: CircleAvatar(
                    child: Text("${i + 1}"),
                  ),
                  title: Text(
                    p["name"]?.toString() ?? "",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          if (widget.controller.isHost)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: players.length < 3 ? null : startGame,
                child: Text(
                  players.length < 3 ? "Minimal 3 Player" : "Start Game",
                ),
              ),
            ),
        ],
      ),
    );
  }
}