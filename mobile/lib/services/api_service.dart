import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8000";

  static Future<Map<String, dynamic>> createRoom() async {
    final response = await http.post(
      Uri.parse("$baseUrl/game/create-room"),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> joinRoom(String code, String name) async {
    final response = await http.post(
      Uri.parse("$baseUrl/game/join-room"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "code": code,
        "name": name,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> startGame(String code) async {
    final response = await http.post(
      Uri.parse("$baseUrl/game/start-game"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"code": code}),
    );

    return jsonDecode(response.body);
  }


  static Future<Map<String, dynamic>> getRandomWord() async {
    final res = await http.get(
      Uri.parse("$baseUrl/words/random"),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getRoom(String code) async {
    final response = await http.get(
      Uri.parse("$baseUrl/game/room/$code"),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getPlayer(
      String code, String playerId) async {
    final res = await http.get(
      Uri.parse("$baseUrl/game/player/$code/$playerId"),
    );

    return jsonDecode(res.body);
  }


  static Future<Map<String, dynamic>> getRoomState(String code) async {
    final res = await http.get(
      Uri.parse("$baseUrl/game/state/$code"),
    );

    return jsonDecode(res.body);
  }

  static Future<void> sendClue(
      String code, String playerId, String clue) async {
    await http.post(
      Uri.parse("$baseUrl/game/clue"),
      body: {
        "code": code,
        "player_id": playerId,
        "clue": clue,
      },
    );
  }

  static Future<void> sendVote(String s, String t, String u) async {}



}