const {
  createRoom,
  joinRoom,
  startGame,
  submitClue,
  submitVote,
  resolveVoting
} = require("./game/GameService");

module.exports = (io) => {
  io.on("connection", (socket) => {

    socket.on("createRoom", () => {
      const room = createRoom(socket);
      socket.join(room.id);
      io.to(room.id).emit("roomUpdate", room);
    });

    socket.on("joinRoom", ({ roomId, name }) => {
      const room = joinRoom(roomId, socket, name);
      socket.join(roomId);
      io.to(roomId).emit("roomUpdate", room);
    });

    socket.on("startGame", (roomId) => {
      const room = startGame(roomId);
      io.to(roomId).emit("gameStarted", room);
    });

    socket.on("submitClue", (data) => {
      const room = submitClue(data.roomId, socket.id, data.clue);
      io.to(data.roomId).emit("roomUpdate", room);
    });

    socket.on("vote", (data) => {
      submitVote(data.roomId, socket.id, data.targetId);
    });

    socket.on("finishVoting", (roomId) => {
      const room = resolveVoting(roomId);
      io.to(roomId).emit("roomUpdate", room);
    });

  });
};