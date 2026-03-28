class GameState {
  // ================= GLOBAL DATA =================
  static Map<String, int> scores = {};
  static List<String> allPlayers = [];

  // ================= INIT PLAYER =================
  static void initPlayers(List<String> players) {
    allPlayers = List.from(players);

    for (var p in players) {
      scores.putIfAbsent(p, () => 0);
    }
  }

  // ================= ADD SCORE =================
  static void addCivilianScore({
    required List<String> players,
    required String undercover,
    required String eliminated,
  }) {
    for (var p in players) {
      if (p != undercover && p != eliminated) {
        scores[p] = (scores[p] ?? 0) + 1;
      }
    }
  }

  static void addUndercoverScore(String undercover) {
    scores[undercover] = (scores[undercover] ?? 0) + 2;
  }

  // ================= RESET =================
  static void resetScore() {
    for (var p in scores.keys) {
      scores[p] = 0;
    }
  }

  // ================= RANKING =================
  static List<MapEntry<String, int>> getRanking() {
    var ranking = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ranking;
  }
}