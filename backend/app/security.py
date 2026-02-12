import hashlib
import os


def hash_password(password: str) -> str:
    if not password:
        raise ValueError("Password required")
    salt = os.urandom(16)
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 100_000)
    return f"pbkdf2_sha256$100000${salt.hex()}${dk.hex()}"


def verify_password(password: str, stored: str) -> bool:
    try:
        algo, iterations, salt_hex, hash_hex = stored.split("$")
        if algo != "pbkdf2_sha256":
            return False
        dk = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            bytes.fromhex(salt_hex),
            int(iterations),
        )
        return dk.hex() == hash_hex
    except Exception:
        return False


def mask_aadhaar(aadhaar: str) -> str:
    digits = "".join(ch for ch in aadhaar if ch.isdigit())
    if len(digits) != 12:
        raise ValueError("Aadhaar must have 12 digits")
    return f"XXXX-XXXX-{digits[-4:]}"


def hash_aadhaar(aadhaar: str) -> str:
    digits = "".join(ch for ch in aadhaar if ch.isdigit())
    if len(digits) != 12:
        raise ValueError("Aadhaar must have 12 digits")
    return hashlib.sha256(digits.encode("utf-8")).hexdigest()
