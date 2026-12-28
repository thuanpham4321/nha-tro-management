"""Read-only inventory queries. Occupancy and availability are independent."""
from sqlalchemy import case, func, select
from .db import Room, Row

OCCUPANCIES = ("EMPTY", "RESERVED", "OCCUPIED")
AVAILABILITIES = ("READY", "REPAIR", "INACTIVE")


def list_rows(session):
    """Inventory totals come from rooms, including rows with no rooms."""
    count_when = lambda condition: func.count(case((condition, 1)))
    records = session.execute(
        select(Row.code, Row.name, func.count(Room.id),
               count_when(Room.occupancy == "OCCUPIED"),
               count_when(Room.occupancy == "EMPTY"),
               count_when(Room.occupancy == "RESERVED"),
               count_when((Room.occupancy == "EMPTY") & (Room.availability == "READY")))
        .outerjoin(Room, Room.row_id == Row.id)
        .group_by(Row.id, Row.code, Row.name).order_by(Row.code)
    )
    return [{"code": code, "name": name, "room_count": total,
             "occupancy_counts": {"OCCUPIED": occupied, "EMPTY": empty, "RESERVED": reserved},
             "available_count": available}
            for code, name, total, occupied, empty, reserved, available in records]


def room_view(room, row_code):
    return {"id": room.id, "code": room.code, "row": row_code,
            "occupancy": room.occupancy, "availability": room.availability, "version": room.version}


def list_rooms(session, *, row=None, q=None, occupancy=None, availability=None,
               page=1, page_size=20):
    query = select(Room, Row.code).join(Row, Room.row_id == Row.id)
    if row:
        query = query.where(Row.code == row.strip().upper())
    if q:
        # Escape SQL LIKE wildcards so search always means a literal substring.
        value = q.strip().upper().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
        query = query.where(func.upper(Room.code).like(f"%{value}%", escape="\\"))
    if occupancy:
        query = query.where(Room.occupancy == occupancy)
    if availability:
        query = query.where(Room.availability == availability)
    matches = query.subquery()
    total = session.scalar(select(func.count()).select_from(matches))
    occupancy_counts = dict(session.execute(
        select(matches.c.occupancy, func.count()).group_by(matches.c.occupancy)).all())
    availability_counts = dict(session.execute(
        select(matches.c.availability, func.count()).group_by(matches.c.availability)).all())
    records = session.execute(query.order_by(Room.code).offset((page - 1) * page_size).limit(page_size))
    return {"items": [room_view(room, code) for room, code in records],
            "total": total, "page": page, "page_size": page_size,
            "filter_summary": {
                "occupancy": {key: occupancy_counts.get(key, 0) for key in OCCUPANCIES},
                "availability": {key: availability_counts.get(key, 0) for key in AVAILABILITIES},
                "available": session.scalar(select(func.count()).select_from(matches).where(
                    matches.c.occupancy == "EMPTY", matches.c.availability == "READY"))
            }}


def get_room(session, room_id):
    record = session.execute(select(Room, Row.code).join(Row, Room.row_id == Row.id)
                             .where(Room.id == room_id)).first()
    return room_view(*record) if record else None


class InventoryConflict(ValueError):
    """The inventory changed since the preview or edit was prepared."""


def preview_rooms(session, row_id, start, count):
    """Prepare a batch without modifying inventory."""
    row = session.get(Row, row_id)
    if row is None:
        raise LookupError("Row not found")
    if not 1 <= start <= 999 or not 1 <= count <= 100 or start + count - 1 > 999:
        raise ValueError("Invalid room range")
    codes = [f"{row.code}{number:03}" for number in range(start, start + count)]
    existing = set(session.scalars(select(Room.code).where(Room.code.in_(codes))))
    return {"codes": codes, "collisions": [code for code in codes if code in existing]}


def create_rooms(session, row_id, start, count):
    """Internal transaction operation. Caller owns commit/rollback."""
    # Serialize concurrent batches for the same row in PostgreSQL.
    row = session.scalar(select(Row).where(Row.id == row_id).with_for_update())
    if row is None:
        raise LookupError("Row not found")
    preview = preview_rooms(session, row_id, start, count)
    if preview["collisions"]:
        raise InventoryConflict("Room codes already exist")
    session.add_all(Room(row_id=row_id, code=code, occupancy="EMPTY", availability="READY")
                    for code in preview["codes"])
    session.flush()
    return preview["codes"]


def change_availability(session, room_id, availability, expected_version):
    """Change readiness only. Occupancy belongs to tenancy workflows."""
    from sqlalchemy import update
    if availability not in AVAILABILITIES:
        raise ValueError("Invalid availability")
    result = session.execute(update(Room).where(Room.id == room_id, Room.version == expected_version)
                             .values(availability=availability, version=Room.version + 1))
    if result.rowcount != 1:
        raise InventoryConflict("Room missing or version changed")
    session.flush()
