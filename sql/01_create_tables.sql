CREATE DATABASE IF NOT EXISTS primeor_ecommerce_dw
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE primeor_ecommerce_dw;

-- Desactivar temporalmente revisión de FKs si se recrea el esquema
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS locations;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS stg_orders_raw;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. Tabla de clientes
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    segment VARCHAR(64) NOT NULL,
    UNIQUE KEY uq_customer (customer_name, segment)
) ENGINE=InnoDB;

-- 2. Tabla de ubicaciones
CREATE TABLE locations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    market VARCHAR(64) NOT NULL,
    region VARCHAR(64) NOT NULL,
    country VARCHAR(100) NOT NULL,
    state VARCHAR(120) NOT NULL,
    UNIQUE KEY uq_location (market, region, country, state)
) ENGINE=InnoDB;

-- 3. Tabla de productos
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_sku VARCHAR(64) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_product (product_sku, product_name, category, sub_category)
) ENGINE=InnoDB;

-- 4. Tabla de órdenes (sin UNIQUE en order_code porque un mismo pedido en Global Superstore puede repetir código entre distintas fechas/clientes)
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_code VARCHAR(64) NOT NULL,
    customer_id INT NOT NULL,
    location_id INT NOT NULL,
    order_date DATE NOT NULL,
    ship_date DATE NOT NULL,
    ship_mode VARCHAR(64) NOT NULL,
    order_priority VARCHAR(32) NOT NULL,
    order_year SMALLINT NOT NULL,
    INDEX idx_orders_code (order_code),
    INDEX idx_orders_date (order_date),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_orders_location FOREIGN KEY (location_id) REFERENCES locations(id)
) ENGINE=InnoDB;

-- 5. Tabla de detalle de ítems por orden
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    sales DECIMAL(12,2) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(5,4) NOT NULL,
    profit DECIMAL(12,2) NOT NULL,
    shipping_cost DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;

-- 6. Tabla staging para recibir data/processed/dataset_cleaned.csv
CREATE TABLE stg_orders_raw (
    row_num INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(64),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(64),
    customer_name VARCHAR(150),
    segment VARCHAR(64),
    state VARCHAR(120),
    country VARCHAR(100),
    market VARCHAR(64),
    region VARCHAR(64),
    product_id VARCHAR(64),
    category VARCHAR(100),
    sub_category VARCHAR(100),
    product_name VARCHAR(255),
    sales DECIMAL(12,2),
    quantity INT,
    discount DECIMAL(5,4),
    profit DECIMAL(12,2),
    shipping_cost DECIMAL(12,2),
    order_priority VARCHAR(32),
    year SMALLINT
) ENGINE=InnoDB;