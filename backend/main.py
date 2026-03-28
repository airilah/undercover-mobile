from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from api.routes_game import router as game_router

app = FastAPI()

# ✅ WAJIB supaya Flutter bisa connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(game_router, prefix="/game")

@app.get("/")
def root():
    return {"message": "Undercover API running"}