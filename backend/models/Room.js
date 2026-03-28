class Room {
  constructor(hostId) {
    this.id = this.generateRoomId();
    this.hostId = hostId;
    this.players = [];
    this.phase = "WAITING";
    this.round = 1;
    this.turnIndex = 0;
    this.words = {
      civilian: "",
      undercover: "",
      category: ""
    };
    this.votes = {};
  }

  generateRoomId() {
    return Math.random().toString(36).substring(2, 7).toUpperCase();
  }
}

module.exports = Room;