-- Q8. Which months saw the sharpest jumps in pollution? (LAG for month-over-month change)
WITH monthly AS (
    SELECT c.city, strftime('%Y-%m', d.day) AS month, AVG(d.pm25) AS pm25
    FROM daily d
    JOIN cities c USING (city_id)
    GROUP BY c.city, month
    HAVING COUNT(*) >= 15            -- at least half a month of valid days
),
changes AS (
    SELECT
        *,
        LAG(pm25)  OVER (PARTITION BY city ORDER BY month) AS prev_pm25,
        LAG(month) OVER (PARTITION BY city ORDER BY month) AS prev_month
    FROM monthly
)
SELECT
    city,
    prev_month || ' -> ' || month             AS change,
    ROUND(prev_pm25, 1)                       AS from_pm25,
    ROUND(pm25, 1)                            AS to_pm25,
    ROUND(100.0 * (pm25 / prev_pm25 - 1), 0)  AS pct_change
FROM changes
WHERE prev_pm25 IS NOT NULL
  AND date(prev_month || '-01', '+1 month') = month || '-01'   -- consecutive months only
ORDER BY pct_change DESC
LIMIT 10;
