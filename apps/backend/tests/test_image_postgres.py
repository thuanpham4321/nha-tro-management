import os
import boto3
import pytest
from moto import mock_aws
from app.db import Session
from app.image_repository import ImageRepository, ImageRecord
from app.image_store import ImageStore

@pytest.mark.skipif(os.environ.get("TEST_POSTGRES") != "1", reason="Requires disposable migrated PostgreSQL")
@mock_aws
def test_image_metadata_with_postgres():
    client = boto3.client("s3", region_name="us-east-1")
    client.create_bucket(Bucket="rental-demo")
    with Session() as session:
        repository = ImageRepository(session, ImageStore(client=client, bucket="rental-demo"))
        record = repository.save(b"demo image bytes", "image/png")
        try:
            assert repository.read(record.id) == b"demo image bytes"
            assert record.size_bytes == 16
        finally:
            session.delete(session.get(ImageRecord, record.id))
            session.commit()
