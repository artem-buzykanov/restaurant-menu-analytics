-- ABC-анализ по выручке (диаграмма Парето)
WITH revenue_by_dish AS (
    SELECT d.name,
           COALESCE(SUM(o.qty * d.price), 0) AS revenue
    FROM dishes d
    LEFT JOIN orders o ON o.dish_ref = d.dish_code
    GROUP BY d.name
),
cumulative AS (
    SELECT name, revenue,
           ROUND(SUM(revenue) OVER (ORDER BY revenue DESC, name) * 100.0
                 / SUM(revenue) OVER (), 1) AS cum_pct
    FROM revenue_by_dish
)
SELECT ROW_NUMBER() OVER (ORDER BY revenue DESC, name) AS rank_no,
       name, revenue, cum_pct,
       CASE WHEN cum_pct <= 80 THEN 'A'
            WHEN cum_pct <= 95 THEN 'B'
            ELSE 'C'
       END AS abc
FROM cumulative
ORDER BY rank_no;
