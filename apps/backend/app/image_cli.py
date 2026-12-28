"""Local image import and export for development fixtures."""
import argparse
import mimetypes
from pathlib import Path
from .db import Session
from .image_store import ImageStore
from .image_repository import ImageRepository

def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    put = commands.add_parser("import")
    put.add_argument("file", type=Path)
    get = commands.add_parser("export")
    get.add_argument("id", type=int)
    get.add_argument("file", type=Path)
    args = parser.parse_args()
    with Session() as session:
        repository = ImageRepository(session, ImageStore())
        if args.command == "import":
            content_type, _ = mimetypes.guess_type(args.file.name)
            if not content_type or not content_type.startswith("image/"):
                parser.error("Expected an image file")
            record = repository.save(args.file.read_bytes(), content_type)
            print(record.id)
        else:
            args.file.write_bytes(repository.read(args.id))

if __name__ == "__main__":
    main()
