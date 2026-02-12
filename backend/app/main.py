from datetime import datetime
from typing import List

from fastapi import FastAPI, HTTPException

from app.db import get_connection
from app.schemas import (
    LoginLogCreate,
    LoginLogOut,
    LocationCreate,
    LocationOut,
    UserCreate,
    UserOut,
)
from app.security import hash_aadhaar, hash_password, mask_aadhaar

app = FastAPI(title="UserLocationTracker API", version="0.1.0")


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "time": datetime.utcnow().isoformat()}


@app.post("/users", response_model=UserOut)
def create_user(payload: UserCreate) -> UserOut:
    aadhaar_masked = mask_aadhaar(payload.aadhaar)
    aadhaar_hash = hash_aadhaar(payload.aadhaar)
    password_hash = hash_password(payload.password)

    with get_connection() as conn:
        # Ensure rank exists
        rank = conn.execute("SELECT id FROM rank WHERE id = ?;", (payload.rank_id,)).fetchone()
        if not rank:
            raise HTTPException(status_code=400, detail="Invalid rank_id")

        try:
            cur = conn.execute(
                """
                INSERT INTO user (
                    username, password_hash, aadhaar_masked, aadhaar_hash,
                    rank_id, is_active, created_by, updated_by
                ) VALUES (?, ?, ?, ?, ?, 1, ?, ?)
                """,
                (
                    payload.username,
                    password_hash,
                    aadhaar_masked,
                    aadhaar_hash,
                    payload.rank_id,
                    payload.created_by,
                    payload.created_by,
                ),
            )
            conn.commit()
        except Exception as exc:
            raise HTTPException(status_code=400, detail=str(exc)) from exc

        row = conn.execute("SELECT * FROM user WHERE id = ?;", (cur.lastrowid,)).fetchone()
        return UserOut(
            id=row["id"],
            username=row["username"],
            aadhaar_masked=row["aadhaar_masked"],
            rank_id=row["rank_id"],
            is_active=bool(row["is_active"]),
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )


@app.get("/users", response_model=List[UserOut])
def list_users() -> List[UserOut]:
    with get_connection() as conn:
        rows = conn.execute("SELECT * FROM user ORDER BY id;").fetchall()

    return [
        UserOut(
            id=row["id"],
            username=row["username"],
            aadhaar_masked=row["aadhaar_masked"],
            rank_id=row["rank_id"],
            is_active=bool(row["is_active"]),
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )
        for row in rows
    ]


@app.post("/locations", response_model=LocationOut)
def create_location(payload: LocationCreate) -> LocationOut:
    with get_connection() as conn:
        user = conn.execute("SELECT id FROM user WHERE id = ?;", (payload.user_id,)).fetchone()
        if not user:
            raise HTTPException(status_code=400, detail="Invalid user_id")

        cur = conn.execute(
            """
            INSERT INTO location (
                user_id, latitude, longitude, label, accuracy_meters,
                created_by, updated_by
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            (
                payload.user_id,
                payload.latitude,
                payload.longitude,
                payload.label,
                payload.accuracy_meters,
                payload.created_by,
                payload.created_by,
            ),
        )
        conn.commit()

        row = conn.execute("SELECT * FROM location WHERE id = ?;", (cur.lastrowid,)).fetchone()
        return LocationOut(
            id=row["id"],
            user_id=row["user_id"],
            latitude=row["latitude"],
            longitude=row["longitude"],
            label=row["label"],
            accuracy_meters=row["accuracy_meters"],
            captured_on=row["captured_on"],
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )


@app.get("/locations/{user_id}", response_model=List[LocationOut])
def list_locations(user_id: int) -> List[LocationOut]:
    with get_connection() as conn:
        rows = conn.execute(
            "SELECT * FROM location WHERE user_id = ? ORDER BY captured_on DESC;",
            (user_id,),
        ).fetchall()

    return [
        LocationOut(
            id=row["id"],
            user_id=row["user_id"],
            latitude=row["latitude"],
            longitude=row["longitude"],
            label=row["label"],
            accuracy_meters=row["accuracy_meters"],
            captured_on=row["captured_on"],
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )
        for row in rows
    ]


@app.post("/login-logs", response_model=LoginLogOut)
def create_login_log(payload: LoginLogCreate) -> LoginLogOut:
    with get_connection() as conn:
        user = conn.execute("SELECT id FROM user WHERE id = ?;", (payload.user_id,)).fetchone()
        if not user:
            raise HTTPException(status_code=400, detail="Invalid user_id")

        cur = conn.execute(
            """
            INSERT INTO login_log (
                user_id, logged_in_at, logged_out_at, is_logged_in,
                created_by, updated_by
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                payload.user_id,
                payload.logged_in_at,
                payload.logged_out_at,
                1 if payload.is_logged_in else 0,
                payload.created_by,
                payload.created_by,
            ),
        )
        conn.commit()

        row = conn.execute("SELECT * FROM login_log WHERE id = ?;", (cur.lastrowid,)).fetchone()
        return LoginLogOut(
            id=row["id"],
            user_id=row["user_id"],
            logged_in_at=row["logged_in_at"],
            logged_out_at=row["logged_out_at"],
            is_logged_in=bool(row["is_logged_in"]),
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )


@app.get("/login-logs/{user_id}", response_model=List[LoginLogOut])
def list_login_logs(user_id: int) -> List[LoginLogOut]:
    with get_connection() as conn:
        rows = conn.execute(
            "SELECT * FROM login_log WHERE user_id = ? ORDER BY logged_in_at DESC;",
            (user_id,),
        ).fetchall()

    return [
        LoginLogOut(
            id=row["id"],
            user_id=row["user_id"],
            logged_in_at=row["logged_in_at"],
            logged_out_at=row["logged_out_at"],
            is_logged_in=bool(row["is_logged_in"]),
            created_on=row["created_on"],
            created_by=row["created_by"],
            updated_on=row["updated_on"],
            updated_by=row["updated_by"],
        )
        for row in rows
    ]
