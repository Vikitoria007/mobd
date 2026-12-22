-- 1. Пользователи (покупатели, продавцы, администратор)
INSERT INTO users (full_name, email, phone, role)
SELECT
    'Пользователь №' || g,
    'user' || g || '@example.com',
    '+7900' || lpad(g::text, 7, '0'),
    CASE
        WHEN g = 1 THEN 'admin'
        WHEN g <= 21 THEN 'seller'
        ELSE 'customer'
    END
FROM generate_series(1, 200) AS g;

-- 2. Продавцы (20 магазинов)
INSERT INTO sellers (user_id, store_name, description)
SELECT
    g + 1,
    'Магазин №' || g,
    'Описание магазина №' || g
FROM generate_series(1, 20) AS g;

-- 3. Категории (корневые и подкатегории)
INSERT INTO categories (parent_id, name) VALUES
    (NULL, 'Электроника'),
    (NULL, 'Одежда и обувь'),
    (NULL, 'Книги'),
    (NULL, 'Дом и сад'),
    (1, 'Смартфоны и гаджеты'),
    (1, 'Ноутбуки и ПК'),
    (2, 'Мужская одежда'),
    (2, 'Женская одежда');

-- 4. Товары (1000 строк)
INSERT INTO products (seller_id, category_id, title, description, price, is_active)
SELECT
    (floor(random() * 20) + 1)::bigint,
    (floor(random() * 8) + 1)::bigint,
    'Товар №' || g,
    CASE WHEN g % 10 = 0 THEN NULL ELSE 'Описание товара №' || g END,
    round((random() * 9500 + 500)::numeric, 2),
    (g % 15 <> 0)
FROM generate_series(1, 1000) AS g;

-- 5. Складские остатки (для всех 1000 товаров)
INSERT INTO stock (product_id, quantity)
SELECT
    id,
    (floor(random() * 150))::int
FROM products;

-- 6. Корзины покупателей (100 корзин)
INSERT INTO carts (user_id)
SELECT (floor(random() * 179) + 22)::bigint
FROM generate_series(1, 100);

-- 7. Позиции в корзинах
INSERT INTO cart_items (cart_id, product_id, quantity)
SELECT DISTINCT
    (floor(random() * 100) + 1)::bigint,
    (floor(random() * 1000) + 1)::bigint,
    (floor(random() * 5) + 1)::int
FROM generate_series(1, 300)
ON CONFLICT (cart_id, product_id) DO NOTHING;

-- 8. Заказы (1000 строк)
INSERT INTO orders (user_id, status, total_amount, created_at)
SELECT
    (floor(random() * 179) + 22)::bigint,
    (ARRAY['new', 'paid', 'shipped', 'delivered', 'cancelled'])[floor(random() * 5) + 1],
    round((random() * 20000 + 1000)::numeric, 2),
    now() - (random() * interval '90 days')
FROM generate_series(1, 1000);

-- 9. Позиции заказов (2000 строк)
INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT
    ((g - 1) % 1000) + 1,
    ((g * 7) % 1000) + 1,
    (floor(random() * 4) + 1)::int,
    round((random() * 9000 + 500)::numeric, 2)
FROM generate_series(1, 2000) AS g
ON CONFLICT (order_id, product_id) DO NOTHING;

-- 10. Платежи
INSERT INTO payments (order_id, amount, status, paid_at)
SELECT
    id,
    total_amount,
    CASE
        WHEN status IN ('paid', 'shipped', 'delivered') THEN 'completed'
        WHEN status = 'cancelled' THEN 'refunded'
        ELSE 'pending'
    END,
    CASE WHEN status IN ('paid', 'shipped', 'delivered') THEN created_at + interval '10 minutes' ELSE NULL END
FROM orders;

-- 11. Отзывы
INSERT INTO reviews (user_id, product_id, score, comment)
SELECT DISTINCT
    (floor(random() * 179) + 22)::bigint,
    (floor(random() * 1000) + 1)::bigint,
    (floor(random() * 5) + 1)::int,
    'Отзыв покупателя о товаре'
FROM generate_series(1, 500)
ON CONFLICT (user_id, product_id) DO NOTHING;

-- 12. Адреса доставки
INSERT INTO addresses (user_id, city, street, house, apartment)
SELECT
    g,
    (ARRAY['Москва', 'Санкт-Петербург', 'Казань', 'Екатеринбург', 'Новосибирск'])[floor(random() * 5) + 1],
    'ул. Центральная',
    ((g % 100) + 1)::text,
    ((g % 250) + 1)::text
FROM generate_series(22, 200) AS g;

-- 13. Доставки заказов
INSERT INTO deliveries (order_id, address_id, delivery_status, delivery_date)
SELECT
    o.id,
    (SELECT id FROM addresses ORDER BY random() LIMIT 1),
    CASE
        WHEN o.status = 'delivered' THEN 'delivered'
        WHEN o.status = 'shipped' THEN 'in_transit'
        WHEN o.status = 'cancelled' THEN 'returned'
        ELSE 'pending'
    END,
    CASE WHEN o.status = 'delivered' THEN o.created_at + interval '3 days' ELSE NULL END
FROM orders o;
