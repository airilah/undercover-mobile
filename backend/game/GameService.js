const Room = require("../models/Room");

const rooms = {};

function createRoom(socket) {
  const room = new Room(socket.id);
  rooms[room.id] = room;

  room.players.push({
    id: socket.id,
    name: "Host",
    role: null,
    score: 0,
    eliminated: false
  });

  return room;
}

function joinRoom(roomId, socket, name) {
  const room = rooms[roomId];
  if (!room) return null;

  room.players.push({
    id: socket.id,
    name,
    role: null,
    score: 0,
    eliminated: false
  });

  return room;
}

function startGame(roomId) {
  const room = rooms[roomId];

  const undercoverIndex = Math.floor(Math.random() * room.players.length);

  room.players.forEach((p, i) => {
    p.role = i === undercoverIndex ? "UNDERCOVER" : "CIVILIAN";
    p.eliminated = false;
  });

  room.phase = "CLUE_ROUND_1";
  room.turnIndex = Math.floor(Math.random() * room.players.length);

  return room;
}

function submitClue(roomId, playerId, clue) {
  const room = rooms[roomId];

  const currentPlayer = room.players[room.turnIndex];

  if (currentPlayer.id !== playerId) return;

  currentPlayer.clue = clue;

  // next turn
  do {
    room.turnIndex = (room.turnIndex + 1) % room.players.length;
  } while (room.players[room.turnIndex].eliminated);

  return room;
}

function submitVote(roomId, voterId, targetId) {
  const room = rooms[roomId];

  if (!room.votes[targetId]) {
    room.votes[targetId] = 0;
  }

  room.votes[targetId]++;
}

function resolveVoting(roomId) {
  const room = rooms[roomId];

  let max = 0;
  let eliminatedId = null;

  for (let id in room.votes) {
    if (room.votes[id] > max) {
      max = room.votes[id];
      eliminatedId = id;
    }
  }

  const eliminatedPlayer = room.players.find(p => p.id === eliminatedId);
  eliminatedPlayer.eliminated = true;

  // CHECK WIN
  if (eliminatedPlayer.role === "UNDERCOVER") {
    room.phase = "RESULT";
    room.winner = "CIVILIAN";

    room.players.forEach(p => {
      if (p.role === "CIVILIAN") p.score += 1;
    });
  } else {
    if (room.phase === "VOTING_ROUND_1") {
      room.phase = "CLUE_ROUND_2";
    } else {
      room.phase = "RESULT";
      room.winner = "UNDERCOVER";

      room.players.forEach(p => {
        if (p.role === "UNDERCOVER") p.score += 2;
      });
    }
  }

  room.votes = {};
  return room;
}

module.exports = {
  createRoom,
  joinRoom,
  startGame,
  submitClue,
  submitVote,
  resolveVoting,
  rooms
};