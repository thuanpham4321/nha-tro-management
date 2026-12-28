from alembic import op
import sqlalchemy as sa

revision = "002_image_records"
down_revision = "001_inventory"
branch_labels = None
depends_on = None

def upgrade():
    op.create_table("image_records",
        sa.Column("id", sa.Integer, primary_key=True),
        sa.Column("object_key", sa.String(100), nullable=False, unique=True),
        sa.Column("content_type", sa.String(100), nullable=False),
        sa.Column("size_bytes", sa.Integer, nullable=False),
        sa.Column("checksum", sa.String(64), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False))

def downgrade():
    op.drop_table("image_records")
