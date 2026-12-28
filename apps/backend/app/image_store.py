"""S3-compatible image persistence for local development."""
import os
from uuid import uuid4
import boto3

class ImageStore:
    def __init__(self, client=None, bucket=None):
        self.bucket = bucket or os.environ["IMAGE_BUCKET"]
        self.client = client or boto3.client("s3", endpoint_url=os.environ.get("S3_ENDPOINT"))

    def save(self, content: bytes, content_type: str) -> str:
        key = f"images/{uuid4()}"
        self.client.put_object(Bucket=self.bucket, Key=key, Body=content, ContentType=content_type)
        return key

    def read(self, key: str) -> bytes:
        response = self.client.get_object(Bucket=self.bucket, Key=key)
        with response["Body"] as body:
            return body.read()
