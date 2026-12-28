"""Exercise the existing room browsing contract with 800 synthetic rooms."""
from collections import Counter

from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app import main
from app.db import Base, Room
from app.seed import seed


def test_browse_all_rows_with_independent_status_filters(monkeypatch):
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    sessions = sessionmaker(bind=engine)
    occupancies = ("EMPTY", "RESERVED", "OCCUPIED")
    availabilities = ("READY", "REPAIR", "INACTIVE")
    expected = []
    try:
        with sessions() as session:
            seed(session)
            for room in sorted(session.query(Room).all(), key=lambda r: r.code):
                number = int(room.code[1:])
                room.occupancy = occupancies[number % len(occupancies)]
                room.availability = availabilities[(number // 3) % len(availabilities)]
                expected.append({"code": room.code, "row": room.code[0],
                                 "occupancy": room.occupancy, "availability": room.availability})
            session.commit()
        monkeypatch.setattr(main, "Session", sessions)
        with TestClient(main.app) as client:
            collected = []
            for page in range(1, 41):
                response = client.get("/api/v1/rooms", params={"page": page, "page_size": 20})
                assert response.status_code == 200
                data = response.json()
                assert data["total"] == 800
                collected.extend(r["code"] for r in data["items"])
            assert collected == [r["code"] for r in expected]
            assert len(set(collected)) == 800
            assert client.get("/api/v1/rooms", params={"page": 41}).json()["items"] == []

            for row in "ABCDEFGH":
                for occupancy in occupancies:
                    for availability in availabilities:
                        matching = [r for r in expected if r["row"] == row
                                    and r["occupancy"] == occupancy and r["availability"] == availability]
                        data = client.get("/api/v1/rooms", params={
                            "row": row.lower(), "occupancy": occupancy,
                            "availability": availability, "page_size": 100,
                        }).json()
                        assert data["total"] == len(matching)
                        assert [r["code"] for r in data["items"]] == [r["code"] for r in matching]
                        assert data["filter_summary"]["occupancy"][occupancy] == len(matching)
                        assert data["filter_summary"]["availability"][availability] == len(matching)
                        assert data["filter_summary"]["available"] == (
                            len(matching) if occupancy == "EMPTY" and availability == "READY" else 0
                        )

            matches = [r for r in expected if r["row"] == "B" and "B01" in r["code"]]
            data = client.get("/api/v1/rooms", params={"row": "B", "q": "b01", "page_size": 3}).json()
            assert data["total"] == len(matches)
            assert [r["code"] for r in data["items"]] == [r["code"] for r in matches[:3]]
            assert Counter(r["occupancy"] for r in matches) == Counter({
                k: v for k, v in data["filter_summary"]["occupancy"].items() if v
            })
    finally:
        engine.dispose()
