"""Image metadata and object storage coordination."""
from datetime import datetime, timezone
from hashlib import sha256
from sqlalchemy import String, Integer, DateTime
from sqlalchemy.orm import Mapped, mapped_column
from .db import Base

class ImageRecord(Base):
    __tablename__ = "image_records"
    id: Mapped[int] = mapped_column(primary_key=True)
    object_key: Mapped[str] = mapped_column(String(100), unique=True)
    content_type: Mapped[str] = mapped_column(String(100))
    size_bytes: Mapped[int] = mapped_column(Integer)
    checksum: Mapped[str] = mapped_column(String(64))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))

class ImageRepository:
    def __init__(self, session, store):
        self.session = session
        self.store = store

    def save(self, content: bytes, content_type: str) -> ImageRecord:
        key = self.store.save(content, content_type)
        record = ImageRecord(object_key=key, content_type=content_type,
                             size_bytes=len(content), checksum=sha256(content).hexdigest(),
                             created_at=datetime.now(timezone.utc))
        self.session.add(record)
        self.session.commit()
        self.session.refresh(record)
        return record

    def read(self, image_id: int) -> bytes:
        record = self.session.get(ImageRecord, image_id)
        if record is None:
            raise LookupError("Image not found")
        return self.store.read(record.object_key)
