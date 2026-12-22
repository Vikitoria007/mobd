-- 1. INNER JOIN трёх таблиц: соединить товары, категории и продавцов
SELECT p.title AS product, c.name AS category, s.store_name AS seller, p.price
FROM products p
JOIN categories c ON c.id = p.category_id
JOIN sellers s ON s.id = p.seller_id
WHERE p.is_active = TRUE
ORDER BY p.price DESC
LIMIT 10;

-- 2. LEFT JOIN: товары, на которые нет отзывов
SELECT p.id, p.title
FROM products p
LEFT JOIN reviews r ON r.product_id = p.id
WHERE r.id IS NULL
LIMIT 10;

-- 3. GROUP BY + агрегация: количество товаров и средняя цена по каждой категории
SELECT c.name AS category, COUNT(p.id) AS products_count, AVG(p.price) AS avg_price
FROM categories c
JOIN products p ON p.category_id = c.id
GROUP BY c.name
ORDER BY products_count DESC;

-- 4. HAVING — фильтрация групп: продавцы с выручкой выше заданной (> 100 000)
SELECT s.store_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM sellers s
JOIN products p ON p.seller_id = s.id
JOIN order_items oi ON oi.product_id = p.id
GROUP BY s.store_name
HAVING SUM(oi.quantity * oi.unit_price) > 100000
ORDER BY revenue DESC;

-- 5.1. Скалярный подзапрос: товары дороже средней цены по базе
SELECT title, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
LIMIT 10;

-- 5.2. Подзапрос с IN: товары, которые есть на складе (quantity > 50)
SELECT id, title
FROM products
WHERE id IN (SELECT product_id FROM stock WHERE quantity > 50)
LIMIT 10;

-- 5.3. Подзапрос с EXISTS: продавцы, у которых есть хотя бы один товар
SELECT s.store_name
FROM sellers s
WHERE EXISTS (SELECT 1 FROM products p WHERE p.seller_id = s.id)
LIMIT 10;

-- 6. CTE (общее табличное выражение): выручка по продавцам
WITH seller_revenue AS (
    SELECT p.seller_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.id
    GROUP BY p.seller_id
)
SELECT s.store_name, r.revenue
FROM seller_revenue r
JOIN sellers s ON s.id = r.seller_id
ORDER BY r.revenue DESC
LIMIT 10;

-- 7. Рекурсивный CTE (WITH RECURSIVE): обход дерева категорий
WITH RECURSIVE category_tree AS (
    SELECT id, name, parent_id, 1 AS level
    FROM categories
    WHERE parent_id IS NULL
    UNION ALL
    SELECT c.id, c.name, c.parent_id, ct.level + 1
    FROM categories c
    JOIN category_tree ct ON ct.id = c.parent_id
)
SELECT level, name, parent_id
FROM category_tree
ORDER BY level, name;

-- 8.1. Представление выручки по продавцам
CREATE OR REPLACE VIEW seller_revenue_view AS
SELECT s.id, s.store_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM sellers s
JOIN products p ON p.seller_id = s.id
JOIN order_items oi ON oi.product_id = p.id
GROUP BY s.id, s.store_name;

SELECT * FROM seller_revenue_view ORDER BY revenue DESC LIMIT 10;

-- 8.2. Представление активных товаров с категориями и продавцами
CREATE OR REPLACE VIEW product_categories_view AS
SELECT p.id, p.title, p.price, c.name AS category, s.store_name AS seller
FROM products p
JOIN categories c ON c.id = p.category_id
JOIN sellers s ON s.id = p.seller_id
WHERE p.is_active = TRUE;

SELECT * FROM product_categories_view LIMIT 10;
