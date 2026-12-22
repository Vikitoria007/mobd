-- ============================================================================
-- 1. ПРОЕКТИРОВАНИЕ И СОЗДАНИЕ СТРУКТУРЫ БАЗЫ ДАННЫХ (13 ТАБЛИЦ, 3НФ)
-- ============================================================================

DROP TABLE IF EXISTS price_audit CASCADE;
DROP TABLE IF EXISTS deliveries CASCADE;
DROP TABLE IF EXISTS addresses CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS cart_items CASCADE;
DROP TABLE IF EXISTS carts CASCADE;
DROP TABLE IF EXISTS stock CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS sellers CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    role VARCHAR(20) NOT NULL DEFAULT 'customer'
        CHECK (role IN ('customer', 'seller', 'admin')),
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE sellers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    store_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parent_id BIGINT REFERENCES categories(id) ON DELETE RESTRICT,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    seller_id BIGINT NOT NULL REFERENCES sellers(id) ON DELETE RESTRICT,
    category_id BIGINT NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    price NUMERIC(12, 2) NOT NULL CHECK (price > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    rating NUMERIC(3, 2) DEFAULT 0,
    attributes JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE stock (
    product_id BIGINT PRIMARY KEY REFERENCES products(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    updated_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE carts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE cart_items (
    cart_id BIGINT NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (cart_id, product_id)
);

CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    status VARCHAR(20) NOT NULL DEFAULT 'new'
        CHECK (status IN ('new', 'paid', 'shipped', 'delivered', 'cancelled')),
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price > 0),
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE payments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE RESTRICT,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    paid_at TIMESTAMP
);

CREATE TABLE reviews (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    score INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (user_id, product_id)
);

CREATE TABLE addresses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    city VARCHAR(100) NOT NULL,
    street VARCHAR(200) NOT NULL,
    house VARCHAR(20) NOT NULL,
    apartment VARCHAR(20)
);

CREATE TABLE deliveries (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
    address_id BIGINT NOT NULL REFERENCES addresses(id) ON DELETE RESTRICT,
    delivery_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (delivery_status IN ('pending', 'in_transit', 'delivered', 'returned')),
    delivery_date TIMESTAMP
);

-- ============================================================================
-- 2. НАПОЛНЕНИЕ БАЗЫ СОГЛАСОВАННЫМИ ДАННЫМИ (включая JSONB-атрибуты)
-- ============================================================================

INSERT INTO users (full_name, email, phone, role)
SELECT
    'Пользователь №' || g,
    'user' || g || '@example.com',
    '+7900' || lpad(g::text, 7, '0'),
    CASE WHEN g = 1 THEN 'admin' WHEN g <= 21 THEN 'seller' ELSE 'customer' END
FROM generate_series(1, 200) AS g;

INSERT INTO sellers (user_id, store_name, description)
SELECT g + 1, 'Store ' || (g * 10), 'Магазин продавца №' || g
FROM generate_series(1, 20) AS g;

INSERT INTO categories (parent_id, name) VALUES
    (NULL, 'Электроника'),
    (NULL, 'Одежда'),
    (NULL, 'Книги'),
    (1, 'Смартфоны'),
    (1, 'Ноутбуки'),
    (1, 'Наушники'),
    (2, 'Мужская одежда'),
    (2, 'Женская одежда'),
    (3, 'Учебники'),
    (3, 'Художественная литература');

INSERT INTO products (seller_id, category_id, title, description, price, is_active, attributes)
SELECT
    (floor(random() * 20) + 1)::bigint,
    ((g - 1) % 10 + 1)::bigint,
    'Товар №' || g,
    CASE WHEN g % 10 = 0 THEN NULL ELSE 'Описание товара №' || g END,
    round((random() * 9500 + 500)::numeric, 2),
    (g % 15 <> 0),
    CASE
        WHEN ((g - 1) % 10 + 1) IN (1, 4, 5) THEN '{"color": "black", "weight": 180, "warranty": 12}'::jsonb
        WHEN ((g - 1) % 10 + 1) = 6 THEN '{"wireless": true, "battery": 24}'::jsonb
        WHEN ((g - 1) % 10 + 1) IN (2, 7, 8) THEN '{"size": "M", "material": "cotton", "color": "white"}'::jsonb
        ELSE '{"pages": 350, "cover": "hard", "language": "ru"}'::jsonb
    END
