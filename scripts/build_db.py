"""Load the cleaned hourly air-quality record into a small relational SQLite database.

Tables
  cities          one row per monitoring city (dimension)
  readings        one row per city per hour (fact, 87,600 rows)
  who_guidelines  WHO 2021 air-quality guideline values (reference)
  aqi_breakpoints US EPA PM2.5 AQI bands (reference, 2024 revision)

Usage: python scripts/build_db.py <path-to-hourly.parquet>
"""

from __future__ import annotations

import sqlite3
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "air_quality.db"

CITIES = [
    # city, state, setting, latitude, longitude
    ("Abuja", "FCT", "Urban", 9.06, 7.49),
    ("Lagos", "Lagos", "Urban", 6.52, 3.38),
    ("Benin City", "Edo", "Urban", 6.34, 5.63),
    ("Osogbo", "Osun", "Urban", 7.77, 4.56),
    ("Anyigba", "Kogi", "Rural", 7.49, 7.17),
]

SCHEMA = """
DROP TABLE IF EXISTS readings;
DROP TABLE IF EXISTS cities;
DROP TABLE IF EXISTS who_guidelines;
DROP TABLE IF EXISTS aqi_breakpoints;

CREATE TABLE cities (
    city_id    INTEGER PRIMARY KEY,
    city       TEXT NOT NULL UNIQUE,
    state      TEXT NOT NULL,
    setting    TEXT NOT NULL CHECK (setting IN ('Urban', 'Rural')),
    latitude   REAL,
    longitude  REAL
);

CREATE TABLE readings (
    city_id        INTEGER NOT NULL REFERENCES cities(city_id),
    reading_ts     TEXT    NOT NULL,          -- local time, 'YYYY-MM-DD HH:MM:SS'
    pm1            REAL,
    pm25           REAL,                      -- µg/m³, sensor outliers removed (NULL if missing)
    pm10           REAL,
    temp_c         REAL,
    humidity_pct   REAL,
    pressure_hpa   REAL,
    wind_speed_ms  REAL,
    PRIMARY KEY (city_id, reading_ts)
);
CREATE INDEX idx_readings_ts ON readings(reading_ts);

CREATE TABLE who_guidelines (
    pollutant      TEXT NOT NULL,
    averaging      TEXT NOT NULL,
    limit_ugm3     REAL NOT NULL,
    PRIMARY KEY (pollutant, averaging)
);

CREATE TABLE aqi_breakpoints (
    category       TEXT PRIMARY KEY,
    pm25_low       REAL NOT NULL,
    pm25_high      REAL NOT NULL,
    aqi_low        INTEGER NOT NULL,
    aqi_high       INTEGER NOT NULL,
    severity_rank  INTEGER NOT NULL
);
"""


def main() -> None:
    hourly = pd.read_parquet(sys.argv[1])
    DB.unlink(missing_ok=True)
    con = sqlite3.connect(DB)
    con.executescript(SCHEMA)

    con.executemany(
        "INSERT INTO cities (city_id, city, state, setting, latitude, longitude) VALUES (?,?,?,?,?,?)",
        [(i, *row) for i, row in enumerate(CITIES, 1)],
    )
    ids = {c[0]: i for i, c in enumerate(CITIES, 1)}

    r = pd.DataFrame({
        "city_id": hourly["city"].map(ids),
        "reading_ts": hourly["timestamp"].dt.strftime("%Y-%m-%d %H:%M:%S"),
        "pm1": hourly["pm1_clean"],
        "pm25": hourly["pm25_clean"],
        "pm10": hourly["pm10_clean"],
        "temp_c": hourly["temp_c"],
        "humidity_pct": hourly["humidity_pct"],
        "pressure_hpa": hourly["pressure_hpa"],
        "wind_speed_ms": hourly["wind_speed_ms"],
    }).round(2)
    r.to_sql("readings", con, if_exists="append", index=False)

    con.executemany(
        "INSERT INTO who_guidelines VALUES (?,?,?)",
        [("PM2.5", "24-hour", 15), ("PM2.5", "annual", 5), ("PM10", "24-hour", 45), ("PM10", "annual", 15)],
    )
    con.executemany(
        "INSERT INTO aqi_breakpoints VALUES (?,?,?,?,?,?)",
        [
            ("Good", 0.0, 9.0, 0, 50, 1),
            ("Moderate", 9.1, 35.4, 51, 100, 2),
            ("Unhealthy for sensitive groups", 35.5, 55.4, 101, 150, 3),
            ("Unhealthy", 55.5, 125.4, 151, 200, 4),
            ("Very unhealthy", 125.5, 225.4, 201, 300, 5),
            ("Hazardous", 225.5, 100000, 301, 500, 6),
        ],
    )
    con.commit()
    con.execute("VACUUM")
    n = con.execute("SELECT COUNT(*) FROM readings").fetchone()[0]
    con.close()
    print(f"readings={n} -> {DB} ({DB.stat().st_size / 1e6:.1f} MB)")


if __name__ == "__main__":
    main()
