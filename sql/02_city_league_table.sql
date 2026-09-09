-- Q2. Which city has the dirtiest air, and how far above WHO guidelines is it?
WITH limits AS (
    SELECT
        MAX(CASE WHEN averaging = '24-hour' THEN limit_ugm3 END) AS daily_limit,
        MAX(CASE WHEN averaging = 'annual'  THEN limit_ugm3 END) AS annual_limit
    FROM who_guidelines
    WHERE pollutant = 'PM2.5'
)
SELECT
    RANK() OVER (ORDER BY AVG(d.pm25) DESC)                  AS rank,
    c.city,
    c.setting,
    ROUND(AVG(d.pm25), 1)                                    AS mean_pm25,
    ROUND(AVG(d.pm25) / l.annual_limit, 1)                   AS x_who_annual,
    ROUND(100.0 * SUM(d.pm25 > l.daily_limit) / COUNT(*), 1) AS pct_days_over_who,
    ROUND(MAX(d.pm25), 1)                                    AS worst_day_pm25
FROM daily d
JOIN cities c USING (city_id)
CROSS JOIN limits l
GROUP BY c.city_id
ORDER BY rank;
