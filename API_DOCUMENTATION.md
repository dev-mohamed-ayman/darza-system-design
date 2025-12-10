# واجهات برمجة التطبيقات (API Documentation)
## Darza Application - Complete API Reference

---

## 📋 جدول المحتويات

1. [Base URL & Authentication](#base-url--authentication)
2. [Authentication APIs](#authentication-apis)
3. [Product APIs](#product-apis)
4. [Category APIs](#category-apis)
5. [Fabric APIs](#fabric-apis)
6. [Cart APIs](#cart-apis)
7. [Order APIs](#order-apis)
8. [Appointment APIs](#appointment-apis)
9. [Measurement APIs](#measurement-apis)
10. [Location APIs](#location-apis)
11. [Review APIs](#review-apis)
12. [User APIs](#user-apis)
13. [Error Handling](#error-handling)

---

## Base URL & Authentication {#base-url--authentication}

### Base URL
```
Production: https://api.darza.com/api/v1
Staging: https://api-staging.darza.com/api/v1
Development: http://localhost:3000/api/v1
```

### Authentication
Most endpoints require authentication via JWT token.

**Header:**
```
Authorization: Bearer {access_token}
```

**Token Refresh:**
When the access token expires, use the refresh token to get a new access token.

---

## Authentication APIs {#authentication-apis}

### 1. Register New User

**Endpoint:** `POST /auth/register`

**Request Body:**
```json
{
  "phone_number": "+201234567890",
  "email": "user@example.com",
  "password": "SecurePass123!",
  "verification_code": "123456"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "username": "user_12345",
      "phone_number": "+201234567890",
      "email": "user@example.com",
      "phone_verified": true,
      "email_verified": false,
      "created_at": "2024-12-23T10:00:00Z"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 3600
  }
}
```

**Error Responses:**
- `400`: Invalid input data
- `409`: Phone number or email already exists
- `422`: Invalid verification code

---

### 2. Send OTP

**Endpoint:** `POST /auth/send-otp`

**Request Body:**
```json
{
  "phone_number": "+201234567890",
  "purpose": "register" // "register", "login", "reset_password"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "data": {
    "expires_in": 300,
    "retry_after": 60
  }
}
```

---

### 3. Login

**Endpoint:** `POST /auth/login`

**Request Body (Username/Password):**
```json
{
  "login_type": "username",
  "username": "user_12345",
  "password": "SecurePass123!"
}
```

**Request Body (Phone):**
```json
{
  "login_type": "phone",
  "phone_number": "+201234567890",
  "verification_code": "123456"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user": { /* user object */ },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 3600
  }
}
```

---

### 4. Refresh Token

**Endpoint:** `POST /auth/refresh`

**Request Body:**
```json
{
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "token": "new_access_token",
    "refresh_token": "new_refresh_token",
    "expires_in": 3600
  }
}
```

---

### 5. Logout

**Endpoint:** `POST /auth/logout`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

---

## Product APIs {#product-apis}

### 1. Get Products List

**Endpoint:** `GET /products`

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20, max: 100)
- `category_id` (uuid, optional)
- `search` (string, optional)
- `min_price` (decimal, optional)
- `max_price` (decimal, optional)
- `sort_by` (string, default: "created_at") - Options: "price", "rating", "popularity", "created_at"
- `order` (string, default: "desc") - Options: "asc", "desc"
- `is_featured` (boolean, optional)
- `is_bestseller` (boolean, optional)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "products": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "name_ar": "توب موديل",
        "name_en": "Top Model",
        "base_price": 299.99,
        "discount_price": 249.99,
        "note_above_price": "عرض خاص",
        "note_font_color": "#FF0000",
        "note_background_color": "#FFFF00",
        "primary_image": "https://cdn.darza.com/images/product-1.jpg",
        "average_rating": 4.5,
        "total_reviews": 120,
        "is_featured": true,
        "is_recommended": false,
        "is_bestseller": true,
        "category": {
          "id": "uuid",
          "name_ar": "ملابس رجالية",
          "slug": "men-clothing"
        }
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 150,
      "total_pages": 8,
      "has_next": true,
      "has_prev": false
    }
  }
}
```

---

### 2. Get Product Details

**Endpoint:** `GET /products/:id`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "product": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "name_ar": "توب موديل",
      "name_en": "Top Model",
      "description_ar": "وصف مفصل للمنتج باللغة العربية...",
      "description_en": "Detailed product description in English...",
      "base_price": 299.99,
      "discount_price": 249.99,
      "note_above_price": "عرض خاص",
      "note_font_color": "#FF0000",
      "note_background_color": "#FFFF00",
      "images": [
        {
          "id": "uuid",
          "url": "https://cdn.darza.com/images/product-1-1.jpg",
          "is_primary": true,
          "display_order": 0
        },
        {
          "id": "uuid",
          "url": "https://cdn.darza.com/images/product-1-2.jpg",
          "is_primary": false,
          "display_order": 1
        }
      ],
      "sizes": ["S", "M", "L", "XL", "XXL"],
      "colors": ["أحمر", "أزرق", "أسود", "أبيض"],
      "average_rating": 4.5,
      "total_reviews": 120,
      "has_size_chart": true,
      "size_chart_url": "https://cdn.darza.com/charts/product-1-chart.jpg",
      "category": {
        "id": "uuid",
        "name_ar": "ملابس رجالية",
        "slug": "men-clothing"
      },
      "store": {
        "id": "uuid",
        "name_ar": "متجر درزة",
        "logo_url": "https://..."
      },
      "related_products": [ /* array of product objects */ ],
      "similar_products": [ /* array of product objects */ ]
    }
  }
}
```

---

### 3. Search Products

**Endpoint:** `GET /products/search`

**Query Parameters:**
- `q` (string, required) - Search query
- `page` (integer, default: 1)
- `limit` (integer, default: 20)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "products": [ /* array of products */ ],
    "pagination": { /* pagination object */ },
    "search_metadata": {
      "query": "توب",
      "total_results": 45,
      "search_time_ms": 12
    }
  }
}
```

---

## Category APIs {#category-apis}

### 1. Get Categories

**Endpoint:** `GET /categories`

**Query Parameters:**
- `parent_id` (uuid, optional) - Get subcategories of a parent category

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "name_ar": "ملابس رجالية",
        "name_en": "Men's Clothing",
        "slug": "men-clothing",
        "icon_url": "https://cdn.darza.com/icons/men-clothing.png",
        "parent_id": null,
        "subcategories_count": 5,
        "products_count": 120
      }
    ]
  }
}
```

---

### 2. Get Category Details

**Endpoint:** `GET /categories/:id`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "category": {
      "id": "uuid",
      "name_ar": "ملابس رجالية",
      "name_en": "Men's Clothing",
      "slug": "men-clothing",
      "icon_url": "https://...",
      "parent": { /* parent category if exists */ },
      "subcategories": [ /* array of subcategories */ ],
      "products_count": 120
    }
  }
}
```

---

## Fabric APIs {#fabric-apis}

### 1. Get Fabrics List

**Endpoint:** `GET /fabrics`

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20)
- `stance` (string, optional) - "half_stance", "light", "medium", "heavy"
- `color` (string, optional)
- `fabric_type` (string, optional) - "cotton", "mixed", etc.
- `min_weight` (decimal, optional)
- `max_weight` (decimal, optional)
- `is_featured` (boolean, optional)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "fabrics": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "name_ar": "قطن مصري",
        "name_en": "Egyptian Cotton",
        "description_ar": "وصف القماش...",
        "fabric_type": "cotton",
        "cotton_percentage": 100.0,
        "fiber_percentage": 0.0,
        "stance": "medium",
        "weight": 180.5,
        "base_price_per_meter": 150.00,
        "discount_price_per_meter": 120.00,
        "is_featured": true,
        "is_recommended": false,
        "is_bestseller": true,
        "colors": [
          {
            "id": "uuid",
            "color_name_ar": "أبيض",
            "color_name_en": "White",
            "color_code": "#FFFFFF",
            "image_url": "https://cdn.darza.com/fabrics/cotton-white.jpg",
            "is_available": true,
            "stock_quantity": 150.5
          }
        ]
      }
    ],
    "pagination": { /* pagination object */ }
  }
}
```

---

### 2. Get Fabric Details

**Endpoint:** `GET /fabrics/:id`

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "fabric": {
      "id": "uuid",
      "name_ar": "قطن مصري",
      "description_ar": "وصف مفصل...",
      "fabric_type": "cotton",
      "cotton_percentage": 100.0,
      "stance": "medium",
      "weight": 180.5,
      "base_price_per_meter": 150.00,
      "discount_price_per_meter": 120.00,
      "colors": [ /* array of colors with details */ ]
    }
  }
}
```

---

### 3. Select Fabric

**Endpoint:** `POST /fabrics/:id/select`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "fabric_color_id": "550e8400-e29b-41d4-a716-446655440000",
  "quantity_meters": 2.5
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Fabric selected successfully",
  "data": {
    "fabric_selection_id": "uuid"
  }
}
```

---

## Cart APIs {#cart-apis}

### 1. Get Cart

**Endpoint:** `GET /cart`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "cart_items": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "product": {
          "id": "uuid",
          "name_ar": "توب موديل",
          "primary_image": "https://..."
        },
        "fabric": {
          "id": "uuid",
          "name_ar": "قطن مصري",
          "stance": "medium"
        },
        "fabric_color": {
          "id": "uuid",
          "color_name_ar": "أبيض",
          "color_code": "#FFFFFF"
        },
        "measurement_id": "uuid",
        "size": "M",
        "quantity": 1,
        "unit_price": 299.99,
        "total_price": 299.99,
        "customization_notes": "ملاحظات التخصيص"
      }
    ],
    "summary": {
      "items_count": 2,
      "subtotal": 599.98,
      "delivery_fee": 25.00,
      "total": 624.98
    }
  }
}
```

---

### 2. Add to Cart

**Endpoint:** `POST /cart/add`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "product_id": "550e8400-e29b-41d4-a716-446655440000",
  "fabric_id": "uuid",
  "fabric_color_id": "uuid",
  "measurement_id": "uuid",
  "size": "M",
  "quantity": 1,
  "customization_notes": "ملاحظات التخصيص"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Item added to cart successfully",
  "data": {
    "cart_item": { /* cart item object */ }
  }
}
```

