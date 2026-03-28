import 'player.dart';

class GameRoom {
  String roomId;
  List<Player> players;
  bool isStarted;

  GameRoom({
    required this.roomId,
    required this.players,
    this.isStarted = false,
  });
}