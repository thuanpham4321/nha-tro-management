from io import BytesIO
from unittest.mock import Mock
from app.image_store import ImageStore

def test_image_store_round_trip():
    client = Mock()
    store = ImageStore(client=client, bucket="demo")
    key = store.save(b"demo-image", "image/png")
    client.put_object.assert_called_once_with(Bucket="demo", Key=key, Body=b"demo-image", ContentType="image/png")
    client.get_object.return_value = {"Body": BytesIO(b"demo-image")}
    assert store.read(key) == b"demo-image"
