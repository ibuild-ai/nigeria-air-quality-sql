-- Q5. At what time of day is the air worst in each city? (window functions pick the peak)
WITH by_hour AS (
    SELECT
        c.city,
        CAST(strftime('%H', r.reading_ts) AS INT) AS hour,
        AVG(r.pm25)                               AS pm25
    FROM readings r
    JOIN cities c USING (city_id)
    WHERE r.pm25 IS NOT NULL
    GROUP BY c.city, hour
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY city ORDER BY pm25 DESC) AS worst,
        ROW_NUMBER() OVER (PARTITION BY city ORDER BY pm25 ASC)  AS best,
        AVG(pm25)    OVER (PARTITION BY city)                    AS city_mean
    FROM by_hour
)
SELECT
    city,
    MAX(CASE WHEN worst = 1 THEN printf('%02d:00', hour) END)         AS worst_hour,
    ROUND(MAX(CASE WHEN worst = 1 THEN pm25 END), 1)                  AS worst_hour_pm25,
    MAX(CASE WHEN best = 1 THEN printf('%02d:00', hour) END)          AS cleanest_hour,
    ROUND(MAX(CASE WHEN best = 1 THEN pm25 END), 1)                   AS cleanest_hour_pm25,
    ROUND(MAX(CASE WHEN worst = 1 THEN pm25 END) / MAX(city_mean), 2) AS peak_vs_daily_mean
FROM ranked
GROUP BY city
ORDER BY peak_vs_daily_mean DESC;
