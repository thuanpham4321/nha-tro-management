"""Check the running local demo stack."""
import os
import urllib.request
import json
from sqlalchemy import select, func
from .db import Session, Row, Room
from .image_store import ImageStore

def main():
    if os.environ.get("APP_ENV") != "dev":
        raise SystemExit("Local demo only")
    with urllib.request.urlopen("http://localhost:8000/api/v1/ready", timeout=10) as response:
        assert json.load(response)["status"] == "ready"
    with Session() as session:
        assert session.scalar(select(func.count()).select_from(Row)) == 8
        assert session.scalar(select(func.count()).select_from(Room)) == 800
    store = ImageStore()
    key = store.save(b"local demo storage check", "application/octet-stream")
    try:
        assert store.read(key) == b"local demo storage check"
    finally:
        store.client.delete_object(Bucket=store.bucket, Key=key)
    print("Local API, 8 rows, 800 rooms and S3 round trip OK")

if __name__ == "__main__":
    main()
