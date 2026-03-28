import random
from telegram import InlineKeyboardButton, InlineKeyboardMarkup
from telegram import Update
from telegram.ext import ContextTypes

from config import MIN_PLAYERS


# =====================
# GAME STATE
# =====================
class Game:

    def __init__(self):
        self.players = []
        self.all_players = []
        self.alive_players = []

        self.scores = {}

        self.roles = {}
        self.words = {}

        self.round = 1
        self.undercover = None

        self.category = ""
        self.civilian_word = ""
        self.undercover_word = ""

        self.word_index = 0
        self.last_word_message = None

        self.used_words = []


game = Game()


# =====================
# LOAD WORDS
# =====================
def load_words():
    data = []
    with open("words.txt", "r", encoding="utf-8") as f:
        for line in f:
            parts = line.strip().split("|")
            if len(parts) == 3:
                data.append(parts)
    return data


WORDS = load_words()


def get_words():
    return random.choice(WORDS)


# =====================
# START GAME
# =====================
async def start_offline(update: Update, context: ContextTypes.DEFAULT_TYPE):
    global game
    game = Game()

    await update.message.reply_text("Masukkan jumlah pemain")


# =====================
# HANDLE MESSAGE
# =====================
async def offline_message(update: Update, context: ContextTypes.DEFAULT_TYPE):

    text = update.message.text.strip()

    if not game.players:

        if not text.isdigit():
            await update.message.reply_text("Masukkan angka")
            return

        count = int(text)

        if count < 3:
            await update.message.reply_text("Minimal 3 pemain")
            return

        game.expected = count

        await update.message.reply_text("Masukkan nama pemain (pisahkan koma)")
        return

    if len(game.players) == 0:

        names = [x.strip() for x in text.split(",")]

        game.players = names.copy()
        game.all_players = names.copy()
        game.alive_players = names.copy()

        for p in names:
            game.scores[p] = game.scores.get(p, 0)

        assign_roles()

        await send_word(update.message.chat)


# =====================
# ASSIGN ROLE
# =====================
def assign_roles():

    category, civ, unc = get_words()

    game.category = category
    game.civilian_word = civ
    game.undercover_word = unc

    game.undercover = random.choice(game.players)

    for p in game.players:
        if p == game.undercover:
            game.roles[p] = "undercover"
            game.words[p] = unc
        else:
            game.roles[p] = "civilian"
            game.words[p] = civ


# =====================
# REVEAL
# =====================
async def send_word(chat):

    if game.word_index >= len(game.players):
        await start_clue(chat)
        return

    player = game.players[game.word_index]

    keyboard = [[InlineKeyboardButton("👀 Lihat Kata", callback_data="open")]]

    await chat.send_message(
        f"{player}\nKategori: {game.category}",
        reply_markup=InlineKeyboardMarkup(keyboard)
    )


# =====================
# CALLBACK
# =====================
async def offline_callback(update: Update, context: ContextTypes.DEFAULT_TYPE):

    query = update.callback_query
    await query.answer()

    data = query.data

    if data == "open":

        player = game.players[game.word_index]

        await query.message.reply_text(
            f"{player}\n{game.words[player]}"
        )

        await query.message.reply_text(
            "Next",
            reply_markup=InlineKeyboardMarkup([
                [InlineKeyboardButton("➡", callback_data="next")]
            ])
        )

    elif data == "next":

        game.word_index += 1
        await send_word(query.message.chat)

    elif data == "vote":

        keyboard = []
        for p in game.alive_players:
            keyboard.append([
                InlineKeyboardButton(p, callback_data=f"vote_{p}")
            ])

        await query.message.reply_text(
            f"Voting Round {game.round}",
            reply_markup=InlineKeyboardMarkup(keyboard)
        )

    elif data.startswith("vote_"):

        target = data.split("_")[1]
        await process_vote(query.message.chat, target)

    elif data == "next_round":

        game.players = game.all_players.copy()
        game.alive_players = game.players.copy()
        game.round = 1
        game.word_index = 0

        assign_roles()

        await send_word(query.message.chat)

    elif data == "reset":

        for p in game.scores:
            game.scores[p] = 0

        await query.message.reply_text("Score direset")

    elif data == "podium":

        ranking = sorted(game.scores.items(), key=lambda x: x[1], reverse=True)

        text = "🏆 PODIUM\n\n"
        medals = ["🥇", "🥈", "🥉"]

        for i, (p, s) in enumerate(ranking[:3]):
            text += f"{medals[i]} {p} ({s})\n"

        await query.message.reply_text(text)


# =====================
# CLUE
# =====================
async def start_clue(chat):

    order = game.alive_players.copy()
    random.shuffle(order)

    text = f"Clue Round {game.round}\n\n"

    for i, p in enumerate(order):
        text += f"{i+1}. {p}\n"

    keyboard = [[InlineKeyboardButton(
        f"🗳 Voting Round {game.round}",
        callback_data="offline_vote"
    )]]

    await chat.send_message(text, reply_markup=InlineKeyboardMarkup(keyboard))


# =====================
# VOTE LOGIC
# =====================
async def process_vote(chat, eliminated):

    # ================= ROUND 1 =================
    if game.round == 1:

        # ✅ BENAR → CIVILIAN MENANG
        if eliminated == game.undercover:

            for p in game.alive_players:
                if p != game.undercover:
                    game.scores[p] += 1

            await show_result(chat, "Civilian Menang")
            return

        # ❌ SALAH → LANJUT ROUND 2
        else:

            if eliminated in game.alive_players:
                game.alive_players.remove(eliminated)

            game.round = 2

            await chat.send_message(
                f"❌ {eliminated} bukan undercover\n\n➡ Masuk Clue Round 2"
            )

            await start_clue_round(chat)
            return

    # ================= ROUND 2 =================
    else:

        # ✅ BENAR → CIVILIAN MENANG
        if eliminated == game.undercover:

            for p in game.alive_players:
                if p != game.undercover:
                    game.scores[p] += 1

            await show_result(chat, "Civilian Menang")

        # ❌ SALAH → UNDERCOVER MENANG
        else:

            game.scores[game.undercover] += 2

            await show_result(chat, "Undercover Menang")

# =====================
# RESULT
# =====================
async def show_result(chat, winner):

    text = (
        f"🏁 GAME SELESAI\n\n"
        f"🏆 {winner}\n\n"
        f"Kategori: {game.category}\n"
        f"Civilian: {game.civilian_word}\n"
        f"Undercover: {game.undercover_word}\n\n"
        f"Undercover Player: {game.undercover}\n\n"
        f"Score:\n"
    )

    for p, s in game.scores.items():
        text += f"{p}: {s}\n"

    keyboard = [
        [InlineKeyboardButton("Next Round", callback_data="next_round")],
        [InlineKeyboardButton("Reset Score", callback_data="reset")],
        [InlineKeyboardButton("Podium", callback_data="podium")]
    ]

    await chat.send_message(text, reply_markup=InlineKeyboardMarkup(keyboard))