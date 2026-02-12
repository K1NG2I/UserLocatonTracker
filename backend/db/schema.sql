PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS rank (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  sort_order INTEGER NOT NULL UNIQUE,
  created_on TEXT NOT NULL DEFAULT (datetime('now')),
  created_by TEXT NOT NULL,
  updated_on TEXT NOT NULL DEFAULT (datetime('now')),
  updated_by TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS user (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  aadhaar_masked TEXT NOT NULL,
  aadhaar_hash TEXT NOT NULL UNIQUE,
  rank_id INTEGER NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_on TEXT NOT NULL DEFAULT (datetime('now')),
  created_by TEXT NOT NULL,
  updated_on TEXT NOT NULL DEFAULT (datetime('now')),
  updated_by TEXT NOT NULL,
  FOREIGN KEY (rank_id) REFERENCES rank(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS location (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  label TEXT,
  accuracy_meters REAL,
  captured_on TEXT NOT NULL DEFAULT (datetime('now')),
  created_on TEXT NOT NULL DEFAULT (datetime('now')),
  created_by TEXT NOT NULL,
  updated_on TEXT NOT NULL DEFAULT (datetime('now')),
  updated_by TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES user(id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS login_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  logged_in_at TEXT NOT NULL,
  logged_out_at TEXT,
  is_logged_in INTEGER NOT NULL,
  created_on TEXT NOT NULL DEFAULT (datetime('now')),
  created_by TEXT NOT NULL,
  updated_on TEXT NOT NULL DEFAULT (datetime('now')),
  updated_by TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES user(id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_location_user_id ON location(user_id);
CREATE INDEX IF NOT EXISTS idx_location_captured_on ON location(captured_on);
CREATE INDEX IF NOT EXISTS idx_login_log_user_id ON login_log(user_id);
CREATE INDEX IF NOT EXISTS idx_login_log_logged_in_at ON login_log(logged_in_at);

CREATE TRIGGER IF NOT EXISTS trg_rank_updated_on
AFTER UPDATE ON rank
FOR EACH ROW
BEGIN
  UPDATE rank SET updated_on = datetime('now') WHERE id = NEW.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_user_updated_on
AFTER UPDATE ON user
FOR EACH ROW
BEGIN
  UPDATE user SET updated_on = datetime('now') WHERE id = NEW.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_location_updated_on
AFTER UPDATE ON location
FOR EACH ROW
BEGIN
  UPDATE location SET updated_on = datetime('now') WHERE id = NEW.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_login_log_updated_on
AFTER UPDATE ON login_log
FOR EACH ROW
BEGIN
  UPDATE login_log SET updated_on = datetime('now') WHERE id = NEW.id;
END;
