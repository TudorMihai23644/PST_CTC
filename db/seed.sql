-- Date de test. Rulare dupa schema.sql: mysql -u root -p < db/seed.sql
USE food_delivery;

INSERT INTO users (email, password_hash, first_name, last_name, phone, role) VALUES
('ana@test.ro',    'hash', 'Ana',    'Pop',    '0711111111', 'CLIENT'),
('mihai@test.ro',  'hash', 'Mihai',  'Ionescu','0722222222', 'RESTAURANT_OWNER'),
('radu@test.ro',   'hash', 'Radu',   'Stan',   '0733333333', 'COURIER'),
('admin@test.ro',  'hash', 'Admin',  'Admin',  NULL,         'ADMIN');

INSERT INTO addresses (user_id, street, city, details, is_default) VALUES
(1, 'Str. Iuliu Maniu 41', 'Brasov', 'Ap. 12', TRUE);

INSERT INTO restaurants (owner_id, name, address, phone) VALUES
(2, 'Pizzeria Tampa', 'Str. Republicii 10, Brasov', '0268111222');

INSERT INTO categories (name) VALUES ('Pizza'), ('Bauturi');

INSERT INTO menu_items (restaurant_id, category_id, name, description, price) VALUES
(1, 1, 'Pizza Margherita', 'Sos de rosii, mozzarella', 32.00),
(1, 1, 'Pizza Diavola',    'Salam picant, mozzarella', 38.50),
(1, 2, 'Limonada',         '400 ml',                   12.00);

INSERT INTO orders (client_id, restaurant_id, address_id, status, total_price) VALUES
(1, 1, 1, 'DELIVERED', 76.00);

INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price) VALUES
(1, 1, 2, 32.00),
(1, 3, 1, 12.00);

INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
(1, 76.00, 'CARD', 'PAID', NOW());

INSERT INTO deliveries (order_id, courier_id, status, picked_up_at, delivered_at) VALUES
(1, 3, 'DELIVERED', NOW() - INTERVAL 20 MINUTE, NOW());

INSERT INTO reviews (order_id, rating, comment) VALUES
(1, 5, 'A venit calda si repede.');
