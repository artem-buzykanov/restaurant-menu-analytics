-- категории: выручка, оценки, цены
WITH sales AS (
    SELECT dish_ref, SUM(qty) AS qty FROM orders GROUP BY dish_ref
),
rev AS (
    SELECT d.category,
           COUNT(*)                                  AS dishes_cnt,
           ROUND(AVG(d.price), 0)                    AS avg_price,
           COALESCE(SUM(s.qty), 0)                   AS portions,
           COALESCE(SUM(s.qty * d.price), 0)         AS revenue
    FROM dishes d
    LEFT JOIN sales s ON s.dish_ref = d.dish_code
    GROUP BY d.category
),
scores AS (
    SELECT d.category, COUNT(r.review_no) AS reviews_cnt, ROUND(AVG(r.score), 1) AS avg_score
    FROM dishes d
    JOIN reviews r ON r.dish_ref = d.dish_code
    GROUP BY d.category
)
SELECT rev.*, scores.reviews_cnt, scores.avg_score
FROM rev
LEFT JOIN scores USING (category)
ORDER BY revenue DESC;