---

### 3. Update Cart Item

**Endpoint:** `PATCH /cart/items/:id`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "quantity": 2,
  "customization_notes": "Updated notes"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Cart item updated successfully",
  "data": {
    "cart_item": { /* updated cart item */ }
  }
}
```

---

### 4. Remove from Cart

**Endpoint:** `DELETE /cart/items/:id`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Item removed from cart"
}
```

---

## Order APIs {#order-apis}

### 1. Create Order

**Endpoint:** `POST /orders/create`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "delivery_address_id": "550e8400-e29b-41d4-a716-446655440000",
  "appointment_id": "uuid",
  "payment_method": "credit_card",
  "notes": "ملاحظات الطلب"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Order created successfully",
  "data": {
    "order": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "order_number": "ORD-2024-000123",
      "status": "pending",
      "subtotal": 599.98,
      "delivery_fee": 25.00,
      "visit_fee": 50.00,
      "discount_amount": 0.00,
      "total_amount": 674.98,
      "payment_status": "unpaid",
      "payment_method": "credit_card",
      "estimated_delivery_date": "2025-01-10",
      "items": [ /* array of order items */ ],
      "delivery_address": { /* address object */ },
      "created_at": "2024-12-23T10:00:00Z"
    },
    "payment_url": "/api/v1/payments/process?order_id=uuid"
  }
}
```

---

### 2. Get User Orders

**Endpoint:** `GET /orders`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20)
- `status` (string, optional) - Filter by order status

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "orders": [ /* array of order objects */ ],
    "pagination": { /* pagination object */ }
  }
}
```

