-- 1. Запрос с DISTINCT: вывод уникальных названий товаров с ценами
SELECT DISTINCT title, price
FROM products
ORDER BY price DESC
LIMIT 10;

-- 2. Запрос с фильтрацией (AND, OR, скобки): активные товары с ценой 3000–7000
-- и названием, начинающимся на «Товар №1» или «Товар №2»
SELECT id, title, price, is_active
FROM products
WHERE (price BETWEEN 3000 AND 7000)
  AND (is_active = TRUE)
  AND (title LIKE 'Товар №1%' OR title LIKE 'Товар №2%');

-- 3. Запрос с предикатами BETWEEN, IN, ILIKE, IS NOT NULL
SELECT id, title, price, description
FROM products
WHERE price BETWEEN 5000 AND 8000
  AND id IN (SELECT product_id FROM stock WHERE quantity > 50)
  AND title ILIKE '%товар%'
  AND description IS NOT NULL
LIMIT 10;

-- 4. Запрос с сортировкой по двум столбцам (цена по убыванию, название по возрастанию)
SELECT id, title, price, created_at
FROM products
ORDER BY price DESC, title ASC
LIMIT 10;

-- 5. Постраничный вывод (LIMIT + OFFSET)
-- Страница 1:
SELECT id, title, price
FROM products
ORDER BY id
LIMIT 10 OFFSET 0;

-- Страница 2:
SELECT id, title, price
FROM products
ORDER BY id
LIMIT 10 OFFSET 10;

-- 6. Комбинированный запрос: соединение товаров с категориями, фильтрация и сортировка
SELECT DISTINCT c.name AS category, p.title, p.price
FROM products p
JOIN categories c ON c.id = p.category_id
WHERE p.price > 5000
  AND p.is_active = TRUE
ORDER BY p.price DESC, p.title ASC
LIMIT 5 OFFSET 0;
