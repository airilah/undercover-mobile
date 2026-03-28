# import random
# from collections import Counter
# from telegram import InlineKeyboardButton, InlineKeyboardMarkup

# from room_manager import rooms
# from leaderboard import add_score, leaderboard
# from config import CLUE_TIME, VOTE_TIME
# import asyncio

# WORDS = []


# # =============================
# # LOAD WORD DATABASE
# # =============================

# def load_words():

#     global WORDS

#     with open("words.txt", encoding="utf-8") as f:

#         for line in f:

#             parts = line.strip().split("|")

#             if len(parts) == 3:

#                 WORDS.append(parts)


# def get_word():

#     return random.choice(WORDS)


# # =============================
# # BROADCAST
# # =============================

# async def broadcast(context, room, text, markup=None):

#     for p in room["players"]:

#         try:
#             await context.bot.send_message(
#                 p,
#                 text,
#                 reply_markup=markup
#             )
#         except:
#             pass


# # =============================
# # START GAME
# # =============================

# async def start_game(context, room_id):

#     room = rooms[room_id]
#     room["missed_clues"] = {}
#     room["vote_task"] = None
#     room["clue_task"] = None

#     room["roles"] = {}
#     room["words"] = {}
#     room["clues"] = {}
#     room["votes"] = {}

#     room["stage"] = "clue1"
#     room["round"] = 1
#     room["turn_index"] = 0

#     room["next_players"] = {room["host"]}

#     category, civ, unc = get_word()

#     room["category"] = category

#     undercover = random.choice(room["players"])
#     room["undercover"] = undercover

#     for p in room["players"]:

#         if p == undercover:
#             room["roles"][p] = "undercover"
#             room["words"][p] = unc
#         else:
#             room["roles"][p] = "civilian"
#             room["words"][p] = civ

#     room["alive"] = room["players"].copy()

#     # random urutan giliran clue
#     room["turn_order"] = room["alive"].copy()
#     random.shuffle(room["turn_order"])

#     room["next_players"] = set()

#     for p in room["players"]:
#         try:
#             await context.bot.send_message(
#                 p,
#                 f"""
# UNDERCOVER GAME

# Kategori: {category}

# Kata kamu:
# {room['words'][p]}
# """
#             )
#         except:
#             pass

#     await next_turn(context, room_id)





# # =============================
# # BOARD
# # =============================

# async def render_board(context, room_id):

#     room = rooms[room_id]

#     text = f"Clue round {room['round']}\n\n"

#     for p in room["alive"]:

#         user = await context.bot.get_chat(p)

#         clues = room["clues"].get(p, [])

#         clue_text = " | ".join(clues)

#         text += f"{user.first_name} - {clue_text}\n"

#     return text


# async def send_board(context, room_id, next_player):

#     room = rooms[room_id]   # <-- FIX UTAMA

#     board = await render_board(context, room_id)

#     user = await context.bot.get_chat(next_player)

#     text = board + f"\nGiliran {user.first_name} memberi clue"

#     await broadcast(context, room, text)

#     try:
#         await context.bot.send_message(
#             next_player,
#             f"Kirim clue kamu sekarang\n⏱ Waktu: {CLUE_TIME} detik"
#         )
#     except:
#         pass

#     # start timer clue
#     room["clue_task"] = asyncio.create_task(
#         clue_timer(context, room_id, next_player)
#     )


# # =============================
# # TURN SYSTEM
# # =============================

# async def next_turn(context, room_id):

#     room = rooms[room_id]

#     if room["turn_index"] >= len(room["alive"]):

#         room["turn_index"] = 0

#         # =================
#         # CLUE ROUND 1
#         # =================
#         if room["stage"] == "clue1":

#             if room["round"] < 2:

#                 room["round"] += 1

#                 await broadcast(context, room, f"Clue round 1 putaran {room['round']} dimulai")

#                 await next_turn(context, room_id)
#                 return

#             else:

#                 room["stage"] = "vote1"
#                 await start_vote(context, room_id)
#                 return

#         # =================
#         # CLUE ROUND 2
#         # =================
#         if room["stage"] == "clue2":

#             room["stage"] = "vote2"
#             await start_vote(context, room_id)
#             return

#     if room["turn_index"] >= len(room["turn_order"]):
#         return

#     player = room["turn_order"][room["turn_index"]]

#     room["current_turn"] = player

#     await send_board(context, room_id, player)


# # =============================
# # HANDLE CLUE
# # =============================

# async def receive_clue(context, room_id, user, clue):

#     room = rooms[room_id]

#     if room.get("clue_task"):
#         room["clue_task"].cancel()

