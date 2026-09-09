-- Shared building block: a daily view with a completeness rule.
-- A day counts only if at least 18 of its 24 hourly PM2.5 readings are valid (75%),
-- the usual rule for 24-hour air-quality averages.
DROP VIEW IF EXISTS daily;
CREATE VIEW daily AS
SELECT
    r.city_id,
    DATE(r.reading_ts)  AS day,
    COUNT(r.pm25)       AS valid_hours,
    AVG(r.pm25)         AS pm25,
    AVG(r.pm10)         AS pm10,
    AVG(r.wind_speed_ms) AS wind_ms,
    AVG(r.humidity_pct) AS humidity
FROM readings r
GROUP BY r.city_id, DATE(r.reading_ts)
HAVING COUNT(r.pm25) >= 18;