---

### 3. Get Order Details

**Endpoint:** `GET /orders/:id`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "order": {
      "id": "uuid",
      "order_number": "ORD-2024-000123",
      "status": "in_progress",
      "items": [ /* detailed order items */ ],
      "delivery_address": { /* address object */ },
      "appointment": { /* appointment object if exists */ },
      "payment_info": { /* payment details */ },
      "timeline": [
        {
          "status": "pending",
          "timestamp": "2024-12-23T10:00:00Z"
        },
        {
          "status": "confirmed",
          "timestamp": "2024-12-23T10:05:00Z"
        }
      ]
    }
  }
}
```

---

## Appointment APIs {#appointment-apis}

### 1. Get Available Time Slots

**Endpoint:** `GET /appointments/available-slots`

**Query Parameters:**
- `store_id` (uuid, required)
- `date` (string, YYYY-MM-DD, required)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "date": "2024-12-25",
    "store_id": "550e8400-e29b-41d4-a716-446655440000",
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

---

### 2. Create Appointment

**Endpoint:** `POST /appointments`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "appointment_type": "measurement",
  "store_id": "550e8400-e29b-41d4-a716-446655440000",
  "scheduled_date": "2024-12-25",
  "scheduled_time": "14:00",
  "address_id": "uuid",
  "notes": "ملاحظات إضافية"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Appointment booked successfully",
  "data": {
    "appointment": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "appointment_type": "measurement",
      "scheduled_date": "2024-12-25",
      "scheduled_time": "14:00",
      "status": "pending",
      "visit_fee": 50.00,
      "visit_fee_note": "المبلغ مسترجع من قيمة الطلب",
      "address": { /* address object */ },
      "store": { /* store object */ }
    },
    "payment_required": true,
    "payment_url": "/api/v1/payments/appointment-fee?appointment_id=uuid"
  }
}
```

