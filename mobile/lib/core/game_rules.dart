class GameRules {
  static const int clueTime = 30;

  static bool isDuplicateClue(String clue, List<String> clues) {
    return clues.map((e) => e.toLowerCase()).contains(clue.toLowerCase());
  }
}