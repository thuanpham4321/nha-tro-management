import base64
from datetime import datetime, timezone
import boto3
from moto import mock_aws
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from app.db import Base, Row, Room
from app.main import app
from app.image_store import ImageStore
from app import meter_photo_api

@mock_aws
def test_meter_photo_comparison(monkeypatch):
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(engine)
    sessions = sessionmaker(bind=engine)
    with sessions() as session:
        row = Row(code="A", name="Dãy A")
        session.add(row)
        session.flush()
        session.add(Room(row_id=row.id, code="A012"))
        session.commit()
    client = boto3.client("s3", region_name="us-east-1")
    client.create_bucket(Bucket="meter-demo")
    monkeypatch.setenv("APP_ENV", "test")
    monkeypatch.setattr(meter_photo_api, "Session", sessions)
    monkeypatch.setattr(meter_photo_api, "ImageStore", lambda: ImageStore(client=client, bucket="meter-demo"))
    with TestClient(app) as api:
        payload = {"room_code":"A012", "kind":"ELECTRIC", "reading":"1250.123",
                   "captured_at":datetime.now(timezone.utc).isoformat(), "content_type":"image/png",
                   "image_base64":base64.b64encode(b"demo").decode()}
        for period in ("2026-01", "2026-02"):
            assert api.post("/api/v1/demo/meter-photos", json={**payload, "period":period}).status_code == 201
        assert api.post("/api/v1/demo/meter-photos", json={**payload, "period":"2026-02"}).status_code == 409
        photos = api.get("/api/v1/demo/meter-photos", params={"room_code":"A012","kind":"ELECTRIC"}).json()
        assert [p["period"] for p in photos] == ["2026-02", "2026-01"]
        assert api.get("/api/v1/demo/meter-photos/" + str(photos[0]["id"]) + "/image").content == b"demo"
