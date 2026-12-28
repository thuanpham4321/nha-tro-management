import os
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select, func
from app.db import Session, Row, Room
from app.main import app

pytestmark = pytest.mark.skipif(os.environ.get("TEST_POSTGRES") != "1", reason="Requires disposable migrated PostgreSQL with demo seed")

def test_postgres_inventory():
    with Session() as session:
        assert session.scalar(select(func.count()).select_from(Row)) == 8
        codes = list(session.scalars(select(Room.code)))
        assert len(codes) == len(set(codes)) == 800
        assert set(codes) == {f"{letter}{n:03}" for letter in "ABCDEFGH" for n in range(1, 101)}

def test_inventory_api():
    with TestClient(app) as client:
        assert client.get("/api/v1/ready").status_code == 200
        rows = client.get("/api/v1/rows").json()
        assert len(rows) == 8
        assert all(row["room_count"] == 100 for row in rows)
        response = client.get("/api/v1/rooms", params={"row":"A","page_size":100})
        assert response.status_code == 200
        assert response.json()["total"] == 100
        assert len(response.json()["items"]) == 100
        assert client.get("/api/v1/rooms", params={"page_size":101}).status_code == 422

def test_image_table_migrated():
    from sqlalchemy import inspect
    from app.db import engine
    assert inspect(engine).has_table("image_records")
