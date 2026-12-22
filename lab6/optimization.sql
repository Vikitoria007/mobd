-- 1. Добавление JSONB-столбца для хранения характеристик товаров
ALTER TABLE products ADD COLUMN IF NOT EXISTS attributes JSONB;

UPDATE products
SET attributes = '{"color": "black", "weight": 180, "warranty": 12}'::jsonb
WHERE category_id IN (SELECT id FROM categories WHERE name IN ('Смартфоны', 'Электроника', 'Ноутбуки'));

UPDATE products
SET attributes = '{"pages": 350, "cover": "hard", "language": "ru"}'::jsonb
WHERE category_id IN (SELECT id FROM categories WHERE name IN ('Книги', 'Учебники', 'Художественная литература'));

UPDATE products
SET attributes = '{"size": "M", "material": "cotton", "color": "white"}'::jsonb
WHERE category_id IN (SELECT id FROM categories WHERE name IN ('Мужская одежда', 'Женская одежда', 'Одежда'));

UPDATE products
SET attributes = '{"wireless": true, "battery": 24}'::jsonb
WHERE category_id IN (SELECT id FROM categories WHERE name = 'Наушники');

-- 2. Запросы к JSONB
-- Извлечение поля как JSON
SELECT id, title, attributes -> 'color' AS color_json
FROM products
WHERE attributes ? 'color'
LIMIT 10;

-- Извлечение поля как текст
SELECT id, title, attributes ->> 'color' AS color_text
FROM products
WHERE attributes ? 'color'
LIMIT 10;

-- Фильтрация по вхождению фрагмента (@>)
SELECT id, title, attributes
FROM products
WHERE attributes @> '{"color": "black"}'
LIMIT 10;

-- 3. Снятие плана выполнения до создания B-tree индексов
EXPLAIN ANALYZE
SELECT id, title, price
FROM products
WHERE category_id = 5 AND price < 3000;

-- 4. Создание B-tree индексов и повторный анализ плана выполнения
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_cat_price ON products(category_id, price);

EXPLAIN ANALYZE
SELECT id, title, price
FROM products
WHERE category_id = 5 AND price < 3000;

-- 5. Создание GIN-индекса по столбцу JSONB и проверка плана запроса
CREATE INDEX IF NOT EXISTS idx_products_attrs ON products USING GIN (attributes);

EXPLAIN ANALYZE
SELECT id, title
FROM products
WHERE attributes @> '{"color": "black"}';

-- 6. Демонстрация цены индексов: сравнение скорости вставки 10 000 строк
-- Вставка 10 000 строк в таблицу без индексов
DROP TABLE IF EXISTS products_no_idx;
CREATE TABLE products_no_idx AS SELECT * FROM products WHERE false;

INSERT INTO products_no_idx (seller_id, category_id, title, price)
SELECT 1, 1, 'Товар ' || g, 1000
FROM generate_series(1, 10000) AS g;

-- Вставка 10 000 строк в основную таблицу products с активными индексами
INSERT INTO products (seller_id, category_id, title, price)
SELECT 1, 1, 'Товар ' || g, 1000
FROM generate_series(1, 10000) AS g;
