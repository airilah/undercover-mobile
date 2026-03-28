import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import '../controllers/game_controller.dart';
import '../services/api_service.dart';
import 'vote_screen.dart';

class ClueScreen extends StatefulWidget {
  final GameController? controller; // OFFLINE

  final String? roomCode; // ONLINE
  final String? playerId;

  final int round;

  const ClueScreen({
    super.key,
    this.controller,
    this.roomCode,
    this.playerId,
    required this.round,
  });

  @override
  State<ClueScreen> createState() => _ClueScreenState();
}

class _ClueScreenState extends State<ClueScreen> {
  List<String> order = [];

  // ONLINE ONLY
  int currentIndex = 0;
  int timeLeft = 30;
  Timer? timer;

  final TextEditingController clueController = TextEditingController();
  final audio = AudioPlayer();

  bool get isOnline => widget.roomCode != null;

  // ================= INIT =================
  @override
  void initState() {
    super.initState();

    if (isOnline) {
      fetchPlayersOnline();
    } else {
      setupOffline();
    }
  }

  // ================= SOUND =================
  void playTap() {
    audio.play(AssetSource("sounds/tap.mp3"));
  }

  // ================= OFFLINE =================
  void setupOffline() {
    final players = widget.controller!.players
        .where((p) => !p.eliminated)
        .map((e) => e.name)
        .toList();

    order = List.from(players)..shuffle();
  }

  // ================= ONLINE =================
  void fetchPlayersOnline() async {
    try {
      final res = await ApiService.getRoomState(widget.roomCode!);

      final players = List<String>.from(res["players"]);

      setState(() {
        order = players..shuffle();
      });

      startTimer();
    } catch (e) {
      debugPrint("Error fetchPlayersOnline: $e");
    }
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (timeLeft == 0) {
        t.cancel();
        nextTurn();
      } else {
        setState(() => timeLeft--);
      }
    });
  }

  void sendClueOnline() async {
    final clue = clueController.text;
    if (clue.isEmpty) return;

    await ApiService.sendClue(
      widget.roomCode!,
      widget.playerId!,
      clue,
    );

    clueController.clear();
    nextTurn();
  }

  void nextTurn() {
    if (currentIndex < order.length - 1) {
      setState(() {
        currentIndex++;
        timeLeft = 30;
      });
      startTimer();
    } else {
      goToVoting();
    }
  }

  // ================= NAVIGATION =================
  void goToVoting() {
    playTap();

    timer?.cancel();

    if (isOnline) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VoteScreen(
            controller: widget.controller!,
            round: widget.round,
          ),
        ),
      );
    } else {
      widget.controller!.nextPhase();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VoteScreen(
            controller: widget.controller!,
            round: widget.round,
          ),
        ),
      );
    }
  }

  // ================= OFFLINE UI =================
  Widget buildOfflineUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 20),

        Text(
          "Clue Round ${widget.round}",
          style: const TextStyle(
              color: Colors.white, fontSize: 24),
        ),

        const SizedBox(height: 10),

        const Text(
          "Urutan pemain:",
          style: TextStyle(color: Colors.white70),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: ListView.builder(
            itemCount: order.length,
            itemBuilder: (_, i) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple,
                  child: Text("${i + 1}"),
                ),
                title: Text(
                  order[i],
                  style: const TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: goToVoting,
            child: Text(
              "Masuk Voting Round ${widget.round}",
            ),
          ),
        )
      ],
    );
  }

  // ================= ONLINE UI =================
  Widget buildOnlineUI() {
    final currentPlayer =
        order.isNotEmpty ? order[currentIndex] : "";

    final isMyTurn = currentPlayer == widget.playerId;

    return Column(
      children: [
        const SizedBox(height: 20),

        Text(
          "Giliran: $currentPlayer",
          style: const TextStyle(color: Colors.white),
        ),

        const SizedBox(height: 10),

        Text(
          "Waktu: $timeLeft detik",
          style: const TextStyle(color: Colors.amber),
        ),

        const SizedBox(height: 20),

        if (isMyTurn)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                TextField(
                  controller: clueController,
                  decoration: const InputDecoration(
                    hintText: "Masukkan clue",
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: sendClueOnline,
                  child: const Text("Kirim Clue"),
                ),
              ],
            ),
          )
        else
          const Text(
            "Menunggu pemain lain...",
            style: TextStyle(color: Colors.white70),
          ),

        const SizedBox(height: 20),

        Expanded(
          child: ListView.builder(
            itemCount: order.length,
            itemBuilder: (_, i) {
              return ListTile(
                leading: CircleAvatar(
                  child: Text("${i + 1}"),
                ),
                title: Text(
                  order[i],
                  style: TextStyle(
                    color: i == currentIndex
                        ? Colors.amber
                        : Colors.white,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: Text("Clue Round ${widget.round}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: isOnline ? buildOnlineUI() : buildOfflineUI(),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    audio.dispose();
    super.dispose();
  }
}