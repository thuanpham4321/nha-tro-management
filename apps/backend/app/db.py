import os
from sqlalchemy import create_engine, String, Integer, ForeignKey, UniqueConstraint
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
    __table_args__ = (UniqueConstraint("row_id", "code"),)
    id: Mapped[int] = mapped_column(primary_key=True)
    row_id: Mapped[int] = mapped_column(ForeignKey("rows.id"))
    code: Mapped[str] = mapped_column(String(12), unique=True)
    occupancy: Mapped[str] = mapped_column(String(20), default="EMPTY")
    availability: Mapped[str] = mapped_column(String(20), default="READY")

def database_url():
    return os.environ.get("DATABASE_URL", "postgresql+psycopg://rental:local_demo@localhost:5432/rental")

engine = create_engine(database_url(), pool_pre_ping=True)
Session = sessionmaker(bind=engine)
