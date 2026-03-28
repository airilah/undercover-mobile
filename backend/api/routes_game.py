from fastapi import APIRouter
from core.room_manager import create_room, join_room, get_room
from core.game_manager import start_game, get_player_view
import random

router = APIRouter()

WORDS = []

def load_words():
    global WORDS
    with open("../mobile/assets/words.txt", encoding="utf-8") as f:
        for line in f:
            parts = line.strip().split("|")
            if len(parts) == 3:
                WORDS.append(parts)

load_words()

@router.get("/words/random")
def get_random_word():
    word = random.choice(WORDS)

    return {
        "category": word[0],
        "civilian": word[1],
        "undercover": word[2]
    }

@router.post("/create-room")
def create():
    return {"room_code": create_room()}

@router.post("/join-room")
def join(data: dict):
    return join_room(data["code"], data["name"])

@router.get("/room/{code}")
def room(code: str):
    return get_room(code)

@router.post("/start-game")
def start(data: dict):
    return start_game(data["code"])

@router.get("/player/{code}/{id}")
def player(code: str, id: str):
    return get_player_view(code, id)