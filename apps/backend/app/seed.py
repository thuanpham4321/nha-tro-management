import os
from sqlalchemy import select
from .db import Session, Row, Room

def seed(session):
    for letter in "ABCDEFGH":
        row = session.scalar(select(Row).where(Row.code == letter))
        if row is None:
            row = Row(code=letter, name=f"Dãy {letter}")
            session.add(row)
            session.flush()
        existing = set(session.scalars(select(Room.code).where(Room.row_id == row.id)))
        for number in range(1, 101):
            code = f"{letter}{number:03}"
            if code not in existing:
                session.add(Room(row_id=row.id, code=code, occupancy="EMPTY", availability="READY"))
    session.commit()

if __name__ == "__main__":
    if os.environ.get("APP_ENV") not in {"dev", "test"}:
        raise SystemExit("Set APP_ENV=dev or test for synthetic seed")
    with Session() as session:
        seed(session)
