import 'dart:math';

import '../models/player.dart';
import 'game_phase.dart';

class GameEngine {
  GamePhase phase = GamePhase.waiting;

  List<Player> players = [];
  Map<String, int> votes = {};
  List<String> clues = [];

  Player? undercover;

  // ================= INIT =================
  void setPlayers(List<Player> list) {
    players = list;
  }

  void startGame() {
    phase = GamePhase.reveal;
    assignRoles();
  }

  // ================= ROLE =================
  void assignRoles() {
    final random = Random();

    for (var p in players) {
      p.isUndercover = false;
    }

    final index = random.nextInt(players.length);

    players[index].isUndercover = true;
    undercover = players[index];
  }

  // ================= PHASE =================
  void nextPhase() {
    switch (phase) {
      case GamePhase.reveal:
        phase = GamePhase.clueRound1;
        break;

      case GamePhase.clueRound1:
        phase = GamePhase.votingRound1;
        break;

      case GamePhase.votingRound1:
        final eliminated = processElimination();
        votes.clear();

        if (eliminated != null && eliminated.isUndercover) {
          applyCivilianWin();
          phase = GamePhase.result;
        } else {
          phase = GamePhase.clueRound2;
        }
        break;

      case GamePhase.clueRound2:
        phase = GamePhase.votingRound2;
        break;

      case GamePhase.votingRound2:
        final eliminated = processElimination();
        votes.clear();

        if (eliminated != null && eliminated.isUndercover) {
          applyCivilianWin();
        } else {
          applyUndercoverWin();
        }

        phase = GamePhase.result;
        break;

      case GamePhase.result:
        phase = GamePhase.finished;
        break;

      default:
        break;
    }
  }

  // ================= CLUE =================
  void addClue(String clue) {
    clues.add(clue);
  }

  // ================= VOTE =================
  void vote(String playerId) {
    votes[playerId] = (votes[playerId] ?? 0) + 1;
  }

  // ================= ELIMINATION =================
  Player? processElimination() {
    final eliminated = getEliminated();

    if (eliminated != null) {
      eliminated.eliminated = true;
    }

    return eliminated; // 🔥 RETURN PLAYER
  }

  Player? getEliminated() {
    if (votes.isEmpty) return null;

    final maxVote = votes.values.reduce((a, b) => a > b ? a : b);

    final tied = votes.entries
        .where((e) => e.value == maxVote)
        .map((e) => players.firstWhere((p) => p.id == e.key))
        .toList();

    if (tied.length == 1) return tied.first;

    return null; // tie → nanti kita handle UI
  }

  // ================= WIN =================
  void applyCivilianWin() {
    for (var p in players) {
      if (!p.isUndercover && !p.eliminated) {
        p.score += 1;
      }
    }
  }

  void applyUndercoverWin() {
    final realUndercover =
        players.firstWhere((p) => p.isUndercover);

    realUndercover.score += 2;
  }
  // ================= RESET =================
  void resetRound() {
    votes.clear();
    clues.clear();

    for (var p in players) {
      p.eliminated = false;
      p.isUndercover = false;
    }

    phase = GamePhase.reveal;
    assignRoles();
  }
}