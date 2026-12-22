-- 1. Рейтинг товаров по цене внутри категории: сравнение ROW_NUMBER, RANK и DENSE_RANK
SELECT
    c.name AS category,
    p.title,
    p.price,
    ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY p.price DESC) AS row_num,
    RANK() OVER (PARTITION BY c.id ORDER BY p.price DESC) AS rank_num,
    DENSE_RANK() OVER (PARTITION BY c.id ORDER BY p.price DESC) AS dense_rank_num
FROM products p
JOIN categories c ON c.id = p.category_id
ORDER BY c.name, p.price DESC
LIMIT 20;

-- 2. Топ-3 самых дорогих товара в каждой категории (с использованием CTE)
WITH ranked AS (
    SELECT
        c.name AS category,
        p.title,
        p.price,
        ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY p.price DESC) AS rn
    FROM products p
    JOIN categories c ON c.id = p.category_id
)
SELECT category, title, price
FROM ranked
WHERE rn <= 3
ORDER BY category, price DESC;

-- 3. Нарастающий итог выручки по дням
SELECT
    o.created_at::date AS day,
    SUM(oi.quantity * oi.unit_price) AS day_revenue,
    SUM(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY o.created_at::date) AS running_total
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.created_at::date
ORDER BY day;

-- 4. Доля выручки каждого продавца в общей выручке его категории
WITH seller_category AS (
    SELECT
        c.name AS category,
        s.store_name AS seller,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    JOIN categories c ON c.id = p.category_id
    JOIN sellers s ON s.id = p.seller_id
    GROUP BY c.name, s.store_name
)
SELECT
    category,
    seller,
    revenue,
    SUM(revenue) OVER (PARTITION BY category) AS category_total,
    ROUND(revenue * 100.0 / SUM(revenue) OVER (PARTITION BY category), 2) AS share_percent
FROM seller_category
ORDER BY category, revenue DESC;

-- 5. Сравнение выручки текущего дня с предыдущим и следующим (LAG и LEAD)
SELECT
    o.created_at::date AS day,
    SUM(oi.quantity * oi.unit_price) AS day_revenue,
    LAG(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY o.created_at::date) AS prev_day,
    LEAD(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY o.created_at::date) AS next_day,
    SUM(oi.quantity * oi.unit_price) - LAG(SUM(oi.quantity * oi.unit_price)) OVER (ORDER BY o.created_at::date) AS diff
FROM orders o
JOIN order_items oi ON oi.order_id = o.id
GROUP BY o.created_at::date
ORDER BY day;

-- 6. Сравнение оконной функции и альтернативного подхода без оконных функций
-- Способ 1: оконная функция AVG(...) OVER (PARTITION BY ...)
SELECT
    p.id,
    p.title,
    p.price,
    AVG(p.price) OVER (PARTITION BY p.category_id) AS avg_category_price
FROM products p
LIMIT 10;

-- Способ 2: коррелированный подзапрос (эквивалент группировки по category_id)
SELECT
    p.id,
    p.title,
    p.price,
    (SELECT AVG(price) FROM products WHERE category_id = p.category_id) AS avg_category_price
FROM products p
LIMIT 10;
