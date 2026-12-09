-- топ ингредиентов (связь многие-ко-многим)
SELECT i.ingr_name,
       COUNT(di.dish_ref)  AS dishes_cnt,      -- в скольких блюдах
       SUM(di.amount)      AS total_grams      -- суммарно грамм на одну порцию каждого блюда
FROM ingredients i
JOIN dish_ingredients di ON di.ingr_ref = i.ingr_code
GROUP BY i.ingr_name
ORDER BY dishes_cnt DESC, total_grams DESC
LIMIT 10;
