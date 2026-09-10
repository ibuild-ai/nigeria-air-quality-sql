-- Q6. On what share of days was the air unhealthy, by US EPA AQI band? (range join)
WITH banded AS (
    SELECT c.city, b.severity_rank
    FROM daily d
    JOIN cities c USING (city_id)
    JOIN aqi_breakpoints b
      ON ROUND(d.pm25, 1) BETWEEN b.pm25_low AND b.pm25_high
)
SELECT
    city,
    COUNT(*)                                             AS days,
    ROUND(100.0 * SUM(severity_rank = 1) / COUNT(*), 1)  AS pct_good,
    ROUND(100.0 * SUM(severity_rank = 2) / COUNT(*), 1)  AS pct_moderate,
    ROUND(100.0 * SUM(severity_rank = 3) / COUNT(*), 1)  AS pct_sensitive_groups,
    ROUND(100.0 * SUM(severity_rank >= 4) / COUNT(*), 1) AS pct_unhealthy_or_worse
FROM banded
GROUP BY city
ORDER BY pct_unhealthy_or_worse DESC;
