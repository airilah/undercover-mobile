import 'dart:async';
import '../services/socket_service.dart';

class OnlineController {
  final SocketService socket = SocketService();

  String? roomId;
  String? playerId;

  StreamSubscription<Map<String, dynamic>>? _roomSub;

  Map<String, dynamic> players = {};
  List<String> playerOrder = [];
  List<String> tiePlayers = [];

  Map<String, dynamic> tieChoices = {};
  Map<String, dynamic> clues = {};
  Map<String, dynamic> votes = {};
  Map<String, dynamic> tie = {};

  String stage = "waiting";
  int round = 1;
  int clueTurn = 1;
  String currentTurn = "";
  String host = "";
  String eliminated = "";

  Future<void> createRoom(String roomId, String playerId, String name) async {
    this.roomId = roomId;
    this.playerId = playerId;
    await socket.createRoom(roomId, playerId, name);
  }

  Future<void> joinRoom(String roomId, String playerId, String name) async {
    this.roomId = roomId;
    this.playerId = playerId;
    await socket.joinRoom(roomId, playerId, name);
  }

  Future<void> startGame() async {
    if (roomId == null) return;
    await socket.startGame(roomId!);
  }

  Future<void> sendClue(String clue) async {
    if (roomId == null || playerId == null) return;
    if (clue.trim().isEmpty) return;

    await socket.sendClue(roomId!, playerId!, clue.trim());
  }

  Future<void> nextTurn() async {
    if (roomId == null) return;
    await socket.nextTurn(roomId!);
  }

  Future<void> sendVote(String targetId) async {
    if (roomId == null || playerId == null) return;
    await socket.sendVote(roomId!, playerId!, targetId);
  }

  Future<void> processVote() async {
    if (roomId == null) return;
    await socket.processVote(roomId!);
  }

  Future<void> sendTie(String choice) async {
    if (roomId == null || playerId == null) return;
    await socket.sendTieChoice(roomId!, playerId!, choice);
  }

  Future<void> processTie() async {
    if (roomId == null) return;
    await socket.processTie(roomId!);
  }

  Future<void> nextRound() async {
    if (roomId == null) return;
    await socket.nextRound(roomId!);
  }

  Future<void> resetScores() async {
    if (roomId == null) return;
    await socket.resetScores(roomId!);
  }

  Future<void> finishGame() async {
    if (roomId == null) return;
    await socket.finishGame(roomId!);
  }

  Future<void> leaveRoom() async {
    if (roomId == null || playerId == null) return;
    await socket.leaveRoom(roomId!, playerId!);
  }

  void listenRoom(void Function(Map<String, dynamic>) onUpdate) {
    if (roomId == null) return;

    _roomSub?.cancel();

    _roomSub = socket.listenRoom(roomId!).listen((data) {
      players = Map<String, dynamic>.from(data["players"] ?? {});
      clues = Map<String, dynamic>.from(data["clues"] ?? {});
      votes = Map<String, dynamic>.from(data["votes"] ?? {});
      tie = Map<String, dynamic>.from(data["tie"] ?? {});
      tiePlayers = List<String>.from(data["tiePlayers"] ?? []);
      tieChoices = Map<String, dynamic>.from(data["tieChoices"] ?? {});
      playerOrder = List<String>.from(data["playerOrder"] ?? []);

      stage = data["stage"] ?? "waiting";
      round = data["round"] ?? 1;
      clueTurn = data["clueTurn"] ?? 1;
      currentTurn = data["currentTurn"] ?? "";
      host = data["host"] ?? "";
      eliminated = data["eliminated"] ?? "";

      onUpdate(data);
    });
  }

  void dispose() {
    _roomSub?.cancel();
    _roomSub = null;
  }

  bool get isMyTurn => playerId == currentTurn;
  bool get isHost => playerId == host;

  String getMyRole() {
    if (playerId == null) return "";
    return players[playerId]?["role"]?.toString() ?? "";
  }

  String getMyWord() {
    if (playerId == null) return "";
    return players[playerId]?["word"]?.toString() ?? "";
  }

  List<Map<String, dynamic>> getScoreboard() {
    final list = players.entries.map((e) {
      return {
        "id": e.key,
        "name": e.value["name"]?.toString() ?? "",
        "score": e.value["score"] ?? 0,
        "role": e.value["role"]?.toString() ?? "",
      };
    }).toList();

    list.sort((a, b) => (b["score"] as int).compareTo(a["score"] as int));
    return list;
  }
}