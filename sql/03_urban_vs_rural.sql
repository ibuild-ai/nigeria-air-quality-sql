-- Q3. Is urban air really worse than rural air, and in which season is the gap widest?
WITH seasonal AS (
    SELECT
        c.setting,
        CASE
            WHEN CAST(strftime('%m', d.day) AS INT) IN (12, 1, 2)     THEN '1 Harmattan (Dec-Feb)'
            WHEN CAST(strftime('%m', d.day) AS INT) IN (3, 4, 10, 11) THEN '2 Transition (Mar-Apr, Oct-Nov)'
            ELSE '3 Rainy (May-Sep)'
        END AS season,
        d.pm25
    FROM daily d
    JOIN cities c USING (city_id)
)
SELECT
    SUBSTR(season, 3)                                    AS season,
    ROUND(AVG(pm25) FILTER (WHERE setting = 'Urban'), 1) AS urban_pm25,
    ROUND(AVG(pm25) FILTER (WHERE setting = 'Rural'), 1) AS rural_pm25,
    ROUND(AVG(pm25) FILTER (WHERE setting = 'Urban')
        / AVG(pm25) FILTER (WHERE setting = 'Rural'), 2) AS urban_to_rural_ratio
FROM seasonal
GROUP BY season
ORDER BY season;