FROM generate_series(1, 1000) AS g;

INSERT INTO stock (product_id, quantity)
SELECT id, (floor(random() * 150))::int FROM products;

INSERT INTO carts (user_id)
SELECT (floor(random() * 179) + 22)::bigint FROM generate_series(1, 100);

INSERT INTO cart_items (cart_id, product_id, quantity)
SELECT DISTINCT (floor(random() * 100) + 1)::bigint, (floor(random() * 1000) + 1)::bigint, (floor(random() * 5) + 1)::int
FROM generate_series(1, 300)
ON CONFLICT (cart_id, product_id) DO NOTHING;

INSERT INTO orders (user_id, status, total_amount, created_at)
SELECT
    (floor(random() * 179) + 22)::bigint,
    (ARRAY['new', 'paid', 'shipped', 'delivered', 'cancelled'])[floor(random() * 5) + 1],
    round((random() * 20000 + 1000)::numeric, 2),
    now() - (random() * interval '30 days')
FROM generate_series(1, 1000);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT
    ((g - 1) % 1000) + 1,
    ((g * 7) % 1000) + 1,
    (floor(random() * 4) + 1)::int,
    round((random() * 9000 + 500)::numeric, 2)
FROM generate_series(1, 2000) AS g
ON CONFLICT (order_id, product_id) DO NOTHING;

INSERT INTO payments (order_id, amount, status, paid_at)
SELECT
    id, total_amount,
    CASE WHEN status IN ('paid', 'shipped', 'delivered') THEN 'completed' WHEN status = 'cancelled' THEN 'refunded' ELSE 'pending' END,
    CASE WHEN status IN ('paid', 'shipped', 'delivered') THEN created_at + interval '10 minutes' ELSE NULL END
FROM orders;

INSERT INTO reviews (user_id, product_id, score, comment)
SELECT DISTINCT (floor(random() * 179) + 22)::bigint, (floor(random() * 1000) + 1)::bigint, (floor(random() * 5) + 1)::int, 'Отзыв о товаре'
FROM generate_series(1, 500)
ON CONFLICT (user_id, product_id) DO NOTHING;

INSERT INTO addresses (user_id, city, street, house, apartment)
SELECT g, (ARRAY['Москва', 'Санкт-Петербург', 'Казань', 'Екатеринбург'])[floor(random() * 4) + 1], 'ул. Центральная', ((g % 100) + 1)::text, ((g % 250) + 1)::text
FROM generate_series(22, 200) AS g;

INSERT INTO deliveries (order_id, address_id, delivery_status, delivery_date)
SELECT o.id, (SELECT id FROM addresses ORDER BY random() LIMIT 1),
    CASE WHEN o.status = 'delivered' THEN 'delivered' WHEN o.status = 'shipped' THEN 'in_transit' WHEN o.status = 'cancelled' THEN 'returned' ELSE 'pending' END,
    CASE WHEN o.status = 'delivered' THEN o.created_at + interval '3 days' ELSE NULL END
FROM orders o;

-- ============================================================================
-- 3. АНАЛИТИЧЕСКИЕ ПРЕДСТАВЛЕНИЯ (VIEW)
-- ============================================================================

CREATE OR REPLACE VIEW seller_revenue_view AS
SELECT s.id, s.store_name, SUM(oi.quantity * oi.unit_price) AS revenue
FROM sellers s
JOIN products p ON p.seller_id = s.id
JOIN order_items oi ON oi.product_id = p.id
GROUP BY s.id, s.store_name;

CREATE OR REPLACE VIEW product_categories_view AS
SELECT p.id, p.title, p.price, c.name AS category, s.store_name AS seller
FROM products p
JOIN categories c ON c.id = p.category_id
JOIN sellers s ON s.id = p.seller_id
WHERE p.is_active = TRUE;

