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
        result = session.execute(select(Row.code, Row.name, func.count(Room.id)).outerjoin(Room).group_by(Row.id, Row.code, Row.name).order_by(Row.code))
        return [{"code": code, "name": name, "room_count": count} for code, name, count in result]

@app.get("/api/v1/rooms")
def rooms(row: str | None = None, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100)):
    with Session() as session:
        query = select(Room)
        if row:
            query = query.join(Row).where(Row.code == row)
        total = session.scalar(select(func.count()).select_from(query.subquery()))
        items = session.scalars(query.order_by(Room.code).offset((page-1)*page_size).limit(page_size))
        return {"items": [{"code": r.code, "occupancy": r.occupancy, "availability": r.availability} for r in items], "total": total, "page": page, "page_size": page_size}

from .meter_photo_api import router as meter_photo_router
app.include_router(meter_photo_router)
