import os
from sqlalchemy import create_engine, String, Integer, ForeignKey, UniqueConstraint, CheckConstraint, Index
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, sessionmaker

class Base(DeclarativeBase):
    pass

class Row(Base):
    __tablename__ = "rows"
    id: Mapped[int] = mapped_column(primary_key=True)
    code: Mapped[str] = mapped_column(String(8), unique=True)
    name: Mapped[str] = mapped_column(String(80))

class Room(Base):
    __tablename__ = "rooms"
    __table_args__ = (
        UniqueConstraint("row_id", "code"),
        CheckConstraint("occupancy IN ('EMPTY','RESERVED','OCCUPIED')", name="ck_rooms_occupancy"),
        CheckConstraint("availability IN ('READY','REPAIR','INACTIVE')", name="ck_rooms_availability"),
        Index("ix_rooms_row_status", "row_id", "occupancy", "availability"),
    )
    id: Mapped[int] = mapped_column(primary_key=True)
    row_id: Mapped[int] = mapped_column(ForeignKey("rows.id"))
    code: Mapped[str] = mapped_column(String(12), unique=True)
    occupancy: Mapped[str] = mapped_column(String(20), default="EMPTY")
    availability: Mapped[str] = mapped_column(String(20), default="READY")
    version: Mapped[int] = mapped_column(Integer, default=1, server_default="1")

def database_url():
    return os.environ.get("DATABASE_URL", "postgresql+psycopg://rental:local_demo@localhost:5432/rental")

engine = create_engine(database_url(), pool_pre_ping=True)
Session = sessionmaker(bind=engine)