---

### 3. Get User Appointments

**Endpoint:** `GET /appointments`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20)
- `status` (string, optional)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "appointments": [ /* array of appointment objects */ ],
    "pagination": { /* pagination object */ }
  }
}
```

---

### 4. Cancel Appointment

**Endpoint:** `POST /appointments/:id/cancel`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "reason": "سبب الإلغاء"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Appointment cancelled successfully",
  "data": {
    "refund_eligible": true,
    "refund_amount": 50.00
  }
}
```

---

## Measurement APIs {#measurement-apis}

### 1. Create Measurement (Camera)

**Endpoint:** `POST /measurements/camera`

**Headers:**
```
Authorization: Bearer {access_token}
Content-Type: multipart/form-data
```

**Request Body (Form Data):**
- `front_image` (file, required)
- `side_image` (file, required)
- `garment_type` (string, required) - "top", "dress", etc.
- `notes` (string, optional)

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Measurement recorded successfully",
  "data": {
    "measurement_id": "550e8400-e29b-41d4-a716-446655440000",
    "measurements": {
      "chest_width": 45.5,
      "shoulder_width": 42.0,
      "sleeve_length": 60.0,
      "shirt_length": 72.0,
      "waist": 38.0
    },
    "unit": "cm",
    "confidence_score": 0.95,
    "front_image_url": "https://cdn.darza.com/measurements/front-uuid.jpg",
    "side_image_url": "https://cdn.darza.com/measurements/side-uuid.jpg"
  }
}
```

---

### 2. Create Measurement (Manual)

**Endpoint:** `POST /measurements/manual`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "garment_type": "top",
  "measurements": {
    "chest_width": 45.5,
    "shoulder_width": 42.0,
    "sleeve_length": 60.0,
    "shirt_length": 72.0,
    "waist": 38.0
  },
  "unit": "cm",
  "notes": "ملاحظات إضافية"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Measurement recorded successfully",
  "data": {
    "measurement_id": "550e8400-e29b-41d4-a716-446655440000",
    "measurements": { /* same as input */ }
  }
}
```

