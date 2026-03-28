import 'package:flutter/material.dart';

class PodiumScreen extends StatelessWidget {
  final List<Map<String, dynamic>> players;

  const PodiumScreen({
    super.key,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = List<Map<String, dynamic>>.from(players)
      ..sort((a, b) => (b["score"] as int).compareTo(a["score"] as int));

    final first = sorted.isNotEmpty ? sorted[0] : null;
    final second = sorted.length > 1 ? sorted[1] : null;
    final third = sorted.length > 2 ? sorted[2] : null;

    return Scaffold(
      backgroundColor: const Color(0xFF08142E),
      appBar: AppBar(
        title: const Text("Leaderboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),

            // ================= TOP PODIUM =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  if (first != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        "🥇 ${first["name"]} (${first["score"]})",
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  SizedBox(
                    height: 170,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _podiumBlock(
                            rank: 2,
                            data: second,
                            height: 95,
                            color: const Color(0xFF9FB0BD),
                            medal: "🥈",
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _podiumBlock(
                            rank: 1,
                            data: first,
                            height: 125,
                            color: const Color(0xFFF4C430),
                            medal: "🥇",
                            highlight: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _podiumBlock(
                            rank: 3,
                            data: third,
                            height: 80,
                            color: const Color(0xFFB59A8D),
                            medal: "🥉",
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ================= FULL LIST =================
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = sorted[i];

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                    child: ListTile(
                      leading: Text(
                        "#${i + 1}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      title: Text(
                        p["name"]?.toString() ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: i == 0 ? Colors.amber : Colors.white,
                          fontWeight:
                              i == 0 ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      trailing: Text(
                        "${p["score"]}",
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(
                width: 170,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.pinkAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  child: const Text("Back to Home"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _podiumBlock({
    required int rank,
    required Map<String, dynamic>? data,
    required double height,
    required Color color,
    required String medal,
    bool highlight = false,
  }) {
    final name = data?["name"]?.toString() ?? "-";
    final score = data?["score"]?.toString() ?? "0";

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          medal,
          style: TextStyle(fontSize: highlight ? 24 : 20),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: highlight ? Colors.amber : Colors.white,
            fontSize: highlight ? 14 : 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "($score)",
          style: TextStyle(
            color: highlight ? Colors.amber : Colors.white70,
            fontSize: highlight ? 13 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(18),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            "$rank",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}