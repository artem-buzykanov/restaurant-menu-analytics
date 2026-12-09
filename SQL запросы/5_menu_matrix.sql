-- матрица продаж и оценок (точечная диаграмма)
WITH sales AS (
    SELECT dish_ref, SUM(qty) AS total_qty FROM orders GROUP BY dish_ref
),
ratings AS (
    SELECT dish_ref, ROUND(AVG(score), 1) AS avg_score FROM reviews GROUP BY dish_ref
),
dish_stats AS (
    SELECT d.name, d.category,
           COALESCE(s.total_qty, 0) AS total_qty,
           r.avg_score
    FROM dishes d
    LEFT JOIN sales s   ON s.dish_ref = d.dish_code
    LEFT JOIN ratings r ON r.dish_ref = d.dish_code
),
with_avg AS (
    SELECT *,
           AVG(total_qty) OVER () AS avg_qty,
           AVG(avg_score) OVER () AS avg_rating
    FROM dish_stats
)
SELECT name, category, total_qty, avg_score,
       CASE WHEN avg_score IS NULL                                THEN 'Нет оценок'
            WHEN total_qty >= avg_qty AND avg_score >= avg_rating THEN 'Звезда'
            WHEN total_qty >= avg_qty                             THEN 'Популярное, но слабое'
            WHEN avg_score >= avg_rating                          THEN 'Скрытый потенциал'
            ELSE 'Проблемное'
       END AS segment
FROM with_avg
ORDER BY segment, total_qty DESC;
