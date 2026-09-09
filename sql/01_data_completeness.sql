-- Q1. How complete is each city's record, and can we trust the comparisons?
SELECT
    c.city,
    c.setting,
    COUNT(*)                                   AS hours_expected,
    COUNT(r.pm25)                              AS hours_with_pm25,
    ROUND(100.0 * COUNT(r.pm25) / COUNT(*), 1) AS pct_complete,
    (SELECT COUNT(*) FROM daily d WHERE d.city_id = c.city_id) AS valid_days
FROM readings r
JOIN cities c USING (city_id)
GROUP BY c.city_id
ORDER BY pct_complete DESC;
