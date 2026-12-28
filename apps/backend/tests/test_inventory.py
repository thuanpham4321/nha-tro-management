from sqlalchemy import create_engine, select, func
from sqlalchemy.orm import Session
from app.db import Base, Row, Room
from app.seed import seed
from app.main import health

def test_health():
    assert health() == {"status": "ok"}

def test_seed_is_repeatable():
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with Session(engine) as session:
        seed(session)
        seed(session)
        assert session.scalar(select(func.count()).select_from(Row)) == 8
        assert session.scalar(select(func.count()).select_from(Room)) == 800
        assert set(session.scalars(select(Room.code))) == {
            f"{letter}{number:03}" for letter in "ABCDEFGH" for number in range(1, 101)
        }
