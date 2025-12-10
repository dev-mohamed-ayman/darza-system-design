-- =====================================================
-- Darza Application - Complete Database Schema (MySQL)
-- Version: 2.0
-- Created: 2024-12-23
-- Database: MySQL 8.0+ / MariaDB 10.6+
-- =====================================================

-- Create database (optional - uncomment if needed)
-- CREATE DATABASE IF NOT EXISTS darza CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE darza;

-- =====================================================
-- USERS & AUTHENTICATION
-- =====================================================

CREATE TABLE users (
    id CHAR(36) PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email_verified_at TIMESTAMP NULL,
    phone_verified_at TIMESTAMP NULL,
    email_verification_token VARCHAR(255) NULL,
    phone_verification_code VARCHAR(6) NULL,
    phone_verification_expires_at TIMESTAMP NULL,
    remember_token VARCHAR(100) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_users_phone (phone_number),
    INDEX idx_users_email (email),
    INDEX idx_users_username (username),
    INDEX idx_users_deleted (deleted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- STORES
-- =====================================================

CREATE TABLE stores (
    id CHAR(36) PRIMARY KEY,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    logo_url VARCHAR(500) NULL,
    description TEXT NULL,
    owner_id CHAR(36) NULL,
    service_area_radius_km DECIMAL(10, 2) NOT NULL,
    visit_fee DECIMAL(10, 2) DEFAULT 0,
    visit_fee_note TEXT NULL,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_stores_owner (owner_id),
    INDEX idx_stores_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- SERVICE AREAS (Geographic Coverage)
-- =====================================================

CREATE TABLE service_areas (
    id CHAR(36) PRIMARY KEY,
    store_id CHAR(36) NOT NULL,
    area_name_ar VARCHAR(255) NOT NULL,
    area_name_en VARCHAR(255) NULL,
    polygon_coordinates JSON NULL, -- GeoJSON format for polygon
    -- Alternative: Use POINT for center + radius, or store as JSON
    center_latitude DECIMAL(10, 8) NULL,
    center_longitude DECIMAL(11, 8) NULL,
    radius_km DECIMAL(10, 2) NULL,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (store_id) REFERENCES stores(id) ON DELETE CASCADE,
    INDEX idx_service_areas_store (store_id),
    INDEX idx_service_areas_location (center_latitude, center_longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- CATEGORIES
-- =====================================================

CREATE TABLE categories (
    id CHAR(36) PRIMARY KEY,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    parent_id CHAR(36) NULL,
    icon_url VARCHAR(500) NULL,
    display_order INT DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_categories_parent (parent_id),
    INDEX idx_categories_slug (slug),
    INDEX idx_categories_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- PRODUCTS
-- =====================================================

CREATE TABLE products (
    id CHAR(36) PRIMARY KEY,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    description_ar TEXT NULL,
    description_en TEXT NULL,
    base_price DECIMAL(10, 2) NOT NULL,
    discount_price DECIMAL(10, 2) NULL,
    note_above_price TEXT NULL,
    note_font_color VARCHAR(7) NULL,
    note_background_color VARCHAR(7) NULL,
    category_id CHAR(36) NULL,
    store_id CHAR(36) NULL,
    is_featured TINYINT(1) DEFAULT 0,
    is_recommended TINYINT(1) DEFAULT 0,
    is_bestseller TINYINT(1) DEFAULT 0,
    average_rating DECIMAL(3, 2) DEFAULT 0,
    total_reviews INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    FOREIGN KEY (store_id) REFERENCES stores(id) ON DELETE SET NULL,
    INDEX idx_products_category (category_id),
    INDEX idx_products_store (store_id),
    INDEX idx_products_status (status),
    INDEX idx_products_featured (is_featured),
    INDEX idx_products_bestseller (is_bestseller),
    INDEX idx_products_rating (average_rating),
    FULLTEXT idx_products_search (name_ar, name_en, description_ar, description_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- PRODUCT IMAGES
-- =====================================================

CREATE TABLE product_images (
    id CHAR(36) PRIMARY KEY,
    product_id CHAR(36) NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    is_primary TINYINT(1) DEFAULT 0,
    display_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product_images_product (product_id),
    INDEX idx_product_images_primary (product_id, is_primary)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- SIZE CHARTS
-- =====================================================

CREATE TABLE size_charts (
    id CHAR(36) PRIMARY KEY,
    product_id CHAR(36) NOT NULL,
    size_name VARCHAR(50) NOT NULL,
    chest_width DECIMAL(5, 2) NULL,
    shoulder_width DECIMAL(5, 2) NULL,
    sleeve_length DECIMAL(5, 2) NULL,
    shirt_length DECIMAL(5, 2) NULL,
    waist DECIMAL(5, 2) NULL,
    image_url VARCHAR(500) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_size_charts_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- FABRICS
-- =====================================================

CREATE TABLE fabrics (
    id CHAR(36) PRIMARY KEY,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    description_ar TEXT NULL,
    description_en TEXT NULL,
    fabric_type VARCHAR(100) NOT NULL,
    cotton_percentage DECIMAL(5, 2) NULL,
    fiber_percentage DECIMAL(5, 2) NULL,
    stance VARCHAR(50) NULL,
    weight DECIMAL(8, 2) NULL,
    base_price_per_meter DECIMAL(10, 2) NOT NULL,
    discount_price_per_meter DECIMAL(10, 2) NULL,
    is_featured TINYINT(1) DEFAULT 0,
    is_recommended TINYINT(1) DEFAULT 0,
    is_bestseller TINYINT(1) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_fabrics_type (fabric_type),
    INDEX idx_fabrics_stance (stance),
    INDEX idx_fabrics_featured (is_featured),
    INDEX idx_fabrics_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- FABRIC COLORS
-- =====================================================

CREATE TABLE fabric_colors (
    id CHAR(36) PRIMARY KEY,
    fabric_id CHAR(36) NOT NULL,
    color_name_ar VARCHAR(100) NOT NULL,
    color_name_en VARCHAR(100) NULL,
    color_code VARCHAR(7) NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    stock_quantity DECIMAL(10, 2) DEFAULT 0,
    is_available TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fabric_id) REFERENCES fabrics(id) ON DELETE CASCADE,
    INDEX idx_fabric_colors_fabric (fabric_id),
    INDEX idx_fabric_colors_available (fabric_id, is_available)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- USER ADDRESSES
-- =====================================================

CREATE TABLE user_addresses (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    address_line1 TEXT NOT NULL,
    address_line2 TEXT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NULL,
    postal_code VARCHAR(20) NULL,
    country VARCHAR(100) DEFAULT 'Egypt',
    latitude DECIMAL(10, 8) NULL,
    longitude DECIMAL(11, 8) NULL,
    is_default TINYINT(1) DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_addresses_user (user_id),
    INDEX idx_user_addresses_location (latitude, longitude),
    INDEX idx_user_addresses_default (user_id, is_default)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- MEASUREMENTS
-- =====================================================

CREATE TABLE measurements (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    measurement_type VARCHAR(50) NOT NULL,
    garment_type VARCHAR(50) NOT NULL,
    chest_width DECIMAL(5, 2) NULL,
    shoulder_width DECIMAL(5, 2) NULL,
    sleeve_length DECIMAL(5, 2) NULL,
    shirt_length DECIMAL(5, 2) NULL,
    waist DECIMAL(5, 2) NULL,
    front_image_url VARCHAR(500) NULL,
    side_image_url VARCHAR(500) NULL,
    existing_garment_image_url VARCHAR(500) NULL,
    unit VARCHAR(10) DEFAULT 'cm',
    notes TEXT NULL,
    appointment_id CHAR(36) NULL,
    confidence_score DECIMAL(3, 2) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_measurements_user (user_id),
    INDEX idx_measurements_type (measurement_type),
    INDEX idx_measurements_garment_type (garment_type),
    INDEX idx_measurements_appointment (appointment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- APPOINTMENTS
-- =====================================================

CREATE TABLE appointments (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    store_id CHAR(36) NULL,
    appointment_type VARCHAR(50) NOT NULL,
    scheduled_date DATE NOT NULL,
    scheduled_time TIME NOT NULL,
    address_id CHAR(36) NULL,
    status VARCHAR(20) DEFAULT 'pending',
    visit_fee_paid DECIMAL(10, 2) DEFAULT 0,
    visit_fee_payment_status VARCHAR(20) DEFAULT 'unpaid',
    representative_id CHAR(36) NULL,
    notes TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP NULL,
    cancelled_reason TEXT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (store_id) REFERENCES stores(id) ON DELETE SET NULL,
    FOREIGN KEY (address_id) REFERENCES user_addresses(id) ON DELETE SET NULL,
    FOREIGN KEY (representative_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_appointments_user (user_id),
    INDEX idx_appointments_store (store_id),
    INDEX idx_appointments_date (scheduled_date),
    INDEX idx_appointments_status (status),
    INDEX idx_appointments_representative (representative_id),
    INDEX idx_appointments_date_time (scheduled_date, scheduled_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add foreign key constraint for measurements.appointment_id
ALTER TABLE measurements 
ADD CONSTRAINT fk_measurements_appointment 
FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE SET NULL;

-- =====================================================
-- CART ITEMS
-- =====================================================

CREATE TABLE cart_items (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    product_id CHAR(36) NOT NULL,
    fabric_id CHAR(36) NULL,
    fabric_color_id CHAR(36) NULL,
    measurement_id CHAR(36) NULL,
    size VARCHAR(50) NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    customization_notes TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (fabric_id) REFERENCES fabrics(id) ON DELETE SET NULL,
    FOREIGN KEY (fabric_color_id) REFERENCES fabric_colors(id) ON DELETE SET NULL,
    FOREIGN KEY (measurement_id) REFERENCES measurements(id) ON DELETE SET NULL,
    UNIQUE KEY unique_cart_item (user_id, product_id, fabric_id, fabric_color_id, size, measurement_id),
    INDEX idx_cart_items_user (user_id),
    INDEX idx_cart_items_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- ORDERS
-- =====================================================

CREATE TABLE orders (
    id CHAR(36) PRIMARY KEY,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id CHAR(36) NULL,
    status VARCHAR(50) DEFAULT 'pending',
    subtotal DECIMAL(10, 2) NOT NULL,
    delivery_fee DECIMAL(10, 2) DEFAULT 0,
    visit_fee DECIMAL(10, 2) DEFAULT 0,
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'unpaid',
    payment_method VARCHAR(50) NULL,
    payment_transaction_id VARCHAR(255) NULL,
    delivery_address_id CHAR(36) NULL,
    appointment_id CHAR(36) NULL,
    notes TEXT NULL,
    estimated_delivery_date DATE NULL,
    actual_delivery_date DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (delivery_address_id) REFERENCES user_addresses(id) ON DELETE SET NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE SET NULL,
    INDEX idx_orders_user (user_id),
    INDEX idx_orders_status (status),
    INDEX idx_orders_number (order_number),
    INDEX idx_orders_date (created_at),
    INDEX idx_orders_payment_status (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- ORDER ITEMS
-- =====================================================

CREATE TABLE order_items (
    id CHAR(36) PRIMARY KEY,
    order_id CHAR(36) NOT NULL,
    product_id CHAR(36) NULL,
    fabric_id CHAR(36) NULL,
    fabric_color_id CHAR(36) NULL,
    measurement_id CHAR(36) NULL,
    size VARCHAR(50) NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    customization_notes TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    FOREIGN KEY (fabric_id) REFERENCES fabrics(id) ON DELETE SET NULL,
    FOREIGN KEY (fabric_color_id) REFERENCES fabric_colors(id) ON DELETE SET NULL,
    FOREIGN KEY (measurement_id) REFERENCES measurements(id) ON DELETE SET NULL,
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- REVIEWS
-- =====================================================

CREATE TABLE reviews (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    product_id CHAR(36) NOT NULL,
    order_id CHAR(36) NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT NULL,
    images JSON NULL, -- Array of image URLs stored as JSON
    is_verified_purchase TINYINT(1) DEFAULT 0,
    is_pinned TINYINT(1) DEFAULT 0,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    UNIQUE KEY unique_review (user_id, product_id, order_id),
    INDEX idx_reviews_product (product_id),
    INDEX idx_reviews_user (user_id),
    INDEX idx_reviews_rating (rating),
    INDEX idx_reviews_pinned (product_id, is_pinned),
    INDEX idx_reviews_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- FAVORITES
-- =====================================================

CREATE TABLE favorites (
    id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    product_id CHAR(36) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    UNIQUE KEY unique_favorite (user_id, product_id),
    INDEX idx_favorites_user (user_id),
    INDEX idx_favorites_product (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Trigger to update product average rating
DELIMITER $$

CREATE TRIGGER trigger_update_product_rating_after_insert
AFTER INSERT ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET 
        average_rating = (
            SELECT AVG(rating)
            FROM reviews
            WHERE product_id = NEW.product_id
        ),
        total_reviews = (
            SELECT COUNT(*)
            FROM reviews
            WHERE product_id = NEW.product_id
        )
    WHERE id = NEW.product_id;
END$$

CREATE TRIGGER trigger_update_product_rating_after_update
AFTER UPDATE ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET 
        average_rating = (
            SELECT AVG(rating)
            FROM reviews
            WHERE product_id = NEW.product_id
        ),
        total_reviews = (
            SELECT COUNT(*)
            FROM reviews
            WHERE product_id = NEW.product_id
        )
    WHERE id = NEW.product_id;
END$$

CREATE TRIGGER trigger_update_product_rating_after_delete
AFTER DELETE ON reviews
FOR EACH ROW
BEGIN
    UPDATE products
    SET 
        average_rating = COALESCE((
            SELECT AVG(rating)
            FROM reviews
            WHERE product_id = OLD.product_id
        ), 0),
        total_reviews = (
            SELECT COUNT(*)
            FROM reviews
            WHERE product_id = OLD.product_id
        )
    WHERE id = OLD.product_id;
END$$

-- Trigger to generate order number (Laravel handles this in application layer, but here's a database trigger option)
CREATE TRIGGER trigger_generate_order_number
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.order_number IS NULL OR NEW.order_number = '' THEN
        SET NEW.order_number = CONCAT('ORD-', YEAR(CURDATE()), '-', LPAD(FLOOR(RAND() * 1000000), 6, '0'));
    END IF;
END$$

DELIMITER ;

-- =====================================================
-- VIEWS (Optional - for reporting and analytics)
-- =====================================================

-- View for product statistics
CREATE OR REPLACE VIEW product_statistics AS
SELECT 
    p.id,
    p.name_ar,
    p.name_en,
    p.base_price,
    p.discount_price,
    p.average_rating,
    p.total_reviews,
    COUNT(DISTINCT oi.id) as total_orders,
    COUNT(DISTINCT f.id) as total_favorites,
    COALESCE(SUM(oi.quantity), 0) as total_quantity_sold,
    COALESCE(SUM(oi.total_price), 0) as total_revenue
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
LEFT JOIN favorites f ON p.id = f.product_id
GROUP BY p.id, p.name_ar, p.name_en, p.base_price, p.discount_price, p.average_rating, p.total_reviews;

-- View for user orders summary
CREATE OR REPLACE VIEW user_orders_summary AS
SELECT 
    u.id as user_id,
    u.username,
    u.phone_number,
    COUNT(DISTINCT o.id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as total_spent,
    MAX(o.created_at) as last_order_date,
    COUNT(DISTINCT CASE WHEN o.status = 'completed' THEN o.id END) as completed_orders,
    COUNT(DISTINCT CASE WHEN o.status = 'pending' THEN o.id END) as pending_orders
FROM users u
LEFT JOIN orders o ON u.id = o.user_id
WHERE u.deleted_at IS NULL
GROUP BY u.id, u.username, u.phone_number;

-- =====================================================
-- NOTES FOR LARAVEL
-- =====================================================

-- Laravel Eloquent Models should use:
-- 1. UUID as primary key: use Illuminate\Database\Eloquent\Concerns\HasUuids;
-- 2. SoftDeletes trait for deleted_at
-- 3. Timestamps trait for created_at and updated_at
-- 4. Relationships: belongsTo, hasMany, hasOne, etc.
-- 5. Casts: JSON for images array, boolean for TINYINT(1), etc.

-- Example Laravel Model (User):
-- class User extends Model
-- {
--     use HasUuids, SoftDeletes, Notifiable;
--     
--     protected $fillable = ['username', 'email', 'phone_number', 'password'];
--     protected $hidden = ['password', 'remember_token'];
--     protected $casts = [
--         'email_verified_at' => 'datetime',
--         'phone_verified_at' => 'datetime',
--     ];
-- }

-- =====================================================
-- SAMPLE DATA (Optional - for testing)
-- =====================================================

-- You can add sample data here for development/testing purposes

-- =====================================================
-- END OF SCHEMA
-- =====================================================
