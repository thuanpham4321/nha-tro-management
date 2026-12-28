"""Demo meter photo endpoints. No production integration."""
import base64
import binascii
import os
from datetime import datetime
from decimal import Decimal
from typing import Literal
from fastapi import APIRouter, HTTPException, Response
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from .db import Session, Room
from .image_repository import ImageRecord
from .image_store import ImageStore
from .meter_images import MeterPhoto

router = APIRouter(prefix="/api/v1/demo/meter-photos")

class PhotoInput(BaseModel):
    room_code: str
    period: str = Field(pattern=r"^\d{4}-(0[1-9]|1[0-2])$")
    kind: Literal["ELECTRIC", "WATER"]
    reading: Decimal = Field(ge=0, max_digits=14, decimal_places=3)
    captured_at: datetime
    content_type: Literal["image/jpeg", "image/png", "image/webp"]
    image_base64: str = Field(max_length=14_000_000)

def demo_only():
    if os.environ.get("APP_ENV") not in {"dev", "test"}:
        raise HTTPException(404)

def describe(photo, room_code):
    return {"id": photo.id, "room_code": room_code, "period": photo.period,
            "kind": photo.kind, "reading": str(photo.reading),
            "captured_at": photo.captured_at.isoformat()}

@router.post("", status_code=201)
def upload(data: PhotoInput):
    demo_only()
    try:
        content = base64.b64decode(data.image_base64, validate=True)
    except (ValueError, binascii.Error):
        raise HTTPException(422, "Invalid image encoding")
    if not content or len(content) > 10_000_000:
        raise HTTPException(422, "Image must be between 1 byte and 10 MB")
    with Session() as session:
        room = session.scalar(select(Room).where(Room.code == data.room_code))
        if room is None:
            raise HTTPException(404, "Room not found")
        existing = session.scalar(select(MeterPhoto).where(
            MeterPhoto.room_id == room.id, MeterPhoto.period == data.period,
            MeterPhoto.kind == data.kind))
        if existing:
            raise HTTPException(409, "Photo already recorded for this period")
        store = ImageStore()
        key = store.save(content, data.content_type)
        from hashlib import sha256
        image = ImageRecord(object_key=key, content_type=data.content_type,
                            size_bytes=len(content), checksum=sha256(content).hexdigest(),
                            created_at=datetime.now().astimezone())
        session.add(image)
        session.flush()
        photo = MeterPhoto(room_id=room.id, image_id=image.id, period=data.period,
                           kind=data.kind, reading=data.reading, captured_at=data.captured_at)
        session.add(photo)
        try:
            session.commit()
        except IntegrityError:
            session.rollback()
            raise HTTPException(409, "Photo already recorded for this period")
        session.refresh(photo)
        return describe(photo, room.code)

@router.get("")
def list_photos(room_code: str, kind: Literal["ELECTRIC", "WATER"], period: str | None = None):
    demo_only()
    with Session() as session:
        query = select(MeterPhoto).join(Room).where(Room.code == room_code, MeterPhoto.kind == kind)
        if period:
            query = query.where(MeterPhoto.period <= period)
        photos = session.scalars(query.order_by(MeterPhoto.period.desc()).limit(2))
        return [describe(photo, room_code) for photo in photos]

@router.get("/{photo_id}/image")
def image(photo_id: int):
    demo_only()
    with Session() as session:
        photo = session.get(MeterPhoto, photo_id)
        record = session.get(ImageRecord, photo.image_id) if photo else None
        if record is None:
            raise HTTPException(404)
        return Response(ImageStore().read(record.object_key), media_type=record.content_type)
