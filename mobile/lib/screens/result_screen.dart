import 'package:flutter/material.dart';
import '../controllers/game_controller.dart';
import '../controllers/online_controller.dart';
import 'reveal_screen.dart';
import 'waiting_room_screen.dart';
import 'podium_screen.dart';

class ResultScreen extends StatefulWidget {
  final GameController? controller;
  final OnlineController? onlineController;
  final int round;

  const ResultScreen({
    super.key,
    this.controller,
    this.onlineController,
    required this.round,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool get isOnline => widget.onlineController != null;

  OnlineController get online => widget.onlineController!;
  GameController get offline => widget.controller!;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    if (isOnline) {
      online.listenRoom((data) {
        if (!mounted || _navigated) return;

        if (online.stage == "waiting") {
          _navigated = true;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => WaitingRoomScreen(controller: online),
            ),
            (route) => false,
          );
          return;
        }

        if (online.stage == "finished") {
          _navigated = true;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => PodiumScreen(
                players: online.getScoreboard(),
              ),
            ),
            (route) => false,
          );
          return;
        }

        setState(() {});
      });
    }
  }

  String getWinnerText() {
    if (isOnline) {
      final eliminatedId = online.eliminated;
      final eliminatedPlayer = online.players[eliminatedId];

      if (eliminatedPlayer == null) return "Round selesai";

      final isUndercover = eliminatedPlayer["role"] == "undercover";
      return isUndercover ? "Civilian Menang" : "Undercover Menang";
    }

    final undercover = offline.players.firstWhere((p) => p.isUndercover);
    return undercover.eliminated ? "Civilian Menang" : "Undercover Menang";
  }

  String getCivilianWord() {
    if (isOnline) {
      for (final p in online.players.values) {
        if (p["role"] == "civilian") {
          return p["word"]?.toString() ?? "-";
        }
      }
      return "-";
    }

    final player = offline.players.firstWhere(
      (p) => !p.isUndercover,
      orElse: () => offline.players.first,
    );
    return player.word;
  }

  String getUndercoverWord() {
    if (isOnline) {
      for (final p in online.players.values) {
        if (p["role"] == "undercover") {
          return p["word"]?.toString() ?? "-";
        }
      }
      return "-";
    }

    final player = offline.players.firstWhere(
      (p) => p.isUndercover,
      orElse: () => offline.players.first,
    );
    return player.word;
  }

  List<Map<String, dynamic>> getScoreboard() {
    if (isOnline) return online.getScoreboard();

    final list = offline.players.map((p) {
      return {
        "id": p.id,
        "name": p.name,
        "score": p.score,
        "role": p.isUndercover ? "undercover" : "civilian",
      };
    }).toList();

    list.sort((a, b) => (b["score"] as int).compareTo(a["score"] as int));
    return list;
  }

  Future<void> onNextRound() async {
    if (isOnline) {
      if (!online.isHost) return;
      await online.nextRound();
      return;
    }

    offline.nextRound();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RevealScreen(controller: offline),
      ),
    );
  }

  Future<void> onResetScore() async {
    if (isOnline) {
      if (!online.isHost) return;
      await online.resetScores();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Score online berhasil direset")),
      );
      setState(() {});
      return;
    }

    offline.resetScore();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Score berhasil direset")),
    );

    setState(() {});
  }

  Future<void> onFinish() async {
    final scores = getScoreboard();

    if (isOnline) {
      if (online.isHost) {
        await online.finishGame();
      } else {
        await online.leaveRoom();

        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => PodiumScreen(players: scores),
          ),
          (route) => false,
        );
      }
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => PodiumScreen(players: scores),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scores = getScoreboard();

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text("Hasil Round ${widget.round}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              getWinnerText(),
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: Colors.white10,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Kata Civilian: ${getCivilianWord()}",
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Kata Undercover: ${getUndercoverWord()}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Scoreboard",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: scores.length,
                itemBuilder: (_, i) {
                  final p = scores[i];
                  return Card(
                    color: Colors.white10,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.deepPurple,
                        child: Text("${i + 1}"),
                      ),
                      title: Text(
                        p["name"]?.toString() ?? "",
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        "Role: ${p["role"]}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: Text(
                        "${p["score"]} pts",
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            if (!isOnline || online.isHost)
              ElevatedButton(
                onPressed: onNextRound,
                child: const Text("Next Round"),
              ),
            const SizedBox(height: 8),
            if (!isOnline || online.isHost)
              ElevatedButton(
                onPressed: onResetScore,
                child: const Text("Reset Score"),
              ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: onFinish,
              child: const Text("Selesai"),
            ),
          ],
        ),
      ),
    );
  }
}