---

### 3. Get User Measurements

**Endpoint:** `GET /measurements`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Query Parameters:**
- `garment_type` (string, optional)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "measurements": [
      {
        "id": "uuid",
        "measurement_type": "camera",
        "garment_type": "top",
        "measurements": { /* measurements object */ },
        "unit": "cm",
        "created_at": "2024-12-23T10:00:00Z"
      }
    ]
  }
}
```

---

## Location APIs {#location-apis}

### 1. Check Service Area

**Endpoint:** `POST /location/check-service-area`

**Request Body:**
```json
{
  "store_id": "550e8400-e29b-41d4-a716-446655440000",
  "latitude": 30.0444,
  "longitude": 31.2357,
  "address_line1": "123 Main Street",
  "city": "Cairo"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "is_within_service_area": true,
    "distance_km": 5.2,
    "service_radius_km": 10.0,
    "visit_fee": 50.00,
    "visit_fee_note": "المبلغ مسترجع من قيمة الطلب",
    "estimated_delivery_time": "3-5 days"
  }
}
```

**Response (200 OK - Outside Area):**
```json
{
  "success": false,
  "error": {
    "code": "LOCATION_001",
    "message": "العنوان المحدد خارج نطاق تغطية الخدمة",
    "data": {
      "is_within_service_area": false,
      "distance_km": 15.5,
      "service_radius_km": 10.0
    }
  }
}
```

---

### 2. Save User Address

**Endpoint:** `POST /location/addresses`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "address_line1": "123 Main Street",
  "address_line2": "Apt 4B",
  "city": "Cairo",
  "state": "Cairo",
  "postal_code": "11511",
  "latitude": 30.0444,
  "longitude": 31.2357,
  "is_default": true
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Address saved successfully",
  "data": {
    "address": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "address_line1": "123 Main Street",
      "city": "Cairo",
      "latitude": 30.0444,
      "longitude": 31.2357,
      "is_default": true
    }
  }
}
```

---

## Review APIs {#review-apis}

### 1. Get Product Reviews

**Endpoint:** `GET /products/:id/reviews`

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20)
- `rating` (integer, optional) - Filter by rating (1-5)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "reviews": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "user": {
          "id": "uuid",
          "username": "user_123",
          "avatar_url": "https://..."
        },
        "rating": 5,
        "comment": "منتج رائع وجودة عالية",
        "images": ["https://..."],
        "is_verified_purchase": true,
        "is_pinned": false,
        "helpful_count": 12,
        "created_at": "2024-12-20T10:00:00Z"
      }
    ],
    "pagination": { /* pagination object */ },
    "summary": {
      "average_rating": 4.5,
      "total_reviews": 120,
      "rating_distribution": {
        "5": 60,
        "4": 40,
        "3": 15,
        "2": 3,
        "1": 2
      }
    }
  }
}
```

---

### 2. Create Review

**Endpoint:** `POST /products/:id/reviews`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "order_id": "550e8400-e29b-41d4-a716-446655440000",
  "rating": 5,
  "comment": "منتج رائع وجودة عالية",
  "images": ["https://cdn.darza.com/reviews/image1.jpg"]
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Review submitted successfully",
  "data": {
    "review": { /* review object */ }
  }
}
```

---

## User APIs {#user-apis}

### 1. Get User Profile

