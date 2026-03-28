import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:lottie/lottie.dart';
import '../controllers/online_controller.dart';

class TieBreakerScreen extends StatefulWidget {
  final OnlineController controller;

  const TieBreakerScreen({
    super.key,
    required this.controller,
  });

  @override
  State<TieBreakerScreen> createState() => _TieBreakerScreenState();
}

class _TieBreakerScreenState extends State<TieBreakerScreen>
    with SingleTickerProviderStateMixin {
    Map<String, String> choices = {};
    String? resultText;

    final options = ["Batu", "Gunting", "Kertas"];
    final audio = AudioPlayer();

    late AnimationController shakeController;
    bool showFlash = false;

    // ================= INIT =================
    @override
    void initState() {
      super.initState();

      shakeController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      );

      // 🔥 LISTEN REALTIME
      widget.controller.listenRoom((data) {
        if (!mounted) return;
        final online = widget.controller;

        final newChoices =
            Map<String, dynamic>.from(data["tieChoices"] ?? {});

        if (newChoices.length != choices.length) {
          setState(() {
            choices =
                newChoices.map((k, v) => MapEntry(k, v.toString()));
          });
        }

        if (choices.length == online.tiePlayers.length &&
            resultText == null) {
          startBattleAnimation();
        }
      });
      }

  // ================= UTIL =================
  bool get isPlayerInTie {
    return widget.controller.tiePlayers
        .contains(widget.controller.playerId);
  }

  void playSound(String file) {
    audio.play(AssetSource(file));
  }

  String getEmoji(String choice) {
    switch (choice) {
      case "Batu":
        return "✊";
      case "Gunting":
        return "✌️";
      case "Kertas":
        return "🖐";
      default:
        return "";
    }
  }

  // ================= PICK =================
  Future<void> pick(String choice) async {
    playSound("sounds/tap.mp3");

    await widget.controller.sendTie(choice);
  }

  // ================= ANIMATION =================
  Future<void> startBattleAnimation() async {
    setState(() {
      resultText = "🔥 Siap...!";
    });

    // SHAKE
    for (int i = 0; i < 3; i++) {
      await shakeController.forward();
      await shakeController.reverse();
    }

    setState(() {
      resultText = "✊ ✌️ 🖐 ...";
    });

    playSound("sounds/reveal.mp3");

    await Future.delayed(const Duration(seconds: 2));

    // 🔥 PROSES RESULT DI FIRESTORE
    await widget.controller.processTie();

    await Future.delayed(const Duration(seconds: 1));
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final done =
        choices.length == widget.controller.tiePlayers.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          Center(
            child: AnimatedBuilder(
              animation: shakeController,
              builder: (_, child) {
                double offset = (shakeController.value - 0.5) * 20;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.purpleAccent],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.5),
                      blurRadius: 20,
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "🔥 TIE BREAKER 🔥",
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ================= PILIH =================
                    if (!done)
                      Column(
                        children: [
                          const Text(
                            "Pilih Batu / Gunting / Kertas",
                            style:
                                TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 20),

                          if (isPlayerInTie)
                            ...options.map(
                              (e) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 5),
                                child: ElevatedButton(
                                  onPressed: () => pick(e),
                                  child: Text(
                                      "$e ${getEmoji(e)}"),
                                ),
                              ),
                            )
                          else
                            const Text(
                              "👀 Menonton duel...",
                              style: TextStyle(
                                  color: Colors.white70),
                            ),
                        ],
                      ),

                    // ================= RESULT =================
                    if (done)
                      Column(
                        children: [
                          if (resultText == "🔥 Siap...!")
                            Lottie.asset(
                              'assets/lottie/vs.json',
                              width: 120,
                            ),

                          const Text(
                            "Hasil:",
                            style: TextStyle(color: Colors.white),
                          ),

                          const SizedBox(height: 10),

                          ...choices.entries.map(
                            (e) => Text(
                              "${e.key} → ${getEmoji(e.value)} ${e.value}",
                              style: const TextStyle(
                                  color: Colors.white),
                            ),
                          ),

                          const SizedBox(height: 30),

                          if (resultText != null)
                            Column(
                              children: [
                                if (resultText!
                                    .contains("kalah"))
                                  Lottie.asset(
                                    'assets/lottie/lose.json',
                                    width: 120,
                                  ),

                                AnimatedSwitcher(
                                  duration: const Duration(
                                      milliseconds: 400),
                                  child: Text(
                                    resultText!,
                                    key:
                                        ValueKey(resultText),
                                    style:
                                        const TextStyle(
                                      color: Colors.red,
                                      fontSize: 24,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // FLASH EFFECT
          if (showFlash)
            Container(
              color: Colors.white.withOpacity(0.6),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    shakeController.dispose();
    audio.dispose();
    super.dispose();
  }
}