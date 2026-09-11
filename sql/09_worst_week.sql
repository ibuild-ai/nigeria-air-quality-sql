-- Q9. What was each city's worst 7-day stretch? (rolling window average)
WITH rolling AS (
    SELECT
        c.city,
        d.day,
        AVG(d.pm25) OVER w AS pm25_7d,
        COUNT(*)    OVER w AS days_in_window
    FROM daily d
    JOIN cities c USING (city_id)
    WINDOW w AS (PARTITION BY d.city_id ORDER BY julianday(d.day) RANGE BETWEEN 6 PRECEDING AND CURRENT ROW)
),
ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY city ORDER BY pm25_7d DESC) AS rn
    FROM rolling
    WHERE days_in_window >= 5
)
SELECT
    city,
    date(day, '-6 days')        AS week_start,
    day                         AS week_end,
    ROUND(pm25_7d, 1)           AS pm25_7day_avg,
    ROUND(pm25_7d / 15.0, 1)    AS x_who_daily_limit
FROM ranked
WHERE rn = 1
ORDER BY pm25_7d DESC;
