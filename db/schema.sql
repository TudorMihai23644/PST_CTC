-- FoodDelivery - structura bazei de date (MySQL 8)
-- Rulare: mysql -u root -p < db/schema.sql

DROP DATABASE IF EXISTS food_delivery;
CREATE DATABASE food_delivery CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE food_delivery;

-- ---------------------------------------------------------------
-- user-service
-- ---------------------------------------------------------------

-- toti utilizatorii: clienti, proprietari de restaurant, curieri, admin
CREATE TABLE users (
    id            BIGINT       NOT NULL AUTO_INCREMENT,
    email         VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20),
    role          ENUM('CLIENT', 'RESTAURANT_OWNER', 'COURIER', 'ADMIN') NOT NULL DEFAULT 'CLIENT',
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email)
);

-- un client poate avea mai multe adrese (1:n)
CREATE TABLE addresses (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    user_id    BIGINT       NOT NULL,
    street     VARCHAR(255) NOT NULL,
    city       VARCHAR(100) NOT NULL,
    details    VARCHAR(255),
    is_default BOOLEAN      NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id),
    CONSTRAINT fk_addresses_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------
-- restaurant-service
-- ---------------------------------------------------------------

-- un proprietar poate avea mai multe restaurante (1:n)
CREATE TABLE restaurants (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    owner_id   BIGINT       NOT NULL,
    name       VARCHAR(150) NOT NULL,
    address    VARCHAR(255) NOT NULL,
    phone      VARCHAR(20),
    is_open    BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_restaurants_owner FOREIGN KEY (owner_id) REFERENCES users (id)
);

-- categorii de produse (pizza, burgeri, desert...)
CREATE TABLE categories (
    id   BIGINT       NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_categories_name (name)
);

-- meniul unui restaurant (restaurant 1:n produse, categorie 1:n produse)
CREATE TABLE menu_items (
    id            BIGINT        NOT NULL AUTO_INCREMENT,
    restaurant_id BIGINT        NOT NULL,
    category_id   BIGINT,
    name          VARCHAR(150)  NOT NULL,
    description   VARCHAR(500),
    price         DECIMAL(8, 2) NOT NULL,
    is_available  BOOLEAN       NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    CONSTRAINT fk_menu_items_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurants (id) ON DELETE CASCADE,
    CONSTRAINT fk_menu_items_category   FOREIGN KEY (category_id)   REFERENCES categories (id) ON DELETE SET NULL,
    CONSTRAINT chk_menu_items_price CHECK (price >= 0)
);

-- ---------------------------------------------------------------
-- order-service
-- ---------------------------------------------------------------

-- comanda: un client, un restaurant, o adresa de livrare
CREATE TABLE orders (
    id            BIGINT        NOT NULL AUTO_INCREMENT,
    client_id     BIGINT        NOT NULL,
    restaurant_id BIGINT        NOT NULL,
    address_id    BIGINT        NOT NULL,
    status        ENUM('CREATED', 'ACCEPTED', 'PREPARING', 'ON_THE_WAY', 'DELIVERED', 'CANCELLED')
                                NOT NULL DEFAULT 'CREATED',
    total_price   DECIMAL(10, 2) NOT NULL DEFAULT 0,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_orders_client     FOREIGN KEY (client_id)     REFERENCES users (id),
    CONSTRAINT fk_orders_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurants (id),
    CONSTRAINT fk_orders_address    FOREIGN KEY (address_id)    REFERENCES addresses (id)
);

-- legatura n:n intre comenzi si produse; pretul se copiaza la momentul comenzii
CREATE TABLE order_items (
    order_id     BIGINT        NOT NULL,
    menu_item_id BIGINT        NOT NULL,
    quantity     INT           NOT NULL,
    unit_price   DECIMAL(8, 2) NOT NULL,
    PRIMARY KEY (order_id, menu_item_id),
    CONSTRAINT fk_order_items_order     FOREIGN KEY (order_id)     REFERENCES orders (id) ON DELETE CASCADE,
    CONSTRAINT fk_order_items_menu_item FOREIGN KEY (menu_item_id) REFERENCES menu_items (id),
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0)
);

-- o comanda are o singura plata (1:1)
CREATE TABLE payments (
    id       BIGINT         NOT NULL AUTO_INCREMENT,
    order_id BIGINT         NOT NULL,
    amount   DECIMAL(10, 2) NOT NULL,
    method   ENUM('CARD', 'CASH') NOT NULL,
    status   ENUM('PENDING', 'PAID', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'PENDING',
    paid_at  TIMESTAMP      NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_payments_order (order_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------
-- delivery-service
-- ---------------------------------------------------------------

-- o comanda are o singura livrare (1:1), un curier face mai multe livrari (1:n)
CREATE TABLE deliveries (
    id           BIGINT    NOT NULL AUTO_INCREMENT,
    order_id     BIGINT    NOT NULL,
    courier_id   BIGINT,
    status       ENUM('WAITING', 'PICKED_UP', 'DELIVERED') NOT NULL DEFAULT 'WAITING',
    picked_up_at TIMESTAMP NULL,
    delivered_at TIMESTAMP NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_deliveries_order (order_id),
    CONSTRAINT fk_deliveries_order   FOREIGN KEY (order_id)   REFERENCES orders (id) ON DELETE CASCADE,
    CONSTRAINT fk_deliveries_courier FOREIGN KEY (courier_id) REFERENCES users (id)
);

-- recenzie lasata de client dupa livrare (1:1 cu comanda)
CREATE TABLE reviews (
    id         BIGINT    NOT NULL AUTO_INCREMENT,
    order_id   BIGINT    NOT NULL,
    rating     TINYINT   NOT NULL,
    comment    VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_reviews_order (order_id),
    CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
);
