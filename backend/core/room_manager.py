# import random

# rooms = {}


# def create_room(host, chat):

#     room_id = random.randint(1000, 9999)

#     while room_id in rooms:
#         room_id = random.randint(1000, 9999)

#     rooms[room_id] = {

#         "id": room_id,

#         "host": host,
#         "chat": chat,

#         "players": [host],
#         "alive": [],

#         "roles": {},  
#         "words": {},   

#         "clues": {},

#         "votes": {},

#         "turn_order": [],

#         "round": 1,

#         "undercover": None,

#         "current_turn": None,
#         "clue_done": False,

#         "next_players": set() 
#     }

#     return room_id


# def join_room(room_id, user):

#     if room_id not in rooms:
#         return False

#     if user not in rooms[room_id]["players"]:
#         rooms[room_id]["players"].append(user)

#     return True


# def get_room(room_id):

#     return rooms.get(room_id)




import random
import string

rooms = {}

def generate_code():
    return ''.join(random.choices(string.ascii_uppercase, k=5))

def create_room():
    code = generate_code()
    rooms[code] = {
        "players": [],
        "started": False,
        "game_state": {}
    }
    return code

def join_room(code, name):
    player_id = str(len(rooms[code]["players"]) + 1)

    player = {
        "id": player_id,
        "name": name,
        "is_alive": True,
        "role": None,
        "word": None
    }

    rooms[code]["players"].append(player)
    return player

def get_room(code):
    return rooms.get(code)