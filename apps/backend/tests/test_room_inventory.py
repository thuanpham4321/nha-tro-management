from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from app.db import Base, Row, Room
from app.main import app
from app import main


def test_inventory_filters_and_detail(monkeypatch):
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    sessions = sessionmaker(bind=engine)
    with sessions() as session:
        a = Row(code="A", name="Dãy A")
        b = Row(code="B", name="Dãy B")
        session.add_all([a, b])
        session.flush()
        session.add_all([
            Room(row_id=a.id, code="A001", occupancy="OCCUPIED", availability="REPAIR"),
            Room(row_id=a.id, code="A002", occupancy="EMPTY", availability="READY"),
            Room(row_id=a.id, code="A003", occupancy="RESERVED", availability="READY"),
            Room(row_id=b.id, code="B001", occupancy="EMPTY", availability="INACTIVE"),
        ])
        session.commit()
    monkeypatch.setattr(main, "Session", sessions)
    with TestClient(app) as client:
        result = client.get("/api/v1/rooms", params={"row": "a", "page_size": 2}).json()
        assert result["total"] == 3
        assert [r["code"] for r in result["items"]] == ["A001", "A002"]
        assert result["filter_summary"]["available"] == 1
        assert result["filter_summary"]["occupancy"]["OCCUPIED"] == 1
        second = client.get("/api/v1/rooms", params={"row": "A", "page_size": 2, "page": 2}).json()
        assert [r["code"] for r in second["items"]] == ["A003"]
        filtered = client.get("/api/v1/rooms", params={"occupancy": "EMPTY", "availability": "READY"}).json()
        assert filtered["total"] == 1
        assert filtered["items"][0]["code"] == "A002"
        found = client.get("/api/v1/rooms", params={"q": "a001"}).json()["items"][0]
        assert found["availability"] == "REPAIR" and found["occupancy"] == "OCCUPIED"
        assert client.get(f"/api/v1/rooms/{found['id']}").json() == found
        assert client.get("/api/v1/rooms/99999").status_code == 404
        assert client.get("/api/v1/rooms", params={"q": "%"}).json()["total"] == 0
        assert client.get("/api/v1/rooms", params={"occupancy": "UNKNOWN"}).status_code == 422
        assert client.get("/api/v1/rooms", params={"page_size": 101}).status_code == 422
    engine.dispose()


def test_inventory_batch_and_availability():
    from app.inventory import preview_rooms, create_rooms, change_availability, InventoryConflict
    import pytest
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with sessionmaker(bind=engine)() as session:
        row = Row(code="A", name="Dãy A")
        session.add(row)
        session.flush()
        assert preview_rooms(session, row.id, 1, 2)["collisions"] == []
        assert create_rooms(session, row.id, 1, 2) == ["A001", "A002"]
        assert preview_rooms(session, row.id, 2, 2)["collisions"] == ["A002"]
        with pytest.raises(InventoryConflict):
            create_rooms(session, row.id, 2, 2)
        with pytest.raises(ValueError):
            preview_rooms(session, row.id, 999, 2)
        room = session.scalar(select(Room).where(Room.code == "A001"))
        room.occupancy = "OCCUPIED"  # fixture representing an active tenancy
        session.flush()
        room_id, version = room.id, room.version
        change_availability(session, room_id, "REPAIR", version)
        session.refresh(room)
        assert room.occupancy == "OCCUPIED" and room.availability == "REPAIR"
        assert room.version == version + 1
        with pytest.raises(InventoryConflict):
            change_availability(session, room_id, "READY", version)
        with pytest.raises(ValueError):
            change_availability(session, room_id, "UNKNOWN", room.version)
        session.rollback()
    engine.dispose()

def test_row_summary_tracks_inventory(monkeypatch):
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    sessions = sessionmaker(bind=engine)
    with sessions() as session:
        row = Row(code="A", name="Dãy A")
        session.add_all([row, Row(code="B", name="Dãy B")])
        session.flush()
        session.add_all([
            Room(row_id=row.id, code="A001", occupancy="OCCUPIED", availability="REPAIR"),
            Room(row_id=row.id, code="A002", occupancy="EMPTY", availability="READY"),
            Room(row_id=row.id, code="A003", occupancy="EMPTY", availability="INACTIVE"),
            Room(row_id=row.id, code="A004", occupancy="RESERVED", availability="READY"),
        ])
        session.commit()
    monkeypatch.setattr(main, "Session", sessions)
    with TestClient(app) as client:
        rows = client.get("/api/v1/rows").json()
        assert rows[0] == {"code": "A", "name": "Dãy A", "room_count": 4,
                           "occupancy_counts": {"OCCUPIED": 1, "EMPTY": 2, "RESERVED": 1},
                           "available_count": 1}
        assert rows[1]["room_count"] == 0
        assert rows[1]["available_count"] == 0
        assert sum(rows[1]["occupancy_counts"].values()) == 0
    engine.dispose()
