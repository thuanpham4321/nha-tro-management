"""Development meter photo records for visual comparison."""
from datetime import datetime
from decimal import Decimal
from sqlalchemy import ForeignKey, String, DateTime, Numeric, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column
from .db import Base
from .image_repository import ImageRepository, ImageRecord

class MeterPhoto(Base):
    __tablename__ = "meter_photos"
    __table_args__ = (UniqueConstraint("room_id", "period", "kind"),)
    id: Mapped[int] = mapped_column(primary_key=True)
    room_id: Mapped[int] = mapped_column(ForeignKey("rooms.id"))
    image_id: Mapped[int] = mapped_column(ForeignKey("image_records.id"))
    period: Mapped[str] = mapped_column(String(7))
    kind: Mapped[str] = mapped_column(String(10))
    reading: Mapped[Decimal] = mapped_column(Numeric(14, 3))
    captured_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
