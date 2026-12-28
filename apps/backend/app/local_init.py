"""Initialize the local demo stack."""
import os
import subprocess
import time
import boto3
from botocore.exceptions import BotoCoreError, ClientError
from .db import Session
from .seed import seed

def main():
    if os.environ.get("APP_ENV") != "dev":
        raise SystemExit("Local initialization requires APP_ENV=dev")
    client = boto3.client("s3", endpoint_url=os.environ["S3_ENDPOINT"])
    bucket = os.environ["IMAGE_BUCKET"]
    for attempt in range(60):
        try:
            client.list_buckets()
            break
        except (BotoCoreError, ClientError):
            if attempt == 59:
                raise
            time.sleep(2)
    if bucket not in {b["Name"] for b in client.list_buckets()["Buckets"]}:
        client.create_bucket(Bucket=bucket)
    subprocess.run(["alembic", "upgrade", "head"], check=True)
    with Session() as session:
        seed(session)
    print("Local demo initialized")

if __name__ == "__main__":
    main()
