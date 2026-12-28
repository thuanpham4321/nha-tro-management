"""S3-compatible image persistence for local development."""
import os
from uuid import uuid4
import boto3

def local_s3_client():
    client = boto3.client("s3", endpoint_url=os.environ.get("S3_ENDPOINT"))
    if os.environ.get("APP_ENV") == "dev" and os.environ.get("S3_ENDPOINT"):
        # S3Mock's HTTP connector can emit an invalid interim response to Expect.
        def omit_expect_header(request, **kwargs):
            if "Expect" in request.headers:
                del request.headers["Expect"]
        client.meta.events.register("before-send.s3.PutObject", omit_expect_header)
    return client

class ImageStore:
    def __init__(self, client=None, bucket=None):
        self.bucket = bucket or os.environ["IMAGE_BUCKET"]
        self.client = client or local_s3_client()

    def save(self, content: bytes, content_type: str) -> str:
        key = f"images/{uuid4()}"
        self.client.put_object(Bucket=self.bucket, Key=key, Body=content, ContentType=content_type)
        return key

    def read(self, key: str) -> bytes:
        response = self.client.get_object(Bucket=self.bucket, Key=key)
        with response["Body"] as body:
            return body.read()
