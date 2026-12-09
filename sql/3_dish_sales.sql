-- продажи каждого блюда и статус спроса
SELECT d.name,
       d.category,
       COALESCE(SUM(o.qty), 0)           AS total_qty,
       COALESCE(SUM(o.qty * d.price), 0) AS revenue,
       CASE WHEN COALESCE(SUM(o.qty), 0) >= 3 THEN 'Хит'
            WHEN COALESCE(SUM(o.qty), 0) > 0  THEN 'Стабильно'
            ELSE 'Нет спроса'
       END                               AS status
FROM dishes d
LEFT JOIN orders o ON o.dish_ref = d.dish_code
GROUP BY d.name, d.category
ORDER BY total_qty DESC, d.name;