#     if room.get("current_turn") != user:

#         return False, "Bukan giliran kamu"

#     clue = clue.lower()

#     for clues in room["clues"].values():

#         for c in clues:

#             if c.lower() == clue:

#                 return False, "Clue sudah digunakan pemain lain"

#     room["clues"].setdefault(user, []).append(clue)

#     room["turn_index"] += 1

#     room["current_turn"] = None


#     await next_turn(context, room_id)

#     return True, "Clue diterima"


# async def clue_timer(context, room_id, player):

#     await asyncio.sleep(CLUE_TIME)

#     room = rooms.get(room_id)
#     if not room:
#         return

#     if room.get("current_turn") != player:
#         return

#     # player tidak kirim clue
#     room["missed_clues"][player] = room["missed_clues"].get(player, 0) + 1

#     await context.bot.send_message(
#         player,
#         "⏰ Waktu clue habis!"
#     )

#     # jika 2x tidak kirim clue → eliminasi
#     if room["missed_clues"][player] >= 2:

#         room["alive"].remove(player)

#         await broadcast(
#             context,
#             room,
#             f"{(await context.bot.get_chat(player)).first_name} dieliminasi karena tidak memberi clue"
#         )

#         # skip vote round1
#         if room["stage"] == "clue1":
#             room["stage"] = "clue2"

#     room["turn_index"] += 1
#     room["current_turn"] = None

#     await next_turn(context, room_id)


# # =============================
# # START VOTE
# # =============================

# async def start_vote(context, room_id):

#     room = rooms[room_id]

#     vote_round = 1 if room["stage"] == "vote1" else 2

#     # pastikan hanya pemain hidup yang dipakai
#     alive_players = [p for p in room["alive"] if p in room["players"]]

#     text = f"Vote round {vote_round}\n\n"

#     # tampilkan clue hanya dari pemain hidup
#     for p in alive_players:

#         user = await context.bot.get_chat(p)

#         clues = room["clues"].get(p, [])

#         clue_text = " | ".join(clues) if clues else "-"

#         text += f"{user.first_name} - {clue_text}\n"

#     text += "\nPilih siapa yang ingin dieliminasi"

#     keyboard = []

#     # tombol vote hanya untuk pemain hidup
#     for p in alive_players:

#         user = await context.bot.get_chat(p)

#         keyboard.append([
#             InlineKeyboardButton(
#                 user.first_name,
#                 callback_data=f"vote_{room_id}_{p}"
#             )
#         ])

#     markup = InlineKeyboardMarkup(keyboard)

#     await broadcast(context, room, text, markup)

#     # cancel timer lama jika ada
#     if room.get("vote_task"):
#         try:
#             room["vote_task"].cancel()
#         except:
#             pass

#     # mulai vote timer baru
#     room["vote_task"] = asyncio.create_task(
#         vote_timer(context, room_id)
#     )


# async def vote_timer(context, room_id):

#     await asyncio.sleep(VOTE_TIME)

#     room = rooms.get(room_id)
#     if not room:
#         return

#     # auto vote diri sendiri
#     for p in room["alive"]:
#         if p not in room["votes"]:
#             room["votes"][p] = p

#     await broadcast(context, room, "⏰ Waktu voting habis")

#     await finish_vote(context, room_id)

# # =============================
# # REGISTER VOTE
# # =============================

# async def register_vote(context, room_id, voter, target):

#     room = rooms[room_id]

#     if voter not in room["alive"]:
#         return

#     if target not in room["alive"]:
#         return

#     if voter in room["votes"]:
#         return

#     room["votes"][voter] = target

#     if len(room["votes"]) == len(room["alive"]):

#         if room.get("vote_task"):
#             room["vote_task"].cancel()

#         await finish_vote(context, room_id)




# # =============================
# # FINISH VOTE
# # =============================

# async def finish_vote(context, room_id):

#     room = rooms[room_id]

#     counter = Counter(room["votes"].values())

#     result = "🗳 HASIL VOTING\n\n"

#     # tampilkan jumlah vote tiap pemain
#     for p in room["alive"]:

#         user = await context.bot.get_chat(p)

#         votes = counter.get(p, 0)

#         result += f"{user.first_name}: {votes}\n"

#     # cari vote terbesar
#     max_vote = max(counter.values())

#     candidates = [p for p, v in counter.items() if v == max_vote]

#     # jika seri → mini game RPS
#     # jika lebih dari 2 pemain seri → vote ulang
#     if len(candidates) > 2:

#         await broadcast(
#             context,
#             room,
#             result + "\nVote seri lebih dari 2 pemain!\nVoting diulang."
#         )

