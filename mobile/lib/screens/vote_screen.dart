import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import '../controllers/game_controller.dart';
import '../controllers/online_controller.dart';
import '../core/game_phase.dart';
import 'result_screen.dart';
import 'clue_screen.dart';

class VoteScreen extends StatefulWidget {
  final GameController? controller; // OFFLINE
  final OnlineController? onlineController; // ONLINE
  final int round;

  const VoteScreen({
    super.key,
    this.controller,
    this.onlineController,
    required this.round,
  });

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  final audio = AudioPlayer();

  String? selected;
  List<String> players = [];

  bool get isOnline => widget.onlineController != null;

  int timeLeft = 20;
  Timer? timer;
  bool hasVoted = false;
  bool isShowingPopup = false;
  bool _handledResult = false;

  @override
  void initState() {
    super.initState();

    if (isOnline) {
      setupOnline();
      startTimer();

      widget.onlineController!.listenRoom((data) async {
        if (!mounted) return;

        final online = widget.onlineController!;

        setupOnline();

        if (isShowingPopup) {
          setState(() {});
          return;
        }

        // tie 2 player => popup info
        if (online.stage == "tie2") {
          isShowingPopup = true;

          final names = online.tiePlayers
              .map((id) => online.players[id]?["name"]?.toString() ?? "")
              .where((name) => name.isNotEmpty)
              .toList();

          await showTiePopup(names);

          if (!mounted) return;
          isShowingPopup = false;
          setState(() {});
          return;
        }

        // revote => reset pilihan + timer
        if (online.stage == "revote") {
          isShowingPopup = true;

          final names = online.tiePlayers
              .map((id) => online.players[id]?["name"]?.toString() ?? "")
              .where((name) => name.isNotEmpty)
              .toList();

          await showTiePopup(names);

          if (!mounted) return;

          setState(() {
            selected = null;
            hasVoted = false;
            timeLeft = 20;
          });

          restartTimer();

          isShowingPopup = false;
          return;
        }

        // result => tampilkan eliminasi sekali saja
        if (online.stage == "result" && !_handledResult) {
          _handledResult = true;
          isShowingPopup = true;
          timer?.cancel();

          final id = online.eliminated;
          final player = online.players[id] ?? {};

          await showEliminationPopup(
            player["name"]?.toString() ?? "Unknown",
            player["role"] == "undercover",
          );

          if (!mounted) return;

          isShowingPopup = false;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ResultScreen(
                round: widget.round,
                controller: widget.controller,
              ),
            ),
          );
          return;
        }

        setState(() {});
      });
    } else {
      setupOffline();
    }
  }

  void setupOffline() {
    players = widget.controller!.players
        .where((p) => !p.eliminated)
        .map((e) => e.name)
        .toList();
  }

  void setupOnline() {
    final online = widget.onlineController!;

    players = online.players.entries
        .where((e) => e.value["eliminated"] == false)
        .map((e) => e.value["name"] as String)
        .toList();
  }

  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      if (timeLeft <= 0) {
        t.cancel();
        autoVote();
      } else {
        setState(() => timeLeft--);
      }
    });
  }

  void restartTimer() {
    timer?.cancel();
    timeLeft = 20;
    startTimer();
  }

  Future<void> autoVote() async {
    if (!isOnline || hasVoted) return;

    final online = widget.onlineController!;
    final myId = online.playerId;
    if (myId == null) return;

    hasVoted = true;

    // auto vote diri sendiri kalau waktu habis
    await online.sendVote(myId);
    await online.processVote();
  }

  void playTap() {
    audio.play(AssetSource("sounds/tap.mp3"));
  }

  Future<void> submitOfflineVote() async {
    if (selected == null) return;

    playTap();

    final controller = widget.controller!;

    final votedPlayer = controller.players.firstWhere(
      (p) => p.name == selected,
    );

    controller.vote(votedPlayer.id);
    controller.nextPhase();

    final eliminatedPlayer = controller.players.firstWhere(
      (p) => p.eliminated,
    );

    await showEliminationPopup(
      eliminatedPlayer.name,
      eliminatedPlayer.isUndercover,
    );

    if (!mounted) return;

    if (controller.engine.phase == GamePhase.result) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            controller: controller,
            round: widget.round,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ClueScreen(
            controller: controller,
            round: 2,
          ),
        ),
      );
    }
  }

  Widget buildClueSummary() {
    if (!isOnline) {
      return const SizedBox.shrink();
    }

    final online = widget.onlineController!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: online.players.entries.map((e) {
        final name = e.value["name"]?.toString() ?? "";
        final clues = online.clues[e.key] ?? [];
        final text = (clues as List).join(" | ");

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            "$name - $text",
            style: const TextStyle(color: Colors.white70),
          ),
        );
      }).toList(),
    );
  }

  Future<void> submitOnlineVote() async {
    if (selected == null) return;

    final online = widget.onlineController!;

    playTap();

    hasVoted = true;
    timer?.cancel();

    final entry = online.players.entries.firstWhere(
      (e) => e.value["name"] == selected,
    );

    await online.sendVote(entry.key);
    await online.processVote();
  }

  Future<void> showEliminationPopup(
    String name,
    bool isUndercover,
  ) async {
    await audio.play(AssetSource("sounds/lose.wav"));

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: const Center(
          child: Text(
            "TERELIMINASI",
            style: TextStyle(color: Colors.red),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Role: ${isUndercover ? "Undercover" : "Civilian"}",
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Lanjut"),
          )
        ],
      ),
    );
  }

  Future<void> showTiePopup(List<String> names) async {
    await audio.play(AssetSource("sounds/tap.mp3"));

    final isTwo = names.length == 2;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: const Center(
          child: Text(
            "TIE VOTE",
            style: TextStyle(color: Colors.amber),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...names.map(
              (n) => Text(
                n,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isTwo
                  ? "⚔️ Lanjut Batu-Gunting-Kertas"
                  : "🔁 Voting akan diulang",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Lanjut"),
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
        title: Text("Voting Round ${widget.round}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          if (isOnline)
            Text(
              "⏱ $timeLeft detik",
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 18,
              ),
            ),
          const SizedBox(height: 10),
          const Text(
            "Rangkuman Clue",
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 10),
          buildClueSummary(),
          const SizedBox(height: 20),
          const Text(
            "Pilih siapa Undercover",
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: players.length,
              itemBuilder: (_, i) {
                final p = players[i];
                final isSelected = selected == p;

                return ListTile(
                  title: Text(
                    p,
                    style: TextStyle(
                      color: isSelected ? Colors.amber : Colors.white,
                    ),
                  ),
                  onTap: hasVoted
                      ? null
                      : () {
                          playTap();
                          setState(() => selected = p);
                        },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              onPressed: selected == null || hasVoted
                  ? null
                  : (isOnline ? submitOnlineVote : submitOfflineVote),
              child: Text(hasVoted ? "Sudah Vote" : "Submit Vote"),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    audio.dispose();
    super.dispose();
  }
}