-- Q4. How much worse does each city get in the Harmattan? (conditional aggregation pivot)
WITH tagged AS (
    SELECT
        c.city,
        d.pm25,
        CASE
            WHEN strftime('%m', d.day) IN ('12', '01', '02')             THEN 'harmattan'
            WHEN strftime('%m', d.day) IN ('05', '06', '07', '08', '09') THEN 'rainy'
        END AS season
    FROM daily d
    JOIN cities c USING (city_id)
)
SELECT
    city,
    ROUND(AVG(CASE WHEN season = 'harmattan' THEN pm25 END), 1)               AS harmattan_pm25,
    ROUND(AVG(CASE WHEN season = 'rainy' THEN pm25 END), 1)                   AS rainy_pm25,
    ROUND(AVG(CASE WHEN season = 'harmattan' THEN pm25 END)
        / AVG(CASE WHEN season = 'rainy' THEN pm25 END), 1)                   AS harmattan_multiple,
    ROUND(100.0 * AVG(CASE WHEN season = 'harmattan' THEN (pm25 > 15) END), 0) AS harmattan_pct_days_over_who
FROM tagged
GROUP BY city
ORDER BY harmattan_multiple DESC;
