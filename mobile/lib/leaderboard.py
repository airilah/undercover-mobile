import json
import os

FILE = "leaderboard.json"


# =========================
# LOAD LEADERBOARD
# =========================

def load():

    if not os.path.exists(FILE):
        return {}

    try:
        with open(FILE, "r", encoding="utf-8") as f:
            data = json.load(f)

            if isinstance(data, dict):
                return data
            else:
                return {}

    except:
        return {}


# =========================
# SAVE LEADERBOARD
# =========================

def save(data):

    try:
        with open(FILE, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2)

    except:
        pass


# =========================
# GLOBAL DATA
# =========================

leaderboard = load()


# =========================
# ADD SCORE
# =========================

def add_score(user_id, score):

    global leaderboard

    uid = str(user_id)

    leaderboard[uid] = leaderboard.get(uid, 0) + score

    save(leaderboard)


# =========================
# GET SCORE
# =========================

def get_score(user_id):

    uid = str(user_id)

    return leaderboard.get(uid, 0)


# =========================
# RESET SCORE
# =========================

def reset_scores():

    global leaderboard

    leaderboard = {}

    save(leaderboard)