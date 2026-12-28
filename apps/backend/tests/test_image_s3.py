import boto3
from moto import mock_aws
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from app.db import Base
from app.image_repository import ImageRepository
from app.image_store import ImageStore

@mock_aws
def test_s3_image_round_trip():
    client = boto3.client("s3", region_name="us-east-1")
    client.create_bucket(Bucket="rental-demo")
    engine = create_engine("sqlite://")
    Base.metadata.create_all(engine)
    with Session(engine) as session:
        repository = ImageRepository(session, ImageStore(client=client, bucket="rental-demo"))
        record = repository.save(b"synthetic image", "image/png")
        assert repository.read(record.id) == b"synthetic image"
        assert client.head_object(Bucket="rental-demo", Key=record.object_key)["ContentLength"] == 15
