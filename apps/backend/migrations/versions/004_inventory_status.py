"""Constrain independent room states and index row filters."""
from alembic import op
import sqlalchemy as sa
revision = "004_inventory_status"
down_revision = "003_meter_photos"
branch_labels = None
depends_on = None

def upgrade():
    op.add_column("rooms", sa.Column("version", sa.Integer(), nullable=False, server_default="1"))
    op.create_check_constraint("ck_rooms_occupancy", "rooms", "occupancy IN ('EMPTY','RESERVED','OCCUPIED')")
    op.create_check_constraint("ck_rooms_availability", "rooms", "availability IN ('READY','REPAIR','INACTIVE')")
    op.create_index("ix_rooms_row_status", "rooms", ["row_id", "occupancy", "availability"])

def downgrade():
    op.drop_column("rooms", "version")
    op.drop_index("ix_rooms_row_status", table_name="rooms")
    op.drop_constraint("ck_rooms_availability", "rooms", type_="check")
    op.drop_constraint("ck_rooms_occupancy", "rooms", type_="check")
