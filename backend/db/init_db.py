import sqlite3
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "app.db"
SCHEMA_PATH = BASE_DIR / "schema.sql"

RANKS = [
    ("rank1", 1),
    ("rank2", 2),
    ("rank3", 3),
    ("rank4", 4),
    ("rank5", 5),
]


def init_db() -> None:
    if not SCHEMA_PATH.exists():
        raise FileNotFoundError(f"Missing schema: {SCHEMA_PATH}")

    conn = sqlite3.connect(DB_PATH)
    try:
        conn.execute("PRAGMA foreign_keys = ON;")
        conn.executescript(SCHEMA_PATH.read_text())

        # Seed ranks if empty
        existing = conn.execute("SELECT COUNT(*) FROM rank;").fetchone()[0]
        if existing == 0:
            conn.executemany(
                """
                INSERT INTO rank (name, sort_order, created_by, updated_by)
                VALUES (?, ?, 'system', 'system');
                """,
                RANKS,
            )
            conn.commit()
    finally:
        conn.close()


if __name__ == "__main__":
    init_db()
    print(f"Database initialized at {DB_PATH}")