-- ============================================================================
-- 4. СЕРВЕРНАЯ ЛОГИКА: ФУНКЦИИ PL/pgSQL И ТРИГГЕРЫ
-- ============================================================================
-- Функция атомарного оформления заказа с проверкой остатка
CREATE OR REPLACE FUNCTION place_order(p_user BIGINT, p_product BIGINT, p_qty INT)
RETURNS BIGINT AS $$
DECLARE
v_order_id BIGINT;
v_price NUMERIC(12, 2);
BEGIN
SELECT price INTO v_price FROM products WHERE id = p_product;
IF (SELECT quantity FROM stock WHERE product_id = p_product) < p_qty THEN
RAISE EXCEPTION 'Недостаточно товара на складе (id=%)', p_product;
END IF;

INSERT INTO orders (user_id) VALUES (p_user) RETURNING id INTO v_order_id;
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES (v_order_id, p_product, p_qty, v_price);
UPDATE stock SET quantity = quantity - p_qty WHERE product_id = p_product;

RETURN v_order_id;
END;
$$ LANGUAGE plpgsql;

-- Функция расчёта выручки продавца за период
CREATE OR REPLACE FUNCTION seller_revenue(p_seller BIGINT, p_from DATE, p_to DATE)
RETURNS NUMERIC AS $$
DECLARE
v_revenue NUMERIC;
BEGIN
SELECT SUM(oi.quantity * oi.unit_price) INTO v_revenue
FROM order_items oi
JOIN products p ON p.id = oi.product_id
JOIN orders o ON o.id = oi.order_id
WHERE p.seller_id = p_seller
AND o.created_at::date BETWEEN p_from AND p_to;

RETURN COALESCE(v_revenue, 0);
END;
$$ LANGUAGE plpgsql;

-- Таблица и триггер аудита изменения цены
CREATE TABLE price_audit (
id BIGSERIAL PRIMARY KEY,
product_id BIGINT NOT NULL,
old_price NUMERIC(12, 2),
new_price NUMERIC(12, 2),
changed_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION log_price_change()
RETURNS TRIGGER AS $$
BEGIN
IF OLD.price <> NEW.price THEN
INSERT INTO price_audit (product_id, old_price, new_price)
VALUES (OLD.id, OLD.price, NEW.price);
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_price_audit
AFTER UPDATE ON products
FOR EACH ROW EXECUTE FUNCTION log_price_change();

-- Триггер автоматического пересчёта среднего рейтинга товара
CREATE OR REPLACE FUNCTION refresh_product_rating()
RETURNS TRIGGER AS $$
BEGIN
UPDATE products
SET rating = (SELECT AVG(score) FROM reviews WHERE product_id = NEW.product_id)
WHERE id = NEW.product_id;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_refresh_rating
AFTER INSERT ON reviews
FOR EACH ROW EXECUTE FUNCTION refresh_product_rating();

-- ============================================================================
-- 5. ИНДЕКСЫ ДЛЯ ОПТИМИЗАЦИИ ЗАПРОСОВ (B-tree и GIN)
-- ============================================================================

CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_cat_price ON products(category_id, price);
CREATE INDEX idx_products_attrs ON products USING GIN (attributes);

-- ============================================================================
-- 6. КОНТРОЛЬНЫЕ АНАЛИТИЧЕСКИЕ ЗАПРОСЫ
-- ============================================================================

-- Рекурсивный обход дерева категорий
WITH RECURSIVE category_tree AS (
SELECT id, name, parent_id, 1 AS level FROM categories WHERE parent_id IS NULL
UNION ALL
SELECT c.id, c.name, c.parent_id, ct.level + 1
FROM categories c JOIN category_tree ct ON ct.id = c.parent_id
)
SELECT level, name, parent_id FROM category_tree ORDER BY level, name;

-- Оконные функции: топ-3 дорогих товара в каждой категории
WITH ranked AS (
SELECT c.name AS category, p.title, p.price,
ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY p.price DESC) AS rn
FROM products p JOIN categories c ON c.id = p.category_id
)
SELECT category, title, price FROM ranked WHERE rn <= 3 ORDER BY category, price DESC;

-- Проверка индексов и JSONB через EXPLAIN ANALYZE
EXPLAIN ANALYZE
SELECT id, title, price FROM products WHERE category_id = 5 AND price < 3000;

EXPLAIN ANALYZE
SELECT id, title FROM products WHERE attributes @> '{"color": "black"}';

