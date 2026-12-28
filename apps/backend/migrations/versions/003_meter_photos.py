from alembic import op
import sqlalchemy as sa

revision = "003_meter_photos"
down_revision = "002_image_records"
branch_labels = None
depends_on = None

def upgrade():
    op.create_table("meter_photos",
        sa.Column("id", sa.Integer, primary_key=True),
        sa.Column("room_id", sa.Integer, sa.ForeignKey("rooms.id"), nullable=False),
        sa.Column("image_id", sa.Integer, sa.ForeignKey("image_records.id"), nullable=False),
        sa.Column("period", sa.String(7), nullable=False),
        sa.Column("kind", sa.String(10), nullable=False),
        sa.Column("reading", sa.Numeric(14, 3), nullable=False),
        sa.Column("captured_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("room_id", "period", "kind"))

def downgrade():
    op.drop_table("meter_photos")
