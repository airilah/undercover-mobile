import '../core/game_engine.dart';
import '../models/player.dart';

class GameController {
  final GameEngine engine = GameEngine();

  // ================= INIT =================
  void initPlayers(List<Player> players) {
    engine.setPlayers(players);
  }

  void startGame() {
    engine.startGame();
  }

  void nextPhase() {
    engine.nextPhase();
  }

  // ================= ROUND =================
  void resetRound() {
    engine.resetRound();
  }

  void nextRound() {
    // 🔥 semua player hidup lagi (tidak reset score)
    for (var p in engine.players) {
      p.eliminated = false;
    }

    engine.resetRound();
    engine.startGame(); // 🔥 mulai ulang dari awal (reveal lagi)
  }

  // ================= SCORE =================
  void resetScore() {
    for (var p in engine.players) {
      p.score = 0;
      p.eliminated = false;
    }
  }

  // ================= GAME =================
  void submitClue(String clue) {
    engine.addClue(clue);
  }

  void vote(String playerId) {
    // reset dulu kalau mau 1 vote per round
    engine.votes[playerId] = 1;
  }

  // ================= GETTER =================
  List<Player> get players => engine.players;

  List<Player> get alivePlayers =>
      engine.players.where((p) => !p.eliminated).toList();

}