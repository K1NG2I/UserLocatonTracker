from datetime import datetime
from typing import Optional
from pydantic import BaseModel, Field


class UserCreate(BaseModel):
    username: str = Field(..., min_length=3)
    password: str = Field(..., min_length=6)
    aadhaar: str
    rank_id: int
    created_by: str


class UserOut(BaseModel):
    id: int
    username: str
    aadhaar_masked: str
    rank_id: int
    is_active: bool
    created_on: datetime
    created_by: str
    updated_on: datetime
    updated_by: str


class LocationCreate(BaseModel):
    user_id: int
    latitude: float
    longitude: float
    label: Optional[str] = None
    accuracy_meters: Optional[float] = None
    created_by: str


class LocationOut(BaseModel):
    id: int
    user_id: int
    latitude: float
    longitude: float
    label: Optional[str] = None
    accuracy_meters: Optional[float] = None
    captured_on: datetime
    created_on: datetime
    created_by: str
    updated_on: datetime
    updated_by: str


class LoginLogCreate(BaseModel):
    user_id: int
    logged_in_at: datetime
    logged_out_at: Optional[datetime] = None
    is_logged_in: bool
    created_by: str


class LoginLogOut(BaseModel):
    id: int
    user_id: int
    logged_in_at: datetime
    logged_out_at: Optional[datetime] = None
    is_logged_in: bool
    created_on: datetime
    created_by: str
    updated_on: datetime
    updated_by: str
