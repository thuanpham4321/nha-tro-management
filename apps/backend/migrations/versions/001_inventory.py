from alembic import op
import sqlalchemy as sa
revision = "001_inventory"
down_revision = None
branch_labels = None
depends_on = None

def upgrade():
    op.create_table("rows", sa.Column("id", sa.Integer, primary_key=True), sa.Column("code", sa.String(8), nullable=False, unique=True), sa.Column("name", sa.String(80), nullable=False))
    op.create_table("rooms", sa.Column("id", sa.Integer, primary_key=True), sa.Column("row_id", sa.Integer, sa.ForeignKey("rows.id"), nullable=False), sa.Column("code", sa.String(12), nullable=False, unique=True), sa.Column("occupancy", sa.String(20), nullable=False), sa.Column("availability", sa.String(20), nullable=False), sa.UniqueConstraint("row_id", "code"))

def downgrade():
    op.drop_table("rooms")
    op.drop_table("rows")
