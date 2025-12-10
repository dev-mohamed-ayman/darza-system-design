# نظام درزة (Darza) - تصميم النظام الكامل
## System Design Document

---

## 📋 جدول المحتويات
1. [نظرة عامة على النظام](#نظرة-عامة)
2. [معمارية النظام](#معمارية-النظام)
3. [تصميم قاعدة البيانات](#تصميم-قاعدة-البيانات)
4. [واجهات برمجة التطبيقات (API)](#واجهات-برمجة-التطبيقات)
5. [تدفق العمليات](#تدفق-العمليات)
6. [البنية التقنية](#البنية-التقنية)
7. [الأمان](#الأمان)
8. [القابلية للتوسع](#القابلية-للتوسع)

---

## 1. نظرة عامة على النظام {#نظرة-عامة}

### 1.1 وصف المشروع
**درزة (Darza)** هو تطبيق موبايل متكامل للخياطة والتطريز المخصص. يتيح للمستخدمين:
- تصفح المنتجات والمواد الخام (الأقمشة)
- حجز مواعيد للزيارات المنزلية
- أخذ المقاسات باستخدام الكاميرا أو مندوب ميداني
- إدارة الطلبات والتسوق

### 1.2 المتطلبات الوظيفية الرئيسية
- **إدارة المستخدمين**: تسجيل دخول، تسجيل جديد، إدارة الحساب
- **إدارة المنتجات**: عرض المنتجات، البحث، الفئات، المفضلة
- **نظام المواعيد**: حجز مواعيد زيارة مندوب
- **التحقق من نطاق الخدمة**: التأكد من توفر الخدمة في المنطقة
- **أخذ المقاسات**: طريقتان (مندوب / كاميرا)
- **عربة التسوق**: إدارة الطلبات والدفع
- **إدارة الأقمشة**: عرض الأقمشة، الفلترة، الاختيار

### 1.3 المتطلبات غير الوظيفية
- **الأداء**: استجابة < 2 ثانية للعمليات العادية
- **القابلية للتوسع**: دعم 10,000+ مستخدم متزامن
- **الأمان**: تشفير البيانات، حماية من SQL Injection، XSS
- **التوفر**: 99.9% uptime
- **التوافق**: iOS و Android

---

## 2. معمارية النظام {#معمارية-النظام}

### 2.1 المعمارية العامة (Modular Monolith with Laravel)

```
┌─────────────────────────────────────────────────────────────┐
│                     Client Layer                             │
├──────────────────────────┬───────────────────────────────────┤
│   Flutter Mobile App     │    Web App (Inertia.js + Vue.js) │
│   (iOS & Android)        │    (Admin Panel / Website)       │
└──────────────┬───────────┴───────────────────────────────────┘
               │
               │ HTTPS / REST API
               │
┌──────────────▼───────────────────────────────────────────────┐
│              Laravel Application                             │
│              (Modular Monolith)                              │
├───────────────────────────────────────────────────────────────┤
│  ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌───────────┐ │
│  │   Auth    │  │  Product  │  │Appointment│  │Measurement│ │
│  │  Module   │  │  Module   │  │  Module   │  │  Module   │ │
│  └───────────┘  └───────────┘  └───────────┘  └───────────┘ │
│  ┌───────────┐  ┌───────────┐  ┌───────────┐  ┌───────────┐ │
│  │  Payment  │  │Notification│ │ Location  │  │  Fabric   │ │
│  │  Module   │  │  Module    │ │  Module   │  │  Module   │ │
│  └───────────┘  └───────────┘  └───────────┘  └───────────┘ │
│                                                                │
│  • API Routes (RESTful)                                       │
│  • Inertia.js Routes (Web)                                    │
│  • Laravel Queue (Background Jobs)                            │
│  • Laravel Events & Listeners                                 │
└──────────────┬───────────────────────────────────────────────┘
               │
┌──────────────▼───────────────────────────────────────────────┐
│                    Data Layer                                 │
├──────────────┬──────────────┬─────────────────────────────────┤
│    MySQL     │    Redis     │   File Storage / S3            │
│ (Primary DB) │   (Cache)    │   (Media Files)                │
│              │   (Sessions) │                                 │
│  phpMyAdmin  │   (Queues)   │                                 │
│  (Admin UI)  │              │                                 │
└──────────────┴──────────────┴─────────────────────────────────┘
```

### 2.2 تفاصيل الوحدات (Modules)

#### 2.2.1 وحدة المصادقة (Auth Module)
- **المسؤوليات**:
  - تسجيل الدخول (باسم المستخدم/كلمة المرور أو رقم الهاتف)
  - التسجيل الجديد
  - التحقق من رقم الهاتف (OTP)
  - التحقق من البريد الإلكتروني
  - إدارة الجلسات (Laravel Sanctum/Passport)
  - تحديث كلمة المرور

- **التقنيات**: Laravel 10/11, Laravel Sanctum (API Tokens), Twilio (SMS/OTP)

#### 2.2.2 وحدة المنتجات (Product Module)
- **المسؤوليات**:
  - إدارة المنتجات (CRUD)
  - البحث والفلترة
  - إدارة الفئات
  - إدارة المفضلة
  - التقييمات والمراجعات
  - المنتجات ذات الصلة

- **التقنيات**: Laravel 10/11, Laravel Scout (للبحث - Algolia/Meilisearch) أو MySQL Full-Text Search

#### 2.2.3 وحدة المواعيد (Appointment Module)
- **المسؤوليات**:
  - حجز المواعيد
  - إدارة تقويم المواعيد
  - إشعارات المواعيد
  - تأكيد المواعيد

- **التقنيات**: Laravel 10/11, Laravel Queue (للخلفيات), Laravel Events & Listeners

#### 2.2.4 وحدة أخذ المقاسات (Measurement Module)
- **المسؤوليات**:
  - معالجة الصور من الكاميرا
  - تحليل المقاسات باستخدام ML/AI (يمكن أن يكون API خارجي)
  - إدارة المقاسات اليدوية
  - ربط المقاسات بالطلبات

- **التقنيات**: Laravel 10/11, Intervention Image (لمعالجة الصور), يمكن ربط API خارجي للـ ML

#### 2.2.5 وحدة الموقع (Location Module)
- **المسؤوليات**:
  - التحقق من نطاق الخدمة
  - إدارة العناوين
  - حساب المسافات (Haversine formula)
  - Geofencing

- **التقنيات**: Laravel 10/11, MySQL Spatial Data أو JSON لحفظ الإحداثيات

#### 2.2.6 وحدة الأقمشة (Fabric Module)
- **المسؤوليات**:
  - إدارة الأقمشة
  - الفلترة (الوقفة، الوزن، اللون)
  - إدارة المشتنا المميزة
  - أسعار الأقمشة

- **التقنيات**: Laravel 10/11, Laravel Eloquent للفلترة

#### 2.2.7 وحدة الدفع (Payment Module)
- **المسؤوليات**:
  - معالجة المدفوعات
  - إدارة الفواتير
  - المبالغ المقتطعة/المسترجعة للزيارات

- **التقنيات**: Laravel 10/11, Laravel Cashier (Stripe) أو Laravel Payment Packages (PayPal/Paymob)

#### 2.2.8 وحدة الإشعارات (Notification Module)
- **المسؤوليات**:
  - إشعارات Push
  - إشعارات SMS
  - إشعارات البريد الإلكتروني

- **التقنيات**: Laravel 10/11, Laravel Notifications, Firebase Cloud Messaging, Twilio (SMS), Laravel Mail

---

## 3. تصميم قاعدة البيانات {#تصميم-قاعدة-البيانات}

### 3.1 مخطط قاعدة البيانات (ERD)

#### 3.1.1 جدول المستخدمين (users)
```sql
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
    INDEX idx_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

#### 3.1.2 جدول المنتجات (products)
```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255),
    description_ar TEXT,
    description_en TEXT,
    base_price DECIMAL(10, 2) NOT NULL,
    discount_price DECIMAL(10, 2),
    note_above_price TEXT,
    note_font_color VARCHAR(7), -- Hex color
    note_background_color VARCHAR(7),
    category_id UUID REFERENCES categories(id),
    store_id UUID REFERENCES stores(id),
    is_featured BOOLEAN DEFAULT FALSE,
    is_recommended BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    average_rating DECIMAL(3, 2) DEFAULT 0,
    total_reviews INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active', -- active, inactive, out_of_stock
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_store ON products(store_id);
CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_featured ON products(is_featured);
```

#### 3.1.3 جدول صور المنتجات (product_images)
```sql
CREATE TABLE product_images (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    image_url VARCHAR(500) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    display_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_product_images_product ON product_images(product_id);
```

#### 3.1.4 جدول الفئات (categories)
```sql
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255),
    slug VARCHAR(255) UNIQUE NOT NULL,
    parent_id UUID REFERENCES categories(id),
    icon_url VARCHAR(500),
    display_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_categories_parent ON categories(parent_id);
CREATE INDEX idx_categories_slug ON categories(slug);
```

#### 3.1.5 جدول المتاجر (stores)
```sql
CREATE TABLE stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255),
    logo_url VARCHAR(500),
    description TEXT,
    owner_id UUID REFERENCES users(id),
    service_area_radius_km DECIMAL(10, 2) NOT NULL, -- في الكيلومترات
    visit_fee DECIMAL(10, 2) DEFAULT 0, -- مبلغ الزيارة
    visit_fee_note TEXT, -- ملاحظة عن المبلغ (مسترجع/مقتطع)
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### 3.1.6 جدول المواعيد (appointments)
```sql
CREATE TABLE appointments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    store_id UUID REFERENCES stores(id),
    appointment_type VARCHAR(50) NOT NULL, -- 'measurement', 'fabric_pickup', 'existing_garment'
    scheduled_date DATE NOT NULL,
    scheduled_time TIME NOT NULL,
    address_id UUID REFERENCES user_addresses(id),
    status VARCHAR(20) DEFAULT 'pending', -- pending, confirmed, completed, cancelled
    visit_fee_paid DECIMAL(10, 2) DEFAULT 0,
    visit_fee_payment_status VARCHAR(20) DEFAULT 'unpaid', -- unpaid, paid, refunded
    representative_id UUID REFERENCES users(id), -- المندوب
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP NULL,
    cancelled_reason TEXT
);

CREATE INDEX idx_appointments_user ON appointments(user_id);
CREATE INDEX idx_appointments_store ON appointments(store_id);
CREATE INDEX idx_appointments_date ON appointments(scheduled_date);
CREATE INDEX idx_appointments_status ON appointments(status);
```

#### 3.1.7 جدول العناوين (user_addresses)
```sql
CREATE TABLE user_addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    address_line1 TEXT NOT NULL,
    address_line2 TEXT,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'Egypt',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_user_addresses_user ON user_addresses(user_id);
CREATE INDEX idx_user_addresses_location ON user_addresses(latitude, longitude);
```

#### 3.1.8 جدول المقاسات (measurements)
```sql
CREATE TABLE measurements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    measurement_type VARCHAR(50) NOT NULL, -- 'camera', 'manual', 'representative', 'existing_garment'
    garment_type VARCHAR(50) NOT NULL, -- 'top', 'dress', etc.
    -- المقاسات بالسنتميتر
    chest_width DECIMAL(5, 2),
    shoulder_width DECIMAL(5, 2),
    sleeve_length DECIMAL(5, 2),
    shirt_length DECIMAL(5, 2),
    waist DECIMAL(5, 2),
    -- صور المقاسات (للمسح بالكاميرا)
    front_image_url VARCHAR(500),
    side_image_url VARCHAR(500),
    existing_garment_image_url VARCHAR(500),
    -- معلومات إضافية
    unit VARCHAR(10) DEFAULT 'cm', -- cm, inch
    notes TEXT,
    appointment_id UUID REFERENCES appointments(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_measurements_user ON measurements(user_id);
CREATE INDEX idx_measurements_appointment ON measurements(appointment_id);
```

#### 3.1.9 جدول الأقمشة (fabrics)
```sql
CREATE TABLE fabrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255),
    description_ar TEXT,
    description_en TEXT,
    fabric_type VARCHAR(100) NOT NULL, -- 'cotton', 'mixed', etc.
    cotton_percentage DECIMAL(5, 2),
    fiber_percentage DECIMAL(5, 2),
    stance VARCHAR(50), -- 'half_stance', 'light', 'medium', 'heavy'
    weight DECIMAL(8, 2), -- بالجرام
    base_price_per_meter DECIMAL(10, 2) NOT NULL,
    discount_price_per_meter DECIMAL(10, 2),
    is_featured BOOLEAN DEFAULT FALSE,
    is_recommended BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fabrics_type ON fabrics(fabric_type);
CREATE INDEX idx_fabrics_stance ON fabrics(stance);
CREATE INDEX idx_fabrics_featured ON fabrics(is_featured);
```

#### 3.1.10 جدول ألوان الأقمشة (fabric_colors)
```sql
CREATE TABLE fabric_colors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fabric_id UUID REFERENCES fabrics(id) ON DELETE CASCADE,
    color_name_ar VARCHAR(100) NOT NULL,
    color_name_en VARCHAR(100),
    color_code VARCHAR(7) NOT NULL, -- Hex color
    image_url VARCHAR(500) NOT NULL,
    stock_quantity DECIMAL(10, 2) DEFAULT 0, -- بالمتر
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fabric_colors_fabric ON fabric_colors(fabric_id);
```

#### 3.1.11 جدول عربة التسوق (cart_items)
```sql
CREATE TABLE cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    fabric_id UUID REFERENCES fabrics(id),
    fabric_color_id UUID REFERENCES fabric_colors(id),
    measurement_id UUID REFERENCES measurements(id),
    size VARCHAR(50),
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    customization_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id, fabric_id, fabric_color_id, size)
);

CREATE INDEX idx_cart_items_user ON cart_items(user_id);
```

#### 3.1.12 جدول الطلبات (orders)
```sql
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id UUID REFERENCES users(id),
    status VARCHAR(50) DEFAULT 'pending', -- pending, confirmed, in_progress, completed, cancelled
    subtotal DECIMAL(10, 2) NOT NULL,
    delivery_fee DECIMAL(10, 2) DEFAULT 0,
    visit_fee DECIMAL(10, 2) DEFAULT 0,
    discount_amount DECIMAL(10, 2) DEFAULT 0,
    total_amount DECIMAL(10, 2) NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'unpaid', -- unpaid, paid, partial, refunded
    payment_method VARCHAR(50),
    delivery_address_id UUID REFERENCES user_addresses(id),
    appointment_id UUID REFERENCES appointments(id),
    notes TEXT,
    estimated_delivery_date DATE,
    actual_delivery_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP NULL
);

CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_number ON orders(order_number);
```

#### 3.1.13 جدول عناصر الطلب (order_items)
```sql
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id),
    fabric_id UUID REFERENCES fabrics(id),
    fabric_color_id UUID REFERENCES fabric_colors(id),
    measurement_id UUID REFERENCES measurements(id),
    size VARCHAR(50),
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    customization_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_order_items_order ON order_items(order_id);
```

#### 3.1.14 جدول التقييمات (reviews)
```sql
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    order_id UUID REFERENCES orders(id),
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    images TEXT[], -- Array of image URLs
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    is_pinned BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id, order_id)
);

CREATE INDEX idx_reviews_product ON reviews(product_id);
CREATE INDEX idx_reviews_user ON reviews(user_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);
```

#### 3.1.15 جدول المفضلة (favorites)
```sql
CREATE TABLE favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, product_id)
);

CREATE INDEX idx_favorites_user ON favorites(user_id);
CREATE INDEX idx_favorites_product ON favorites(product_id);
```

#### 3.1.16 جدول المقاسات الجاهزة (size_charts)
```sql
CREATE TABLE size_charts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    size_name VARCHAR(50) NOT NULL, -- 'S', 'M', 'L', etc.
    chest_width DECIMAL(5, 2),
    shoulder_width DECIMAL(5, 2),
    sleeve_length DECIMAL(5, 2),
    shirt_length DECIMAL(5, 2),
    waist DECIMAL(5, 2),
    image_url VARCHAR(500), -- صورة جدول القياسات
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_size_charts_product ON size_charts(product_id);
```

#### 3.1.17 جدول نطاق الخدمة (service_areas)
```sql
CREATE TABLE service_areas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    area_name_ar VARCHAR(255) NOT NULL,
    area_name_en VARCHAR(255),
    polygon_coordinates JSONB NOT NULL, -- GeoJSON Polygon
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_service_areas_store ON service_areas(store_id);
-- Enable PostGIS extension for geospatial queries
CREATE INDEX idx_service_areas_polygon ON service_areas USING GIST(polygon_coordinates);
```

---

## 4. واجهات برمجة التطبيقات (API) {#واجهات-برمجة-التطبيقات}

### 4.1 Authentication APIs

#### POST /api/v1/auth/register
```json
Request Body:
{
  "phone_number": "+201234567890",
  "email": "user@example.com", // optional
  "password": "SecurePass123!",
  "verification_code": "123456"
}

Response:
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "username": "user123",
      "phone_number": "+201234567890",
      "email": "user@example.com",
      "phone_verified": true,
      "email_verified": false
    },
    "token": "jwt_token_here",
    "refresh_token": "refresh_token_here"
  }
}
```

#### POST /api/v1/auth/login
```json
Request Body (Option 1 - Username/Password):
{
  "login_type": "username",
  "username": "user123",
  "password": "SecurePass123!"
}

Request Body (Option 2 - Phone):
{
  "login_type": "phone",
  "phone_number": "+201234567890",
  "verification_code": "123456"
}

Response:
{
  "success": true,
  "data": {
    "user": { /* user object */ },
    "token": "jwt_token_here",
    "refresh_token": "refresh_token_here"
  }
}
```

#### POST /api/v1/auth/send-otp
```json
Request Body:
{
  "phone_number": "+201234567890"
}

Response:
{
  "success": true,
  "message": "OTP sent successfully",
  "expires_in": 300 // seconds
}
```

### 4.2 Product APIs

#### GET /api/v1/products
```json
Query Parameters:
- page: number (default: 1)
- limit: number (default: 20)
- category_id: uuid (optional)
- search: string (optional)
- min_price: number (optional)
- max_price: number (optional)
- sort_by: string (default: "created_at") // "price", "rating", "popularity"
- order: string (default: "desc") // "asc", "desc"

Response:
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "uuid",
        "name_ar": "توب موديل",
        "name_en": "Top Model",
        "base_price": 299.99,
        "discount_price": 249.99,
        "note_above_price": "عرض خاص",
        "average_rating": 4.5,
        "total_reviews": 120,
        "primary_image": "https://...",
        "is_featured": true,
        "is_recommended": false,
        "is_bestseller": true
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 150,
      "total_pages": 8
    }
  }
}
```

#### GET /api/v1/products/:id
```json
Response:
{
  "success": true,
  "data": {
    "product": {
      "id": "uuid",
      "name_ar": "توب موديل",
      "description_ar": "وصف مفصل للمنتج...",
      "base_price": 299.99,
      "discount_price": 249.99,
      "images": [
        { "url": "...", "is_primary": true },
        { "url": "...", "is_primary": false }
      ],
      "sizes": ["S", "M", "L", "XL"],
      "colors": ["أحمر", "أزرق", "أسود"],
      "average_rating": 4.5,
      "total_reviews": 120,
      "has_size_chart": true,
      "size_chart_url": "https://...",
      "related_products": [ /* array of products */ ],
      "reviews": [ /* array of reviews */ ]
    }
  }
}
```

### 4.3 Appointment APIs

#### POST /api/v1/appointments
```json
Request Body:
{
  "appointment_type": "measurement", // "measurement", "fabric_pickup", "existing_garment"
  "scheduled_date": "2024-12-25",
  "scheduled_time": "14:00",
  "address_id": "uuid",
  "store_id": "uuid",
  "notes": "ملاحظات إضافية"
}

Response:
{
  "success": true,
  "data": {
    "appointment": {
      "id": "uuid",
      "appointment_type": "measurement",
      "scheduled_date": "2024-12-25",
      "scheduled_time": "14:00",
      "status": "pending",
      "visit_fee": 50.00,
      "visit_fee_note": "المبلغ مسترجع من قيمة الطلب",
      "address": { /* address object */ }
    },
    "payment_required": true,
    "payment_url": "/api/v1/payments/appointment-fee"
  }
}
```

#### GET /api/v1/appointments/available-slots
```json
Query Parameters:
- store_id: uuid (required)
- date: string (YYYY-MM-DD) (required)

Response:
{
  "success": true,
  "data": {
    "date": "2024-12-25",
    "available_slots": [
      "09:00",
      "10:00",
      "11:00",
      "14:00",
      "15:00",
      "16:00"
    ],
    "shortcuts": {
      "today": "2024-12-23",
      "tomorrow": "2024-12-24",
      "day_after_tomorrow": "2024-12-25"
    }
  }
}
```

### 4.4 Location Service APIs

#### POST /api/v1/location/check-service-area
```json
Request Body:
{
  "store_id": "uuid",
  "latitude": 30.0444,
  "longitude": 31.2357,
  "address_line1": "123 Main Street",
  "city": "Cairo"
}

Response:
{
  "success": true,
  "data": {
    "is_within_service_area": true,
    "distance_km": 5.2,
    "service_radius_km": 10.0,
    "visit_fee": 50.00,
    "visit_fee_note": "المبلغ مسترجع من قيمة الطلب"
  }
}
```

### 4.5 Measurement APIs

#### POST /api/v1/measurements/camera
```json
Request Body (multipart/form-data):
{
  "front_image": File,
  "side_image": File,
  "garment_type": "top",
  "user_id": "uuid"
}

Response:
{
  "success": true,
  "data": {
    "measurement_id": "uuid",
    "measurements": {
      "chest_width": 45.5,
      "shoulder_width": 42.0,
      "sleeve_length": 60.0,
      "shirt_length": 72.0,
      "waist": 38.0
    },
    "unit": "cm",
    "confidence_score": 0.95
  }
}
```

#### POST /api/v1/measurements/manual
```json
Request Body:
{
  "garment_type": "top",
  "measurements": {
    "chest_width": 45.5,
    "shoulder_width": 42.0,
    "sleeve_length": 60.0,
    "shirt_length": 72.0,
    "waist": 38.0
  },
  "unit": "cm", // "cm" or "inch"
  "notes": "ملاحظات إضافية"
}

Response:
{
  "success": true,
  "data": {
    "measurement_id": "uuid",
    "measurements": { /* same as input */ }
  }
}
```

### 4.6 Fabric APIs

#### GET /api/v1/fabrics
```json
Query Parameters:
- page: number
- limit: number
- stance: string // "half_stance", "light", "medium", "heavy"
- color: string
- fabric_type: string
- min_weight: number
- max_weight: number
- is_featured: boolean

Response:
{
  "success": true,
  "data": {
    "fabrics": [
      {
        "id": "uuid",
        "name_ar": "قطن مصري",
        "fabric_type": "cotton",
        "cotton_percentage": 100.0,
        "stance": "medium",
        "weight": 180.5,
        "base_price_per_meter": 150.00,
        "discount_price_per_meter": 120.00,
        "colors": [
          {
            "id": "uuid",
            "color_name_ar": "أبيض",
            "color_code": "#FFFFFF",
            "image_url": "https://...",
            "is_available": true
          }
        ],
        "is_featured": true,
        "is_recommended": false
      }
    ],
    "pagination": { /* pagination object */ }
  }
}
```

#### POST /api/v1/fabrics/:id/select
```json
Request Body:
{
  "fabric_color_id": "uuid",
  "quantity_meters": 2.5
}

Response:
{
  "success": true,
  "message": "Fabric selected successfully",
  "data": {
    "fabric_selection_id": "uuid"
  }
}
```

### 4.7 Cart APIs

#### GET /api/v1/cart
```json
Response:
{
  "success": true,
  "data": {
    "cart_items": [
      {
        "id": "uuid",
        "product": { /* product object */ },
        "fabric": { /* fabric object */ },
        "fabric_color": { /* color object */ },
        "measurement_id": "uuid",
        "size": "M",
        "quantity": 1,
        "unit_price": 299.99,
        "total_price": 299.99
      }
    ],
    "subtotal": 599.98,
    "delivery_fee": 0,
    "total": 599.98
  }
}
```

#### POST /api/v1/cart/add
```json
Request Body:
{
  "product_id": "uuid",
  "fabric_id": "uuid", // optional
  "fabric_color_id": "uuid", // optional
  "measurement_id": "uuid", // optional
  "size": "M", // optional
  "quantity": 1,
  "customization_notes": "ملاحظات التخصيص"
}

Response:
{
  "success": true,
  "message": "Item added to cart",
  "data": {
    "cart_item": { /* cart item object */ }
  }
}
```

### 4.8 Order APIs

#### POST /api/v1/orders/create
```json
Request Body:
{
  "delivery_address_id": "uuid",
  "appointment_id": "uuid", // optional
  "payment_method": "credit_card",
  "notes": "ملاحظات الطلب"
}

Response:
{
  "success": true,
  "data": {
    "order": {
      "id": "uuid",
      "order_number": "ORD-2024-001234",
      "status": "pending",
      "subtotal": 599.98,
      "delivery_fee": 25.00,
      "visit_fee": 50.00,
      "total_amount": 674.98,
      "payment_status": "unpaid",
      "estimated_delivery_date": "2025-01-10"
    },
    "payment_url": "/api/v1/payments/process"
  }
}
```

---

## 5. تدفق العمليات {#تدفق-العمليات}

### 5.1 تدفق تسجيل الدخول والتسجيل

```
1. المستخدم يفتح التطبيق
   ↓
2. عرض شاشة Splash مع شعار متحرك
   ↓
3. المستخدم يختار "تسجيل الدخول" أو "التسجيل"
   ↓
4a. إذا اختار تسجيل الدخول:
    - إدخال اسم المستخدم وكلمة المرور
    - أو إدخال رقم الهاتف + كود التحقق
   ↓
4b. إذا اختار التسجيل:
    - إدخال رقم الهاتف (إجباري)
    - إدخال البريد الإلكتروني (اختياري)
    - إدخال كلمة المرور
    - إرسال كود التحقق للهاتف
    - التحقق من الكود
    - إذا أدخل بريد إلكتروني: إرسال رابط التأكيد
   ↓
5. تسجيل الدخول الناجح → الواجهة الرئيسية
```

### 5.2 تدفق حجز موعد الزيارة

```
1. المستخدم يضغط على "حجز موعد"
   ↓
2. اختيار نوع الموعد:
   - أخذ القياسات والتفصيل
   - استلام القماش
   - أخذ المقاسات من ثوب موجود
   ↓
3. تحديد العنوان:
   - اختيار عنوان مسجل
   - أو إضافة عنوان جديد
   ↓
4. التحقق من نطاق الخدمة:
   - API Call: POST /api/v1/location/check-service-area
   - إذا خارج النطاق → رسالة خطأ + زر "رجوع"
   - إذا داخل النطاق → المتابعة
   ↓
5. اختيار التاريخ:
   - اختصارات: اليوم، غداً، بعد غداً
   - أو اختيار من التقويم
   ↓
6. اختيار الوقت:
   - GET /api/v1/appointments/available-slots
   - عرض الأوقات المتاحة
   ↓
7. إذا كان هناك مبلغ زيارة:
   - عرض صفحة الدفع
   - معالجة الدفع
   ↓
8. تأكيد الحجز:
   - POST /api/v1/appointments
   - إرسال إشعار تأكيد
   ↓
9. عرض صفحة تأكيد الحجز
```

### 5.3 تدفق أخذ المقاسات بالكاميرا

```
1. المستخدم يختار "تسجيل المقاس باستخدام الكاميرا"
   ↓
2. عرض صفحة التعليمات:
   - مقطع فيديو توضيحي
   - زر "تخطي"
   ↓
3. شرح طريقة اللقطة الأولى:
   - تعليمات الوضعية
   - زر "افتح الكاميرا"
   ↓
4. التقاط اللقطة الأولى (من الأمام):
   - فتح الكاميرا
   - التقاط الصورة
   - معاينة الصورة
   - تأكيد أو إعادة
   ↓
5. شرح طريقة اللقطة الثانية:
   - تعليمات الوضعية
   - زر "افتح الكاميرا"
   ↓
6. التقاط اللقطة الثانية (من الجانب):
   - فتح الكاميرا
   - التقاط الصورة
   - معاينة الصورة
   - تأكيد أو إعادة
   ↓
7. معالجة الصور:
   - POST /api/v1/measurements/camera
   - AI/ML Processing
   ↓
8. عرض النتائج:
   - رسالة "تم تسجيل المقاس بنجاح"
   - عرض المقاسات المستخرجة
   - إمكانية التعديل اليدوي
   ↓
9. حفظ المقاسات:
   - حفظ في قاعدة البيانات
   - ربطها بحساب المستخدم
   ↓
10. الانتقال للخطوة التالية (اختيار القماش)
```

### 5.4 تدفق اختيار القماش والشراء

```
1. بعد تحديد نوع التفصيل
   ↓
2. عرض صفحة "اختيار القماش"
   - قائمة بالأقمشة المتاحة
   - فلاتر: الوقفة، الوزن، اللون، النوع
   ↓
3. المستخدم يختار قماش:
   - عرض تفاصيل القماش
   - عرض الألوان المتاحة
   ↓
4. اختيار اللون:
   - عرض صور الألوان
   - اختيار اللون
   ↓
5. إضافة للمنتج:
   - ربط القماش واللون بالمنتج
   - إضافة لعربة التسوق
   ↓
6. إذا اختار "إرسال مندوب لاستلام القماش":
   - فتح نظام المواعيد (نفس تدفق 5.2)
   ↓
7. إتمام عملية الشراء:
   - مراجعة الطلب
   - اختيار عنوان التسليم
   - اختيار طريقة الدفع
   ↓
8. تأكيد الطلب:
   - POST /api/v1/orders/create
   - معالجة الدفع
   ↓
9. عرض صفحة تأكيد الطلب
```

### 5.5 تدفق استعراض المنتج والشراء

```
1. المستخدم في الصفحة الرئيسية
   ↓
2. تصفح المنتجات:
   - GET /api/v1/products
   - فلترة حسب الفئة
   - بحث
   ↓
3. اختيار منتج:
   - GET /api/v1/products/:id
   ↓
4. عرض صفحة المنتج:
   - صور المنتج (رئيسية + فرعية)
   - اسم المنتج
   - السعر (قبل وبعد)
   - ملاحظة فوق السعر (إن وجدت)
   - التقييمات (نجوم + عدد المقيمين)
   - وصف المنتج
   - المقاسات المتاحة
   - الألوان المتاحة
   - زر "استعراض جدول القياسات" (إن وجد)
   - المنتجات ذات الصلة
   - التقييمات والمراجعات
   ↓
5. إضافة للسلة:
   - اختيار المقاس (إن وجد)
   - اختيار اللون (إن وجد)
   - اختيار القماش (إن كان مخصص)
   - اختيار المقاس المحفوظ أو إدخال جديد
   - إدخال الكمية
   - POST /api/v1/cart/add
   ↓
6. المتابعة للشراء:
   - GET /api/v1/cart
   - مراجعة الطلب
   - إتمام الطلب
```

---

## 6. البنية التقنية {#البنية-التقنية}

### 6.1 Backend Stack

#### Core Technologies
- **Language**: PHP 8.2+
- **Framework**: Laravel 10+ / Laravel 11
- **Database**: MySQL 8.0+ / MariaDB 10.6+
- **Database Management**: phpMyAdmin
- **Cache**: Redis 7+ (للجلسات والكاش)
- **Queue**: Laravel Queue (Redis/Database driver)
- **Object Storage**: Laravel Filesystem / AWS S3 (للصور والملفات)

#### Architecture (Modular Monolith)
```
Laravel Application Structure:
1. Auth Module (Laravel Sanctum/JWT)
2. Product Module
3. Appointment Module
4. Measurement Module (يمكن دمجه مع Laravel أو API خارجي)
5. Location Module
6. Fabric Module
7. Payment Module
8. Notification Module

API Layer:
- RESTful API (Laravel API Routes)
- Inertia.js (للواجهة الإدارية/الويب)
```

#### Web Frontend (Admin Panel)
- **Framework**: Inertia.js
- **Frontend Library**: Vue.js 3
- **UI Framework**: يمكن استخدام Tailwind CSS + Headless UI أو Vuetify
- **Architecture**: SPA-like experience بدون API calls منفصلة

### 6.2 Frontend (Mobile) Stack

#### Cross-Platform Mobile
- **Framework**: Flutter 3.0+
- **Language**: Dart
- **Architecture**: BLoC / Provider / Riverpod
- **State Management**: BLoC Pattern أو Provider
- **Networking**: Dio / http package
- **Local Storage**: SharedPreferences / Hive
- **Image Loading**: CachedNetworkImage
- **API Integration**: REST API مع Laravel Backend

### 6.3 Infrastructure

#### Cloud Provider
- **AWS** أو **Google Cloud Platform** أو **Azure**

#### Services Setup
```
- Web Server:
  - Nginx / Apache (مع PHP-FPM)
  - Laravel Horizon (للمراقبة والـ Queues)
  - Laravel Telescope (للـ Debugging في Development)

- Database:
  - MySQL/MariaDB (Primary Database)
  - phpMyAdmin (للإدارة)
  - Redis (للـ Cache والـ Sessions)

- Storage:
  - Laravel Storage (Local/S3)
  - CDN (CloudFlare/CloudFront) للصور الثابتة

- Deployment:
  - Laravel Forge / Vapor (للـ Deployment)
  - Docker + Docker Compose (للـ Development)
  - Traditional VPS/Shared Hosting (خيار بديل)

- Monitoring:
  - Laravel Logging
  - Laravel Telescope (Development)
  - Laravel Horizon (Queue Monitoring)

- CI/CD:
  - GitHub Actions / GitLab CI
  - Laravel Envoyer (للـ Zero-downtime Deployment)
```

### 6.4 Third-Party Services

#### Authentication & Security
- **JWT** للـ Tokens
- **bcrypt** لتشفير كلمات المرور
- **Twilio** أو **AWS SNS** لرسائل OTP
- **SendGrid** أو **AWS SES** للبريد الإلكتروني

#### Payment
- **Stripe** أو **PayPal** أو **Paymob** (المحلي في مصر)
- **Apple Pay** و **Google Pay** (للموبايل)

#### Push Notifications
- **Firebase Cloud Messaging (FCM)**
- **AWS SNS**

#### Image Processing & AI
- **TensorFlow** / **PyTorch** لمعالجة المقاسات
- **OpenCV** لمعالجة الصور
- **AWS Rekognition** أو **Google Vision API** (كخيار بديل)

---

## 7. الأمان {#الأمان}

### 7.1 Authentication & Authorization

#### JWT Tokens
- **Access Token**: صلاحية قصيرة (15 دقيقة - 1 ساعة)
- **Refresh Token**: صلاحية أطول (7-30 يوم)
- **Token Rotation**: تحديث Refresh Token مع كل استخدام

#### Password Security
- تشفير كلمات المرور بـ **bcrypt** (cost factor: 12)
- متطلبات كلمة مرور قوية:
  - 8 أحرف على الأقل
  - حرف كبير، حرف صغير، رقم، رمز خاص

#### OTP Security
- كود OTP صالح لمدة 5 دقائق فقط
- حد أقصى 3 محاولات
- Rate Limiting: 3 طلبات OTP لكل رقم في الساعة

### 7.2 API Security

#### HTTPS Only
- جميع الاتصالات عبر HTTPS
- TLS 1.3

#### Rate Limiting
- **API Gateway Level**: 
  - 100 request/minute لكل IP
  - 1000 request/hour لكل IP
- **Endpoint Level**:
  - 10 requests/minute لـ /auth/login
  - 5 requests/hour لـ /auth/send-otp

#### Input Validation
- **Sanitization**: تنظيف جميع المدخلات
- **Validation**: Laravel Form Requests و Validation Rules
- **SQL Injection Protection**: Laravel Eloquent ORM (Prepared Statements تلقائياً)
- **XSS Protection**: Laravel Blade Escaping و sanitize()

#### CORS
- تحديد Origins المسموحة فقط
- لا تسمح بـ `*` في Production

### 7.3 Data Security

#### Encryption at Rest
- تشفير قاعدة البيانات
- تشفير الملفات في S3

#### Encryption in Transit
- TLS للاتصالات
- VPN للاتصال بين الخدمات الداخلية

#### PII Protection
- تشفير البيانات الحساسة (أرقام الهواتف، البريد الإلكتروني)
- GDPR Compliance (إذا لزم الأمر)

### 7.4 Security Best Practices

#### Secrets Management
- **AWS Secrets Manager** أو **HashiCorp Vault**
- لا تخزن Secrets في الكود
- استخدام Environment Variables

#### Logging & Monitoring
- تسجيل محاولات تسجيل الدخول الفاشلة
- تنبيهات للأنشطة المشبوهة
- Audit Logs لجميع العمليات الحساسة

#### Regular Security Audits
- فحوصات أمنية دورية
- تحديثات الأمان
- Penetration Testing

---

## 8. القابلية للتوسع {#القابلية-للتوسع}

### 8.1 Horizontal Scaling

#### Load Balancing
- **Application Load Balancer (ALB)** في AWS
- Round-robin / Least connections
- Health checks

#### Database Scaling
- **Read Replicas**: لزيادة أداء القراءة
- **Connection Pooling**: PgBouncer
- **Sharding**: إذا لزم الأمر لاحقاً

#### Caching Strategy
- **Redis Cache**:
  - Cache المنتجات الشائعة
  - Cache جلسات المستخدمين
  - Cache نتائج البحث
- **CDN**: CloudFront لخدمة الصور والملفات الثابتة

### 8.2 Performance Optimization

#### Database Optimization
- **Indexing**: فهارس على الحقول المستخدمة في البحث
- **Query Optimization**: تحليل الاستعلامات البطيئة
- **Partitioning**: تقسيم الجداول الكبيرة (مثل orders)

#### API Optimization
- **Pagination**: لجميع قوائم البيانات
- **Field Selection**: السماح للمستخدم باختيار الحقول المطلوبة
- **Compression**: Gzip/Brotli للاستجابات

#### Image Optimization
- **Resizing**: تغيير حجم الصور حسب الحاجة
- **Format Optimization**: WebP للأجهزة المدعومة
- **Lazy Loading**: تحميل الصور عند الحاجة

### 8.3 Scalability Metrics

#### Target Capacity
- **Users**: 10,000+ مستخدم متزامن
- **Requests**: 1,000+ request/second
- **Database**: 100,000+ منتج
- **Storage**: 1TB+ للصور

#### Monitoring Metrics
- **Response Time**: < 200ms للـ p95
- **Error Rate**: < 0.1%
- **Availability**: 99.9% uptime
- **Database Connections**: مراقبة عدد الاتصالات

### 8.4 Disaster Recovery

#### Backup Strategy
- **Database Backups**: يومياً (Full) + كل ساعة (Incremental)
- **File Backups**: نسخ احتياطية لـ S3
- **Retention**: 30 يوم

#### High Availability
- **Multi-AZ Deployment**: نشر في مناطق متعددة
- **Auto-scaling**: زيادة/تقليل الموارد تلقائياً
- **Failover**: تحويل تلقائي عند الفشل

---

## 9. خطة التنفيذ (Implementation Roadmap)

### المرحلة 1: الأساسيات (Foundation) - 4-6 أسابيع
- [ ] إعداد Infrastructure الأساسي
- [ ] تطوير خدمة المصادقة (Auth Service)
- [ ] تطوير قاعدة البيانات الأساسية
- [ ] تطوير API Gateway
- [ ] تطوير واجهات الموبايل الأساسية (iOS/Android)

### المرحلة 2: المنتجات والطلبات (Core Features) - 6-8 أسابيع
- [ ] تطوير خدمة المنتجات (Product Service)
- [ ] تطوير خدمة عربة التسوق
- [ ] تطوير خدمة الطلبات (Order Service)
- [ ] تطوير صفحات المنتجات في الموبايل
- [ ] تطوير نظام الدفع

### المرحلة 3: المواعيد والموقع (Appointments & Location) - 4-6 أسابيع
- [ ] تطوير خدمة المواعيد (Appointment Service)
- [ ] تطوير خدمة الموقع (Location Service)
- [ ] تطوير التحقق من نطاق الخدمة
- [ ] تطوير واجهات حجز المواعيد في الموبايل

### المرحلة 4: المقاسات والأقمشة (Measurements & Fabrics) - 6-8 أسابيع
- [ ] تطوير خدمة المقاسات (Measurement Service)
- [ ] تطوير AI/ML لتحليل الصور
- [ ] تطوير خدمة الأقمشة (Fabric Service)
- [ ] تطوير واجهات أخذ المقاسات في الموبايل
- [ ] تطوير واجهات اختيار الأقمشة

### المرحلة 5: الميزات الإضافية (Additional Features) - 4-6 أسابيع
- [ ] تطوير نظام التقييمات والمراجعات
- [ ] تطوير نظام الإشعارات
- [ ] تطوير نظام المفضلة
- [ ] تحسينات الأداء والتحسين

### المرحلة 6: الاختبار والنشر (Testing & Deployment) - 2-4 أسابيع
- [ ] اختبار شامل (Unit, Integration, E2E)
- [ ] اختبار الأداء والتحميل
- [ ] اختبار الأمان
- [ ] نشر Production
- [ ] Monitoring والإشراف

---

## 10. الملاحق (Appendix)

### 10.1 Glossary
- **درزة (Darza)**: اسم التطبيق (خياطة/تطريز)
- **مشنا مميزة**: المشتريات المميزة/الموصى بها
- **الوقفة**: نوع القماش (خفيف، متوسط، ثقيل)
- **مندوب**: الممثل/الموظف الذي يزور العميل

### 10.2 API Response Standards

#### Success Response
```json
{
  "success": true,
  "data": { /* response data */ },
  "message": "Optional message",
  "meta": {
    "timestamp": "2024-12-23T10:00:00Z",
    "request_id": "uuid"
  }
}
```

#### Error Response
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": { /* optional additional details */ }
  },
  "meta": {
    "timestamp": "2024-12-23T10:00:00Z",
    "request_id": "uuid"
  }
}
```

### 10.3 Error Codes
- `AUTH_001`: Invalid credentials
- `AUTH_002`: Token expired
- `AUTH_003`: Phone not verified
- `VALIDATION_001`: Invalid input data
- `NOT_FOUND_001`: Resource not found
- `PERMISSION_001`: Insufficient permissions
- `PAYMENT_001`: Payment failed
- `APPOINTMENT_001`: Slot not available
- `LOCATION_001`: Outside service area

---

## خاتمة

هذا التصميم يوفر أساساً متيناً لتطوير نظام درزة بشكل احترافي وقابل للتوسع. يجب تحديث التصميم حسب التغييرات في المتطلبات أثناء التطوير.

**ملاحظات مهمة**:
- هذا تصميم أولي ويمكن تعديله حسب الاحتياجات الفعلية
- يفضل البدء بـ MVP (Minimum Viable Product) ثم التوسع
- التركيز على الأمان والأداء من البداية
- الاختبار المستمر مهم جداً

---

**تاريخ الإنشاء**: 2024-12-23  
**الإصدار**: 1.0  
**الحالة**: Draft