#         room["votes"] = {}

#         await start_vote(context, room_id)

#         return


#     # jika tepat 2 pemain seri → RPS
#     if len(candidates) == 2:

#         await broadcast(
#             context,
#             room,
#             result + "\nVote seri! Mini game Batu-Gunting-Kertas dimulai."
#         )

#         await start_rps(context, room_id, candidates)

#         return
    
    
#     # jika tidak seri → langsung eliminasi pemain dengan vote terbanyak

#     eliminated = candidates[0]

#     elim_user = await context.bot.get_chat(eliminated)

#     result += f"\n{elim_user.first_name} terpilih untuk dieliminasi"

#     await broadcast(context, room, result)

#     # hapus pemain dari daftar hidup
#     if eliminated in room["alive"]:
#         room["alive"].remove(eliminated)

#     # update urutan giliran clue
#     room["turn_order"] = [p for p in room["turn_order"] if p in room["alive"]]

#     # =========================
#     # VOTE ROUND 1
#     # =========================

#     if room["stage"] == "vote1":

#         if eliminated == room["undercover"]:

#             for p in room["players"]:
#                 if room["roles"][p] == "civilian":
#                     add_score(str(p), 1)

#             await end_game(context, room_id, "Civilian")
#             return

#         else:

#             room["stage"] = "clue2"
#             room["round"] = 1
#             room["turn_index"] = 0
#             room["votes"] = {}

#             room["turn_order"] = room["alive"].copy()
#             random.shuffle(room["turn_order"])

#             await broadcast(context, room, "Civilian tereliminasi\nClue round 2 dimulai")

#             await next_turn(context, room_id)
#             return

#     # =========================
#     # VOTE ROUND 2
#     # =========================

#     if room["stage"] == "vote2":

#         if eliminated == room["undercover"]:

#             for p in room["alive"]:
#                 if room["roles"][p] == "civilian":
#                     add_score(str(p), 1)

#             await end_game(context, room_id, "Civilian")

#         else:

#             add_score(str(room["undercover"]), 2)

#             await end_game(context, room_id, "Undercover")
            

# async def start_rps(context, room_id, players):

#     room = rooms[room_id]

#     room["rps_players"] = players
#     room["rps_choice"] = {}

#     keyboard = [[
#         InlineKeyboardButton("✊ Batu", callback_data=f"rps_{room_id}_rock"),
#         InlineKeyboardButton("✌ Gunting", callback_data=f"rps_{room_id}_scissor"),
#         InlineKeyboardButton("✋ Kertas", callback_data=f"rps_{room_id}_paper"),
#     ]]

#     markup = InlineKeyboardMarkup(keyboard)

#     for p in players:
#         await context.bot.send_message(
#             p,
#             "⚔ Tie Vote!\nMainkan Batu Gunting Kertas",
#             reply_markup=markup
#         )

# async def finish_vote_rps(context, room_id, loser):

#     room = rooms[room_id]

#     room["alive"].remove(loser)

#     await broadcast(
#         context,
#         room,
#         f"{(await context.bot.get_chat(loser)).first_name} kalah RPS dan dieliminasi"
#     )

#     await finish_vote(context, room_id)


# async def continue_after_rps(context, room_id):

#     room = rooms[room_id]

#     eliminated = None

#     for p in room["players"]:
#         if p not in room["alive"]:
#             eliminated = p

#     # vote round 1
#     if room["stage"] == "vote1":

#         if eliminated == room["undercover"]:

#             for p in room["players"]:
#                 if room["roles"][p] == "civilian":
#                     add_score(str(p),1)

#             await end_game(context, room_id, "Civilian")

#         else:

#             room["stage"] = "clue2"
#             room["round"] = 1
#             room["turn_index"] = 0
#             room["votes"] = {}

#             room["turn_order"] = room["alive"].copy()
#             random.shuffle(room["turn_order"])

#             await broadcast(context, room, "Clue round 2 dimulai")

#             await next_turn(context, room_id)

#     # vote round 2
#     elif room["stage"] == "vote2":

#         if eliminated == room["undercover"]:

#             for p in room["alive"]:
#                 if room["roles"][p] == "civilian":
#                     add_score(str(p),1)

#             await end_game(context, room_id, "Civilian")

#         else:

#             add_score(str(room["undercover"]),2)

#             await end_game(context, room_id, "Undercover")


# # =============================
# # END GAME
# # =============================

# async def end_game(context, room_id, winner):

#     room = rooms[room_id]

#     category = room["category"]

