-- #####################################################
-- ЧАСТЬ 2. ЗАПРОСЫ К БАЗЕ
-- #####################################################

-- =====================================================
-- Уровень 1. Базовый: JOIN + GROUP BY + агрегаты
-- Средняя оценка и число отзывов по категориям блюд
-- =====================================================
SELECT d.category,
       COUNT(r.review_no)     AS reviews_cnt,   -- число отзывов
       ROUND(AVG(r.score), 1) AS avg_score      -- средняя оценка
FROM dishes d
JOIN reviews r ON r.dish_ref = d.dish_code
GROUP BY d.category
ORDER BY avg_score DESC;


-- =====================================================
-- Уровень 2. Средний: LEFT JOIN + COALESCE + CASE
-- Продажи всех блюд (включая незаказанные) и статус спроса
-- =====================================================
SELECT d.name,
       COALESCE(SUM(o.qty), 0) AS total_qty,               -- 0 вместо NULL
       CASE WHEN COALESCE(SUM(o.qty), 0) >= 3 THEN 'Хит'
            WHEN COALESCE(SUM(o.qty), 0) > 0  THEN 'Стабильно'
            ELSE 'Нет спроса'
       END AS status                                       -- статус спроса
FROM dishes d
LEFT JOIN orders o ON o.dish_ref = d.dish_code
GROUP BY d.name
ORDER BY total_qty DESC, d.name;


-- =====================================================
-- Уровень 3. Продвинутый: CTE + оконные функции
-- Доля блюда в общих продажах и место внутри категории
-- =====================================================
WITH sales AS (                                            -- продажи по блюдам
    SELECT dish_ref, SUM(qty) AS total_qty
    FROM orders
    GROUP BY dish_ref
)
SELECT d.category,
       d.name,
       COALESCE(s.total_qty, 0) AS total_qty,
       ROUND(COALESCE(s.total_qty, 0) * 100.0
             / SUM(COALESCE(s.total_qty, 0)) OVER (), 1) AS share_pct,      -- доля, %
       DENSE_RANK() OVER (PARTITION BY d.category
                          ORDER BY COALESCE(s.total_qty, 0) DESC) AS place_in_cat  -- место
FROM dishes d
LEFT JOIN sales s ON s.dish_ref = d.dish_code
ORDER BY d.category, place_in_cat;


-- =====================================================
-- Уровень 4. ABC-анализ блюд по выручке
-- A — блюда, дающие первые 80% выручки,
-- B — следующие 15% (до 95%), C — оставшиеся 5%
-- =====================================================
WITH revenue_by_dish AS (                                  -- шаг 1: выручка каждого блюда
    SELECT d.name,
           COALESCE(SUM(o.qty * d.price), 0) AS revenue    -- 0 для блюд без заказов
    FROM dishes d
    LEFT JOIN orders o ON o.dish_ref = d.dish_code
    GROUP BY d.name
),
cumulative AS (                                            -- шаг 2: накопительная доля
    SELECT name,
           revenue,
           ROUND(SUM(revenue) OVER (ORDER BY revenue DESC, name) * 100.0   -- нарастающий итог
                 / SUM(revenue) OVER (), 1) AS cum_pct                     -- / вся выручка
    FROM revenue_by_dish
)
SELECT name,                                               -- шаг 3: группа A / B / C
       revenue,
       cum_pct,
       CASE WHEN cum_pct <= 80 THEN 'A'
            WHEN cum_pct <= 95 THEN 'B'
            ELSE 'C'
       END AS abc
FROM cumulative
ORDER BY revenue DESC, name;

-- Итог: A — 10 блюд (79,7% выручки), B — 4 блюда (14,2%), C — 6 блюд (6,1%);
-- три блюда группы C (винегрет, овощное рагу, чизкейк) не заказывались ни разу.


-- =====================================================
-- Уровень 5. Матрица продаж и оценок (menu engineering)
-- Каждое блюдо попадает в квадрант по двум осям:
-- продажи выше/ниже средних × оценка выше/ниже средней
-- =====================================================
WITH sales AS (                                            -- шаг 1: продано порций
    SELECT dish_ref, SUM(qty) AS total_qty
    FROM orders
    GROUP BY dish_ref
),
ratings AS (                                               -- шаг 2: средняя оценка
    SELECT dish_ref, ROUND(AVG(score), 1) AS avg_score
    FROM reviews
    GROUP BY dish_ref
),
dish_stats AS (                                            -- шаг 3: все 20 блюд с показателями
    SELECT d.name,
           COALESCE(s.total_qty, 0) AS total_qty,          -- нет заказов → 0 порций
           r.avg_score                                     -- нет отзывов → NULL
    FROM dishes d
    LEFT JOIN sales s   ON s.dish_ref = d.dish_code
    LEFT JOIN ratings r ON r.dish_ref = d.dish_code
),
with_avg AS (                                              -- шаг 4: средние по всем блюдам
    SELECT name, total_qty, avg_score,
           AVG(total_qty) OVER () AS avg_qty,
           AVG(avg_score) OVER () AS avg_rating
    FROM dish_stats
)
SELECT name, total_qty, avg_score,                         -- шаг 5: квадрант
       CASE WHEN avg_score IS NULL                                THEN 'Нет оценок'
            WHEN total_qty >= avg_qty AND avg_score >= avg_rating THEN 'Звезда'
            WHEN total_qty >= avg_qty                             THEN 'Популярное, но слабое'
            WHEN avg_score >= avg_rating                          THEN 'Скрытый потенциал'
            ELSE 'Проблемное'
       END AS segment
FROM with_avg
ORDER BY segment, total_qty DESC;

-- Итог: 9 «звёзд» (почти все из группы A по ABC), 2 популярных, но слабо оценённых
-- (греческий салат, брускетта), 7 проблемных, 2 без отзывов; скрытого потенциала нет.
