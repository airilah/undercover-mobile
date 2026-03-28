import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class SocketService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  // ================= CREATE ROOM =================
  Future<void> createRoom(String roomId, String hostId, String name) async {
    await db.collection("rooms").doc(roomId).set({
      "host": hostId,
      "stage": "waiting",
      "round": 1,
      "clueTurn": 1,
      "currentTurn": "",
      "eliminated": "",
      "tiePlayers": [],
      "tieChoices": {},
      "players": {
        hostId: {
          "name": name,
          "score": 0,
          "eliminated": false,
          "role": "",
          "word": "",
        }
      },
      "playerOrder": [],
      "clues": {},
      "votes": {},
      "tie": {},
    });
  }

  // ================= JOIN =================
  Future<void> joinRoom(String roomId, String playerId, String name) async {
    await db.collection("rooms").doc(roomId).update({
      "players.$playerId": {
        "name": name,
        "score": 0,
        "eliminated": false,
        "role": "",
        "word": "",
      }
    });
  }

  // ================= START GAME =================
  Future<void> startGame(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;

    final players = Map<String, dynamic>.from(data["players"] ?? {});
    final ids = players.keys.toList();

    if (ids.length < 3) return;

    final random = Random();
    final undercoverId = ids[random.nextInt(ids.length)];

    // dummy word
    const civWord = "Kucing";
    const underWord = "Harimau";

    for (final id in ids) {
      players[id]["role"] = id == undercoverId ? "undercover" : "civilian";
      players[id]["word"] = id == undercoverId ? underWord : civWord;
      players[id]["eliminated"] = false;
    }

    final order = List<String>.from(ids)..shuffle();

    await db.collection("rooms").doc(roomId).update({
      "players": players,
      "playerOrder": order,
      "currentTurn": order.first,
      "stage": "clue1",
      "round": 1,
      "clueTurn": 1,
      "clues": {},
      "votes": {},
      "tie": {},
      "tiePlayers": [],
      "tieChoices": {},
      "eliminated": "",
    });
  }

  // ================= CLUE =================
  Future<void> sendClue(String roomId, String playerId, String clue) async {
    final value = clue.trim();
    if (value.isEmpty) return;

    await db.collection("rooms").doc(roomId).update({
      "clues.$playerId": FieldValue.arrayUnion([value]),
    });
  }

  // ================= NEXT TURN =================
  Future<void> nextTurn(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;

    final order = List<String>.from(data["playerOrder"] ?? []);
    final current = data["currentTurn"] ?? "";
    final round = data["round"] ?? 1;
    final clueTurn = data["clueTurn"] ?? 1;

    if (order.isEmpty) return;

    final index = order.indexOf(current);

    if (index >= 0 && index < order.length - 1) {
      await db.collection("rooms").doc(roomId).update({
        "currentTurn": order[index + 1],
      });
      return;
    }

    // selesai 1 putaran clue semua player
    if (clueTurn < 2) {
      await db.collection("rooms").doc(roomId).update({
        "clueTurn": clueTurn + 1,
        "currentTurn": order.first,
      });
      return;
    }

    // pindah ke vote round sesuai round sekarang
    await db.collection("rooms").doc(roomId).update({
      "stage": "vote$round",
      "currentTurn": "",
      "clueTurn": 1,
      "votes": {},
      "tiePlayers": [],
      "tieChoices": {},
    });
  }

  // ================= VOTE =================
  Future<void> sendVote(String roomId, String playerId, String voteTo) async {
    await db.collection("rooms").doc(roomId).update({
      "votes.$playerId": voteTo,
    });
  }

  // ================= CALCULATE VOTE =================
  Future<void> processVote(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;

    final votes = Map<String, dynamic>.from(data["votes"] ?? {});
    final players = Map<String, dynamic>.from(data["players"] ?? {});
    final round = data["round"] ?? 1;

    if (votes.isEmpty) return;

    final count = <String, int>{};

    for (final v in votes.values) {
      count[v.toString()] = (count[v.toString()] ?? 0) + 1;
    }

    int maxVote = 0;
    count.forEach((_, value) {
      if (value > maxVote) maxVote = value;
    });

    final tied = count.entries
        .where((e) => e.value == maxVote)
        .map((e) => e.key)
        .toList();

    // ================= TIE =================
    if (tied.length == 2) {
      await db.collection("rooms").doc(roomId).update({
        "stage": "tie2",
        "tiePlayers": tied,
        "tieChoices": {},
      });
      return;
    }

    if (tied.length > 2) {
      await db.collection("rooms").doc(roomId).update({
        "stage": "revote",
        "tiePlayers": tied,
        "tieChoices": {},
        "votes": {},
      });
      return;
    }

    final eliminatedId = tied.first;
    players[eliminatedId]["eliminated"] = true;

    final isUndercover = players[eliminatedId]["role"] == "undercover";

    // ================= RESULT ROUND 1 =================
    if (round == 1 && !isUndercover) {
      final alive = players.entries
          .where((e) => e.value["eliminated"] == false)
          .map((e) => e.key.toString())
          .toList();

      final newOrder = List<String>.from(alive)..shuffle();

      await db.collection("rooms").doc(roomId).update({
        "players": players,
        "stage": "clue2",
        "round": 2,
        "clueTurn": 1,
        "playerOrder": newOrder,
        "currentTurn": newOrder.isNotEmpty ? newOrder.first : "",
        "clues": {},
        "votes": {},
        "tiePlayers": [],
        "tieChoices": {},
        "eliminated": eliminatedId,
      });
      return;
    }

    // ================= FINAL RESULT =================
    for (final id in players.keys) {
      if (isUndercover) {
        // civilian menang
        if (players[id]["role"] == "civilian" &&
            players[id]["eliminated"] == false) {
          players[id]["score"] = (players[id]["score"] ?? 0) + 1;
        }
      } else {
        // undercover menang
        if (players[id]["role"] == "undercover") {
          players[id]["score"] = (players[id]["score"] ?? 0) + 2;
        }
      }
    }

    await db.collection("rooms").doc(roomId).update({
      "players": players,
      "stage": "result",
      "eliminated": eliminatedId,
      "tiePlayers": [],
      "tieChoices": {},
    });
  }

  // ================= TIE CHOICE =================
  Future<void> sendTieChoice(String roomId, String playerId, String choice) async {
    await db.collection("rooms").doc(roomId).update({
      "tieChoices.$playerId": choice,
    });
  }

  Future<void> processTie(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;

    final tiePlayers = List<String>.from(data["tiePlayers"] ?? []);
    final choices = Map<String, dynamic>.from(data["tieChoices"] ?? {});
    final players = Map<String, dynamic>.from(data["players"] ?? {});
    final round = data["round"] ?? 1;

    if (tiePlayers.length != 2) return;
    if (choices.length < 2) return;

    final p1 = tiePlayers[0];
    final p2 = tiePlayers[1];

    final c1 = choices[p1]?.toString() ?? "";
    final c2 = choices[p2]?.toString() ?? "";

    String loser;

    if (c1 == c2) {
      loser = p2; // fallback sementara kalau sama
    } else if (_win(c1, c2)) {
      loser = p2;
    } else {
      loser = p1;
    }

    players[loser]["eliminated"] = true;
    final isUndercover = players[loser]["role"] == "undercover";

    if (round == 1 && !isUndercover) {
      final alive = players.entries
          .where((e) => e.value["eliminated"] == false)
          .map((e) => e.key.toString())
          .toList();

      final newOrder = List<String>.from(alive)..shuffle();

      await db.collection("rooms").doc(roomId).update({
        "players": players,
        "eliminated": loser,
        "stage": "clue2",
        "round": 2,
        "clueTurn": 1,
        "playerOrder": newOrder,
        "currentTurn": newOrder.isNotEmpty ? newOrder.first : "",
        "clues": {},
        "votes": {},
        "tiePlayers": [],
        "tieChoices": {},
      });
      return;
    }

    for (final id in players.keys) {
      if (isUndercover) {
        if (players[id]["role"] == "civilian" &&
            players[id]["eliminated"] == false) {
          players[id]["score"] = (players[id]["score"] ?? 0) + 1;
        }
      } else {
        if (players[id]["role"] == "undercover") {
          players[id]["score"] = (players[id]["score"] ?? 0) + 2;
        }
      }
    }

    await db.collection("rooms").doc(roomId).update({
      "players": players,
      "eliminated": loser,
      "stage": "result",
      "tiePlayers": [],
      "tieChoices": {},
      "votes": {},
    });
  }

  bool _win(String a, String b) {
    return (a == "Batu" && b == "Gunting") ||
        (a == "Gunting" && b == "Kertas") ||
        (a == "Kertas" && b == "Batu");
  }

  // ================= LISTENER =================
  Stream<Map<String, dynamic>> listenRoom(String roomId) {
    return db.collection("rooms").doc(roomId).snapshots().map(
          (doc) => doc.data() ?? {},
        );
  }

    // ================= NEXT ROUND =================
  Future<void> nextRound(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;
    final players = Map<String, dynamic>.from(data["players"] ?? {});

    for (final id in players.keys) {
      players[id]["eliminated"] = false;
      players[id]["role"] = "";
      players[id]["word"] = "";
    }

    await db.collection("rooms").doc(roomId).update({
      "players": players,
      "stage": "waiting",
      "round": 1,
      "clueTurn": 1,
      "currentTurn": "",
      "playerOrder": [],
      "clues": {},
      "votes": {},
      "tie": {},
      "tiePlayers": [],
      "tieChoices": {},
      "eliminated": "",
    });
  }

  // ================= RESET SCORE =================
  Future<void> resetScores(String roomId) async {
    final doc = await db.collection("rooms").doc(roomId).get();
    final data = doc.data()!;
    final players = Map<String, dynamic>.from(data["players"] ?? {});

    for (final id in players.keys) {
      players[id]["score"] = 0;
    }

    await db.collection("rooms").doc(roomId).update({
      "players": players,
    });
  }

  // ================= FINISH GAME =================
  Future<void> finishGame(String roomId) async {
    await db.collection("rooms").doc(roomId).update({
      "stage": "finished",
    });
  }

  // ================= LEAVE ROOM =================
  Future<void> leaveRoom(String roomId, String playerId) async {
    final ref = db.collection("rooms").doc(roomId);
    final doc = await ref.get();
    final data = doc.data();
    if (data == null) return;

    final players = Map<String, dynamic>.from(data["players"] ?? {});
    final host = data["host"]?.toString() ?? "";

    players.remove(playerId);

    // kalau room kosong, hapus room
    if (players.isEmpty) {
      await ref.delete();
      return;
    }

    final updateData = <String, dynamic>{
      "players": players,
    };

    // kalau host keluar, pindahkan host ke player pertama yang tersisa
    if (host == playerId) {
      updateData["host"] = players.keys.first;
    }

    await ref.update(updateData);
  }
}