-- ============================================
-- PRELOVED HUB - DATABASE SCHEMA
-- ============================================

-- Membuat database
CREATE DATABASE IF NOT EXISTS preloved_hub;

-- Menggunakan database
USE preloved_hub;

-- 1. Tabel users
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    role ENUM('admin', 'customer') DEFAULT 'customer'
);

-- 2. Tabel products
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    category VARCHAR(50),
    price INT,
    stock INT,
    description TEXT,
    image_url TEXT
);

-- 3. Tabel orders
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    total_price INT,
    address TEXT,
    status VARCHAR(50) DEFAULT 'menunggu konfirmasi',
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 4. Tabel order_items
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    price INT,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Success
SELECT 'Database schema created successfully!' AS message;
