-- Q7. What was the longest unbroken run of days above the WHO daily limit in each city? (gaps and islands)
WITH over_limit AS (
    SELECT d.city_id, d.day, d.pm25
    FROM daily d
    WHERE d.pm25 > (SELECT limit_ugm3 FROM who_guidelines WHERE pollutant = 'PM2.5' AND averaging = '24-hour')
),
islands AS (
    -- consecutive days share the same (date - row number) value
    SELECT
        *,
        julianday(day) - ROW_NUMBER() OVER (PARTITION BY city_id ORDER BY day) AS grp
    FROM over_limit
),
episodes AS (
    SELECT
        city_id,
        MIN(day)              AS start_day,
        MAX(day)              AS end_day,
        COUNT(*)              AS days,
        ROUND(AVG(pm25), 1)   AS mean_pm25,
        ROUND(MAX(pm25), 1)   AS peak_pm25
    FROM islands
    GROUP BY city_id, grp
)
SELECT c.city, e.start_day, e.end_day, e.days, e.mean_pm25, e.peak_pm25
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY city_id ORDER BY days DESC, mean_pm25 DESC) AS rn
    FROM episodes
) e
JOIN cities c USING (city_id)
WHERE e.rn = 1
ORDER BY e.days DESC;
