-- 1. Демонстрация транзакции: отмена изменений через ROLLBACK
BEGIN;
INSERT INTO users (full_name, email, phone, role)
VALUES ('Тестовый Пользователь', 'test@example.com', '+7-999-000-00-00', 'customer');

SELECT * FROM users WHERE email = 'test@example.com';

ROLLBACK;

SELECT * FROM users WHERE email = 'test@example.com';

-- 2. Функция place_order: атомарное оформление заказа с проверкой складского остатка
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

-- Проверка работы функции place_order:
SELECT place_order(1, 1, 2);

-- 3. Функция seller_revenue: расчёт выручки продавца за заданный период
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

-- Проверка работы функции seller_revenue:
SELECT seller_revenue(1, '2026-09-01', '2026-09-30');

-- 4. Триггер аудита изменения цены товара
CREATE TABLE IF NOT EXISTS price_audit (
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

DROP TRIGGER IF EXISTS trg_price_audit ON products;
CREATE TRIGGER trg_price_audit
AFTER UPDATE ON products
FOR EACH ROW EXECUTE FUNCTION log_price_change();

-- Проверка работы триггера аудита:
UPDATE products SET price = price * 1.1 WHERE id = 1;
SELECT * FROM price_audit;

-- 5. Триггер денормализации: автоматический пересчёт среднего рейтинга товара
ALTER TABLE products ADD COLUMN IF NOT EXISTS rating NUMERIC(3, 2) DEFAULT 0;

CREATE OR REPLACE FUNCTION refresh_product_rating()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE products
    SET rating = (SELECT AVG(score) FROM reviews WHERE product_id = NEW.product_id)
    WHERE id = NEW.product_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_refresh_rating ON reviews;
CREATE TRIGGER trg_refresh_rating
AFTER INSERT ON reviews
FOR EACH ROW EXECUTE FUNCTION refresh_product_rating();

-- Проверка работы триггера пересчёта рейтинга:
INSERT INTO reviews (user_id, product_id, score, comment)
VALUES (1, 1, 5, 'Отлично!')
ON CONFLICT (user_id, product_id) DO UPDATE SET score = EXCLUDED.score, comment = EXCLUDED.comment;

SELECT id, title, rating FROM products WHERE id = 1;
