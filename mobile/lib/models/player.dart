class Player {
  final String id;
  String name;

  bool isUndercover;
  bool eliminated;
  int score;
  String word;

  Player({
    required this.id,
    required this.name,
    this.isUndercover = false,
    this.eliminated = false,
    this.score = 0,
    this.word = "",
  });
}