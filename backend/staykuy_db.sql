-- =============================================================================
--  STAYKUY DATABASE SCHEMA (MySQL / Laravel Compatible)
-- =============================================================================
-- This database structure is designed to interface with both custom PHP/MySQLi scripts,
-- PDO, and Laravel's Eloquent ORM. Laravel timestamps and token requirements are
-- built into the schema design.

CREATE DATABASE IF NOT EXISTS staykuy_db;
USE staykuy_db;

-- -----------------------------------------------------------------------------
-- 1. TABLE: Users
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
    uid VARCHAR(128) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    username VARCHAR(255) NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    email_verified_at TIMESTAMP NULL DEFAULT NULL,
    password VARCHAR(255) NULL DEFAULT NULL, -- Nullable to allow external Google/Firebase Auth
    phone VARCHAR(50),
    gender VARCHAR(50) NULL,
    photo_url TEXT,
    provider VARCHAR(50) DEFAULT 'password',
    fcm_token TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    is_blocked BOOLEAN DEFAULT FALSE,
    role VARCHAR(50) DEFAULT 'user',        -- 'user', 'operator', 'admin'
    remember_token VARCHAR(100) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 2. TABLE: Hotels
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS hotels (
    id VARCHAR(128) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL,
    rating DOUBLE DEFAULT 4.0,
    price INT NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    latitude DOUBLE DEFAULT 0.0,
    longitude DOUBLE DEFAULT 0.0,
    distance INT DEFAULT 1000,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- -----------------------------------------------------------------------------
-- 2b. TABLE: Hotel Features
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS hotel_features (
    hotel_id VARCHAR(128) PRIMARY KEY,
    aula INT DEFAULT 0,
    gym INT DEFAULT 0,
    spa INT DEFAULT 0,
    kolam INT DEFAULT 0,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 3. TABLE: Bookings (Transactions)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bookings (
    id VARCHAR(128) PRIMARY KEY,
    user_id VARCHAR(128),
    hotel_id VARCHAR(128),
    title VARCHAR(255) NOT NULL,    -- Keep for mobile client backward compatibility
    image VARCHAR(255) NOT NULL,    -- Keep for mobile client backward compatibility
    location VARCHAR(255),          -- Keep for mobile client backward compatibility
    room_type VARCHAR(255),
    guest_name VARCHAR(255),
    room_info VARCHAR(100),
    check_in VARCHAR(100),
    check_out VARCHAR(100),
    duration VARCHAR(50),
    price DOUBLE DEFAULT 0,
    tax DOUBLE DEFAULT 0,
    discount DOUBLE DEFAULT 0,
    total DOUBLE DEFAULT 0,
    status VARCHAR(50) DEFAULT 'Sukses',
    payment_method VARCHAR(100) DEFAULT 'Mandiri Virtual Account',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE SET NULL,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE SET NULL
);

-- -----------------------------------------------------------------------------
-- 4. TABLE: Favorites (Many-to-Many Bridge)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS favorites (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(128) NOT NULL,
    hotel_id VARCHAR(128) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    UNIQUE KEY user_hotel_unique (user_id, hotel_id)
);

-- -----------------------------------------------------------------------------
-- 5. TABLE: Reviews (Feedback & Ratings)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id VARCHAR(128) NOT NULL,
    user_id VARCHAR(128) NOT NULL,
    hotel_id VARCHAR(128) NOT NULL,
    rating DOUBLE NOT NULL,
    review_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
);

-- -----------------------------------------------------------------------------
-- 6. TABLE: Notifications (Logs & Broadcasts)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id VARCHAR(128) NULL,      -- Can be NULL for broadcast general notification
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'discount',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
);

-- =============================================================================
--  SEED DATA
-- =============================================================================

-- Seed initial hotels
INSERT INTO hotels (id, name, location, rating, price, image_url, latitude, longitude, distance) VALUES
('exp1', 'StayKuy Tembung', 'Medan, Sumatera Utara', 4.8, 1800000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
('exp2', 'StayKuy Margahayu', 'Bandung, Jawa Barat', 4.9, 2450000, 'assets/images/hotel1.jpg', -6.9175, 107.6191, 800),
('exp3', 'StayKuy Kute', 'Kuta, Bali', 4.9, 1900000, 'assets/images/hotel1.jpg', -8.4095, 115.1889, 150),
('exp4', 'StayKuy Lhokseumawe', 'Lhokseumawe, Aceh', 4.9, 1320000, 'assets/images/hotel1.jpg', 5.1801, 97.1507, 1200),
('exp5', 'StayKuy Marelan', 'Medan, Sumatera Utara', 4.7, 1700000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600),
('exp6', 'StayKuy Kelapa Gading', 'Jakarta, DKI Jakarta', 4.8, 3500000, 'assets/images/hotel1.jpg', -6.1519, 106.9069, 300),
('pop1', 'StayKuy Tembung', 'Sabang', 4.9, 1500000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
('pop2', 'StayKuy Marela', 'Marelan', 4.5, 1200000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600),
('pop3', 'StayKuy Aceh', 'Aceh', 4.7, 1100000, 'assets/images/hotel1.jpg', 5.1801, 97.1507, 1200),
('nearby1', 'StayKuy Tembung', 'Medan Tembung', 4.6, 1500000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
('nearby2', 'StayKuy Aceh', 'Banda Aceh', 4.4, 1000000, 'assets/images/hotel1.jpg', 5.5483, 95.3238, 1200),
('nearby3', 'StayKuy Belawan', 'Belawan', 4.2, 700000, 'assets/images/hotel1.jpg', 3.7845, 98.6901, 950),
('nearby4', 'StayKuy Marelan', 'Marelan', 4.1, 600000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600)
ON DUPLICATE KEY UPDATE 
    name = VALUES(name),
    location = VALUES(location),
    rating = VALUES(rating),
    price = VALUES(price),
    image_url = VALUES(image_url),
    latitude = VALUES(latitude),
    longitude = VALUES(longitude),
    distance = VALUES(distance);

-- Seed hotel features
INSERT INTO hotel_features (hotel_id, aula, gym, spa, kolam) VALUES
('exp1', 1, 0, 1, 1),
('exp2', 0, 1, 0, 1),
('exp3', 1, 1, 1, 2),
('exp4', 0, 0, 0, 0),
('exp5', 1, 1, 0, 0),
('exp6', 2, 2, 1, 1),
('pop1', 1, 0, 1, 1),
('pop2', 1, 1, 0, 0),
('pop3', 0, 0, 0, 0),
('nearby1', 1, 0, 1, 1),
('nearby2', 0, 0, 0, 0),
('nearby3', 0, 0, 1, 0),
('nearby4', 1, 1, 0, 0)
ON DUPLICATE KEY UPDATE
    aula = VALUES(aula),
    gym = VALUES(gym),
    spa = VALUES(spa),
    kolam = VALUES(kolam);

-- Seed administrative users
INSERT INTO users (uid, name, email, role, provider) VALUES
('admin123', 'Administrator StayKuy', 'admin@staykuy.com', 'admin', 'password'),
('operator123', 'Operator StayKuy', 'operator@staykuy.com', 'operator', 'password')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    role = VALUES(role);
