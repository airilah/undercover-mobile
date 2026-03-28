import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:audioplayers/audioplayers.dart';

import '../controllers/game_controller.dart';
import 'clue_screen.dart';

class RevealScreen extends StatefulWidget {
  final GameController controller;

  const RevealScreen({super.key, required this.controller});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  int index = 0;

  List<List<String>> pairs = [];

  bool isLoading = true;

  final audio = AudioPlayer();

  late String category;
  late String civWord;
  late String underWord;

  @override
  void initState() {
    super.initState();
    initGame();
  }

  // ================= LOAD WORD =================
  Future<void> loadWords() async {
    final data = await rootBundle.loadString('assets/words.txt');

    final lines = data.split('\n');

    pairs = lines
        .map((e) => e.split('|'))
        .where((e) => e.length >= 3)
        .toList();
  }

  // ================= INIT =================
  Future<void> initGame() async {
    await loadWords();
    setup();

    setState(() {
      isLoading = false;
    });
  }

  void setup() {
    final random = Random();

    final pair = pairs[random.nextInt(pairs.length)];

    category = pair[0];
    civWord = pair[1];
    underWord = pair[2];

    final players = widget.controller.players;

    // 🔥 RESET ROLE + WORD
    for (var p in players) {
      p.isUndercover = false;
      p.word = "";
    }

    final undercoverPlayer = players[random.nextInt(players.length)];

    for (var p in players) {
      if (p == undercoverPlayer) {
        p.isUndercover = true;
        p.word = underWord;
      } else {
        p.word = civWord;
      }
    }
  }

  void playSound(String file) {
    audio.play(AssetSource(file));
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final players = widget.controller.players;

    // ================= PINDAH KE CLUE =================
    if (index >= players.length) {
      widget.controller.nextPhase();

      return ClueScreen(
        controller: widget.controller,
        round: 1,
      );
    }

    final player = players[index];

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Giliran ${player.name}",
              style: const TextStyle(
                fontSize: 26,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            FlipCard(
              key: ValueKey(index),
              onFlip: () => playSound("sounds/reveal.wav"),
              front: _card("TAP UNTUK LIHAT", ""),
              back: _card("Kategori: $category", player.word),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                playSound("sounds/tap.mp3");

                setState(() {
                  index++;
                });
              },
              child: Text(
                index == players.length - 1
                    ? "Mulai Clue Round"
                    : "Player Berikutnya",
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _card(String title, String subtitle) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent],
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 22),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 28,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    audio.dispose();
    super.dispose();
  }
}

// ================= FLIP CARD =================
class FlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final VoidCallback onFlip;

  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.onFlip,
  });

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;

  bool isFront = true;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    animation = Tween(begin: 0.0, end: 1.0).animate(controller);
  }

  void flip() {
    widget.onFlip();

    if (isFront) {
      controller.forward();
    } else {
      controller.reverse();
    }

    isFront = !isFront;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: flip,
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, __) {
          final angle = animation.value * pi;

          return Transform(
            transform: Matrix4.rotationY(angle),
            alignment: Alignment.center,
            child: angle <= pi / 2
                ? widget.front
                : Transform(
                    transform: Matrix4.rotationY(pi),
                    alignment: Alignment.center,
                    child: widget.back,
                  ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}