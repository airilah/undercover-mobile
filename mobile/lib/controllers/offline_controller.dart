import '../models/player.dart';
import 'game_controller.dart';

class OfflineController extends GameController {
  // ================= SETUP =================
  void setupOffline(String names) {
    final list = names.split(',');

    final players = List.generate(
      list.length,
      (i) => Player(
        id: i.toString(),
        name: list[i].trim(),
      ),
    );

    initPlayers(players);
  }

  // ================= NEXT ROUND =================
  void nextRound() {
    // semua player hidup kembali
    for (var p in players) {
      p.eliminated = false;
    }

    resetRound();
    startGame();
  }

  // ================= EDIT PLAYER =================
  void addPlayer(String name) {
    players.add(
      Player(
        id: DateTime.now().toString(),
        name: name,
      ),
    );
  }

  void removePlayer(String id) {
    players.removeWhere((p) => p.id == id);
  }

  void updatePlayerName(String id, String newName) {
    final player = players.firstWhere((p) => p.id == id);
    player.name = newName;
  }
}