#     civ_word = None
#     unc_word = None

#     for p in room["players"]:

#         if room["roles"][p] == "civilian":

#             civ_word = room["words"][p]

#         else:

#             unc_word = room["words"][p]

#     text = f"""
#         🏆 GAME SELESAI

# Winner: {winner}

# Kategori: {category}

# Civilian word: {civ_word}
# Undercover word: {unc_word}

# Score:
# """

#     for p in room["players"]:

#         user = await context.bot.get_chat(p)

#         score = leaderboard.get(str(p), 0)

#         text += f"{user.first_name}: {score}\n"

#     keyboard = [

#         [InlineKeyboardButton("▶ Next Round", callback_data=f"next_{room_id}")],

#         [InlineKeyboardButton("🔄 Reset Score", callback_data=f"reset_score_{room_id}")],

#         [InlineKeyboardButton("❌ Selesai", callback_data=f"finish_{room_id}")]
#     ]

#     markup = InlineKeyboardMarkup(keyboard)

#     await broadcast(context, room, text, markup)



# async def show_leaderboard(context, room):


#     ranking = sorted(
#         leaderboard.items(),
#         key=lambda x: x[1],
#         reverse=True
#     )

#     text = "🏆 FINAL RANKING\n\n"

#     medals = ["🥇", "🥈", "🥉"]

#     for i, (uid, score) in enumerate(ranking[:3]):

#         user = await context.bot.get_chat(int(uid))

#         text += f"{medals[i]} {user.first_name} - {score}\n"

#     await broadcast(context, room, text)


# async def next_round(context, room):

#     room["clues"] = {}
#     room["votes"] = {}

#     room["stage"] = "clue1"
#     room["round"] = 1
#     room["turn_index"] = 0

#     room["alive"] = room["players"].copy()

#     await start_game(context, room["id"])


# async def waiting_room(context, room_id):

#     room = rooms.get(room_id)

#     if not room:
#         return

#     text = "🎮 WAITING ROOM\n\nPlayers Ready:\n"

#     if not room["next_players"]:
#         text += "- Belum ada pemain\n"
#     else:
#         for p in room["next_players"]:
#             user = await context.bot.get_chat(p)
#             text += f"- {user.first_name}\n"

#     keyboard = [
#         [InlineKeyboardButton("🔄 Refresh Player", callback_data=f"refresh_wait_{room_id}")],
#         [InlineKeyboardButton("▶ Start Round", callback_data=f"start_next_{room_id}")]
#     ]

#     markup = InlineKeyboardMarkup(keyboard)

#     await context.bot.send_message(
#         room["host"],
#         text,
#         reply_markup=markup
#     )




import random
from core.room_manager import rooms

def load_words():
    with open("../mobile/assets/words.txt") as f:
        return [line.strip().split(",") for line in f]

word_pairs = load_words()

def start_game(code):
    room = rooms[code]
    players = room["players"]

    pair = random.choice(word_pairs)
    civ_word, under_word = pair

    undercover_index = random.randint(0, len(players) - 1)

    for i, p in enumerate(players):
        if i == undercover_index:
            p["role"] = "undercover"
            p["word"] = under_word
        else:
            p["role"] = "civilian"
            p["word"] = civ_word

    room["started"] = True

    # 🔥 TAMBAHAN
    room["phase"] = "clue"
    room["round"] = 1
    room["votes"] = {}
    room["status"] = "playing"

    return room

def get_player_view(code, player_id):
    room = rooms[code]
    player = next(p for p in room["players"] if p["id"] == player_id)

    return {
        "role": player["role"],
        "word": player["word"],
        "players": room["players"]
    }
    
def vote_player(code, voter_id, target_id):
    room = rooms[code]

    room["votes"][voter_id] = target_id

    # jika semua sudah vote
    if len(room["votes"]) == len(room["players"]):
        return finish_vote(code)

    return {"status": "waiting"}


def finish_vote(code):
    room = rooms[code]

    count = {}

    for v in room["votes"].values():
        count[v] = count.get(v, 0) + 1

    eliminated = max(count, key=count.get)

    room["players"] = [p for p in room["players"] if p["id"] != eliminated]

    room["votes"] = {}

    return {
        "eliminated": eliminated,
        "players": room["players"]
    }

def get_room_state(room_id):
    room = rooms.get(room_id)
    if not room:
        return None

    return {
        "stage": room.get("stage"),
        "round": room.get("round"),
        "current_turn": room.get("current_turn"),
        "players": room.get("players"),
        "alive": room.get("alive"),
        "clues": room.get("clues"),
        "votes": room.get("votes"),
    }