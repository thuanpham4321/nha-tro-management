from fastapi import FastAPI, Query, HTTPException
from sqlalchemy import select, func, text
from .db import Session, Row, Room, engine

app = FastAPI(title="Rental Management", version="1.0.0")

@app.get("/api/v1/health")
def health():
    return {"status": "ok"}

@app.get("/api/v1/ready")
def ready():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
    except Exception:
        raise HTTPException(503, "Database unavailable")
    return {"status": "ready"}

@app.get("/api/v1/rows")
def rows():
    with Session() as session:
        return list_rows(session)

from typing import Literal
from .inventory import list_rooms, get_room, list_rows

@app.get("/api/v1/rooms")
def rooms(row: str | None = Query(None, max_length=8),
          q: str | None = Query(None, max_length=80),
          occupancy: Literal["EMPTY", "RESERVED", "OCCUPIED"] | None = None,
          availability: Literal["READY", "REPAIR", "INACTIVE"] | None = None,
          page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100)):
    with Session() as session:
        return list_rooms(session, row=row, q=q, occupancy=occupancy,
                          availability=availability, page=page, page_size=page_size)

@app.get("/api/v1/rooms/{room_id}")
def room_detail(room_id: int):
    with Session() as session:
        room = get_room(session, room_id)
        if room is None:
            raise HTTPException(404, "Room not found")
        return room

from .meter_photo_api import router as meter_photo_router
app.include_router(meter_photo_router)
