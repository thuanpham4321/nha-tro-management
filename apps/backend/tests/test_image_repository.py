from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from app.db import Base
from app.image_repository import ImageRepository

class MemoryStore:
    def __init__(self):
        self.objects = {}

    def save(self, content, content_type):
        key = str(len(self.objects))
        self.objects[key] = content
        return key

    def read(self, key):
        return self.objects[key]

def test_image_metadata_round_trip():
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with Session(engine) as session:
        repository = ImageRepository(session, MemoryStore())
        record = repository.save(b"sample", "image/png")
        assert record.size_bytes == 6
        assert len(record.checksum) == 64
        assert repository.read(record.id) == b"sample"
