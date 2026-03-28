import 'package:flutter/material.dart';
import '../controllers/game_controller.dart';
import '../controllers/online_controller.dart';
import '../core/game_phase.dart';
import 'vote_screen.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final OnlineController? onlineController; // ONLINE
  final GameController? controller; // OFFLINE

  const GameScreen({
    super.key,
    this.onlineController,
    this.controller,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool get isOnline => widget.onlineController != null;

  final TextEditingController clueController = TextEditingController();

  OnlineController get online => widget.onlineController!;
  GameController get offline => widget.controller!;

  @override
  void initState() {
    super.initState();

    if (isOnline) {
      online.listenRoom((data) {
        if (!mounted) return;
        setState(() {});
      });
    }
  }

  // ================= CLUE =================
  Widget buildClueUI() {
    if (isOnline) {
      return Column(
        children: [
          Text(
            "Clue Round ${online.round} (Putaran ${online.clueTurn})",
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            online.isMyTurn ? "Giliran Kamu" : "Menunggu ${online.currentTurn}",
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 10),
          if (online.isMyTurn)
            Column(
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
                  onPressed: () async {
                    final clue = clueController.text.trim();
                    if (clue.isEmpty) return;

                    await online.sendClue(clue);
                    clueController.clear();
                    await online.nextTurn();
                  },
                  child: const Text("Kirim Clue"),
                ),
              ],
            )
          else
            const Text(
              "Menunggu pemain lain memberi clue.",
              style: TextStyle(color: Colors.white70),
            ),
        ],
      );
    }

    // ================= OFFLINE =================
    return Column(
      children: [
        const Text(
          "Clue Round",
          style: TextStyle(color: Colors.white),
        ),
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
          onPressed: () {
            final clue = clueController.text.trim();
            if (clue.isEmpty) return;

            offline.submitClue(clue);
            clueController.clear();

            offline.nextPhase();
            setState(() {});
          },
          child: const Text("Submit Clue"),
        ),
      ],
    );
  }

  // ================= VOTE =================
  Widget buildVoteUI() {
    if (isOnline) {
      return ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VoteScreen(
                onlineController: online,
                round: online.round,
              ),
            ),
          );
        },
        child: const Text("Masuk Voting"),
      );
    }

    return VoteScreen(
      controller: offline,
      round: offline.engine.phase.index,
    );
  }

  // ================= RESULT =================
  Widget buildResultUI() {
    if (isOnline) {
      return Column(
        children: [
          const Text(
            "Round Selesai",
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            online.eliminated.isEmpty
                ? "Belum ada pemain tereliminasi"
                : "Player tereliminasi: ${online.players[online.eliminated]?["name"] ?? "-"}",
            style: const TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              // nanti lanjut next round online
            },
            child: const Text("Next Round"),
          ),
        ],
      );
    }

    return ResultScreen(
      controller: offline,
      round: offline.engine.phase.index,
    );
  }

  // ================= BODY =================
  Widget buildBody() {
    if (isOnline) {
      if (online.stage.contains("clue")) return buildClueUI();
      if (online.stage.contains("vote")) return buildVoteUI();
      if (online.stage.contains("result")) return buildResultUI();

      return const Text(
        "Menunggu game dimulai...",
        style: TextStyle(color: Colors.white70),
      );
    }

    final phase = offline.engine.phase;

    switch (phase) {
      case GamePhase.clueRound1:
      case GamePhase.clueRound2:
        return buildClueUI();

      case GamePhase.votingRound1:
      case GamePhase.votingRound2:
        return buildVoteUI();

      case GamePhase.result:
        return buildResultUI();

      default:
        return const Text(
          "Game belum dimulai",
          style: TextStyle(color: Colors.white70),
        );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final role = isOnline
        ? online.getMyRole()
        : (offline.players.first.isUndercover ? "undercover" : "civilian");

    final word = isOnline ? online.getMyWord() : "???";

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purpleAccent.withOpacity(0.5),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "ROLE",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "WORD",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Text(
                  word,
                  style: const TextStyle(
                    fontSize: 32,
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                buildBody(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    clueController.dispose();
    super.dispose();
  }
}