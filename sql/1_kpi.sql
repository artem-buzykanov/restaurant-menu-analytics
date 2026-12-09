-- ключевые показатели (карточки KPI)
SELECT
    (SELECT COUNT(*) FROM orders)                                   AS orders_cnt,     -- заказов
    (SELECT SUM(qty) FROM orders)                                   AS portions_sold,  -- порций
    (SELECT SUM(o.qty * d.price) FROM orders o
       JOIN dishes d ON d.dish_code = o.dish_ref)                   AS revenue,        -- выручка, руб.
    (SELECT ROUND(SUM(o.qty * d.price) * 1.0 / COUNT(*), 0) FROM orders o
       JOIN dishes d ON d.dish_code = o.dish_ref)                   AS avg_check,      -- средний чек
    (SELECT ROUND(AVG(score), 1) FROM reviews)                      AS avg_score,      -- средняя оценка
    (SELECT COUNT(*) FROM dishes)                                   AS dishes_cnt;     -- блюд в меню
