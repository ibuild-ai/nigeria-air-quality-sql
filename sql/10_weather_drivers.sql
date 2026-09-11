-- Q10. Do calm, dry days trap pollution? (bucketing with CASE, FILTER aggregates)
SELECT
    CASE
        WHEN wind_ms < 1 THEN '1 Calm (<1 m/s)'
        WHEN wind_ms < 2 THEN '2 Light (1-2 m/s)'
        WHEN wind_ms < 3 THEN '3 Moderate (2-3 m/s)'
        ELSE '4 Breezy (3+ m/s)'
    END                                             AS wind,
    COUNT(*)                                        AS days,
    ROUND(AVG(pm25) FILTER (WHERE humidity < 60), 1)  AS pm25_dry_days,
    ROUND(AVG(pm25) FILTER (WHERE humidity >= 60), 1) AS pm25_humid_days,
    ROUND(AVG(pm25), 1)                             AS pm25_all_days
FROM daily
WHERE wind_ms IS NOT NULL
GROUP BY 1
ORDER BY 1;