**Endpoint:** `GET /users/profile`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "username": "user_12345",
      "email": "user@example.com",
      "phone_number": "+201234567890",
      "email_verified": true,
      "phone_verified": true,
      "avatar_url": "https://...",
      "created_at": "2024-11-01T10:00:00Z"
    },
    "statistics": {
      "total_orders": 15,
      "pending_orders": 2,
      "completed_orders": 13,
      "total_spent": 8500.50
    }
  }
}
```

---

### 2. Update Profile

**Endpoint:** `PATCH /users/profile`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "email": "newemail@example.com",
  "avatar_url": "https://..."
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Profile updated successfully",
  "data": {
    "user": { /* updated user object */ }
  }
}
```

---

### 3. Get Favorites

**Endpoint:** `GET /users/favorites`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Query Parameters:**
- `page` (integer, default: 1)
- `limit` (integer, default: 20)

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "favorites": [
      {
        "id": "uuid",
        "product": { /* product object */ },
        "added_at": "2024-12-20T10:00:00Z"
      }
    ],
    "pagination": { /* pagination object */ }
  }
}
```

---

### 4. Add to Favorites

**Endpoint:** `POST /users/favorites`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Request Body:**
```json
{
  "product_id": "550e8400-e29b-41d4-a716-446655440000"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Product added to favorites"
}
```

---

### 5. Remove from Favorites

**Endpoint:** `DELETE /users/favorites/:product_id`

**Headers:**
```
Authorization: Bearer {access_token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Product removed from favorites"
}
```

---

## Error Handling {#error-handling}

### Error Response Format

```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": {
      "field": "Additional error details"
    }
  },
  "meta": {
    "timestamp": "2024-12-23T10:00:00Z",
    "request_id": "550e8400-e29b-41d4-a716-446655440000"
  }
}
```

### HTTP Status Codes

- `200 OK`: Request succeeded
- `201 Created`: Resource created successfully
- `400 Bad Request`: Invalid request data
- `401 Unauthorized`: Authentication required or invalid token
- `403 Forbidden`: Insufficient permissions
- `404 Not Found`: Resource not found
- `409 Conflict`: Resource already exists (e.g., duplicate phone number)
- `422 Unprocessable Entity`: Validation error
- `429 Too Many Requests`: Rate limit exceeded
- `500 Internal Server Error`: Server error

### Error Codes

#### Authentication (AUTH_*)
- `AUTH_001`: Invalid credentials
- `AUTH_002`: Token expired
- `AUTH_003`: Phone not verified
- `AUTH_004`: Email not verified
- `AUTH_005`: Invalid refresh token

#### Validation (VALIDATION_*)
- `VALIDATION_001`: Invalid input data
- `VALIDATION_002`: Missing required field
- `VALIDATION_003`: Invalid format

#### Not Found (NOT_FOUND_*)
- `NOT_FOUND_001`: Resource not found
- `NOT_FOUND_002`: Product not found
- `NOT_FOUND_003`: User not found

#### Permission (PERMISSION_*)
- `PERMISSION_001`: Insufficient permissions
- `PERMISSION_002`: Access denied

#### Payment (PAYMENT_*)
- `PAYMENT_001`: Payment failed
- `PAYMENT_002`: Payment method not supported
- `PAYMENT_003`: Insufficient funds

#### Appointment (APPOINTMENT_*)
- `APPOINTMENT_001`: Slot not available
- `APPOINTMENT_002`: Appointment not found
- `APPOINTMENT_003`: Cannot cancel appointment

#### Location (LOCATION_*)
- `LOCATION_001`: Outside service area
- `LOCATION_002`: Invalid coordinates

---

## Rate Limiting

### Limits
- **General API**: 100 requests/minute per IP
- **Authentication endpoints**: 10 requests/minute per IP
- **OTP endpoints**: 5 requests/hour per phone number
- **Authenticated users**: 1000 requests/hour per user

### Rate Limit Headers
```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 95
X-RateLimit-Reset: 1609459200
```

---

**تاريخ الإنشاء**: 2024-12-23  
**الإصدار**: 1.0

