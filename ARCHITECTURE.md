# معمارية النظام - Architecture Documentation
## Darza Application - Detailed Architecture Guide

---

## 📐 نظرة عامة على المعمارية

نظام **درزة (Darza)** مبني على معمارية **Modular Monolith** باستخدام Laravel لضمان:
- قابلية التوسع (Scalability)
- المرونة (Flexibility)
- الصيانة السهلة (Maintainability)
- البساطة في التطوير والنشر

---

## 🏗️ المعمارية العامة

```
┌─────────────────────────────────────────────────────────────────┐
│                        Client Layer                              │
├──────────────────────────┬──────────────────────────────────────┤
│   Flutter Mobile App     │    Web App (Inertia.js + Vue.js)     │
│   (iOS & Android)        │    (Admin Panel / Website)           │
└──────────────────────────┴──────────────────────────────────────┘
                            │
                            │ HTTPS / REST API
                            │
┌───────────────────────────▼──────────────────────────────────────┐
│                    Laravel Application                           │
│                   (Modular Monolith)                             │
├──────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │   Auth      │  │  Product    │  │ Appointment │            │
│  │   Module    │  │   Module    │  │   Module    │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
│                                                                  │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │ Measurement │  │  Location   │  │   Fabric    │            │
│  │   Module    │  │   Module    │  │   Module    │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
│                                                                  │
│  ┌─────────────┐  ┌─────────────┐                              │
│  │  Payment    │  │ Notification│                              │
│  │   Module    │  │   Module    │                              │
│  └─────────────┘  └─────────────┘                              │
│                                                                  │
│  • API Routes (RESTful)                                         │
│  • Inertia.js Routes (Web)                                      │
│  • Laravel Queue (Background Jobs)                              │
│  • Laravel Events & Listeners                                   │
└───────────────────────────┬──────────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────────┐
│                      Data Layer                                  │
├──────────────┬──────────────┬────────────────────────────────────┤
│              │              │                                     │
│    MySQL     │    Redis     │   File Storage / S3                │
│ (Primary DB) │   (Cache)    │  (Media Files)                     │
│              │              │                                     │
│  phpMyAdmin  │   (Sessions) │                                     │
│  (Admin UI)  │   (Queues)   │                                     │
│              │              │                                     │
└──────────────┴──────────────┴────────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────────┐
│                  External Services                               │
├──────────────┬──────────────┬──────────────┬────────────────────┤
│              │              │              │                     │
│   Twilio     │   Stripe     │     FCM      │   SendGrid         │
│   (SMS/OTP)  │  (Payment)   │  (Push Notif)│  (Email)           │
│              │              │              │                     │
└──────────────┴──────────────┴──────────────┴────────────────────┘
```

---

## 🔧 تفاصيل الخدمات (Services Details)

### 1. Authentication Module

#### المسؤوليات
- إدارة تسجيل الدخول والتسجيل
- التحقق من رقم الهاتف (OTP)
- التحقق من البريد الإلكتروني
- إدارة JWT Tokens (Laravel Sanctum أو JWT)
- إدارة الجلسات

#### التقنيات
- **Framework**: Laravel 10/11
- **Authentication**: Laravel Sanctum (API Tokens) أو Laravel Passport (OAuth2/JWT)
- **Database**: MySQL (users table)
- **Cache**: Redis (للتأكيدات والجلسات)
- **External Services**: Twilio (SMS), Laravel Mail (SendGrid/SMTP)

#### Laravel Routes
```php
// routes/api.php
POST   /api/auth/register
POST   /api/auth/login
POST   /api/auth/send-otp
POST   /api/auth/verify-otp
POST   /api/auth/refresh
POST   /api/auth/logout
```

#### Data Flow
```
User Request → Laravel Route → Auth Controller → MySQL/Redis
                                      ↓
                              Laravel Queue Job
                                      ↓
                              Twilio/SendGrid (if needed)
                                      ↓
                              Response with Sanctum Token
```

---

### 2. Product Module

#### المسؤوليات
- إدارة المنتجات (CRUD)
- البحث والفلترة
- إدارة الفئات
- إدارة المفضلة
- التقييمات والمراجعات

#### التقنيات
- **Framework**: Laravel 10/11
- **ORM**: Laravel Eloquent
- **Database**: MySQL (products, categories, reviews, favorites)
- **Search**: Laravel Scout (يمكن ربطه بـ Algolia/Meilisearch) أو MySQL Full-Text Search
- **Cache**: Redis (للمنتجات الشائعة) - Laravel Cache

#### Laravel Routes
```php
// routes/api.php
GET    /api/products
GET    /api/products/{id}
GET    /api/products/search
GET    /api/categories
GET    /api/categories/{id}
GET    /api/products/{id}/reviews
POST   /api/products/{id}/reviews
GET    /api/users/favorites
POST   /api/users/favorites
DELETE /api/users/favorites/{id}
```

#### Data Flow
```
User Request → Laravel Route → Product Controller
                                      ↓
                              Eloquent Query Builder
                                      ↓
                              MySQL (data) + Redis Cache
                                      ↓
                              Laravel Resource (Transform)
                                      ↓
                              Response (JSON)
```

---

### 3. Appointment Module

#### المسؤوليات
- حجز المواعيد
- إدارة تقويم المواعيد
- إشعارات المواعيد
- تأكيد المواعيد

#### التقنيات
- **Framework**: Laravel 10/11
- **Database**: MySQL (appointments table)
- **Queue**: Laravel Queue (Redis driver) للخلفيات
- **Scheduler**: Laravel Task Scheduler (Cron)
- **Events**: Laravel Events & Listeners

#### Laravel Routes
```php
// routes/api.php
GET    /api/appointments
GET    /api/appointments/available-slots
POST   /api/appointments
GET    /api/appointments/{id}
PATCH  /api/appointments/{id}
POST   /api/appointments/{id}/cancel
```

#### Data Flow
```
User Request → Laravel Route → Appointment Controller → MySQL
                                      ↓
                              Laravel Queue Job (dispatch)
                                      ↓
                              Laravel Event (AppointmentCreated)
                                      ↓
                              Notification Listener (send reminders)
```

---

### 4. Measurement Module

#### المسؤوليات
- معالجة الصور من الكاميرا
- تحليل المقاسات باستخدام ML/AI (يمكن أن يكون API خارجي)
- إدارة المقاسات اليدوية
- ربط المقاسات بالطلبات

#### التقنيات
- **Framework**: Laravel 10/11
- **Image Processing**: Intervention Image أو Laravel Storage
- **ML Integration**: يمكن استدعاء Python API خارجي أو استخدام PHP ML Libraries
- **Database**: MySQL (measurements table)
- **Storage**: Laravel Storage (Local/S3) للصور
- **Queue**: Laravel Queue لمعالجة الصور في الخلفية

#### Laravel Routes
```php
// routes/api.php
POST   /api/measurements/camera
POST   /api/measurements/manual
GET    /api/measurements
GET    /api/measurements/{id}
PATCH  /api/measurements/{id}
```

#### Data Flow
```
User Upload Images → Laravel Route → Measurement Controller
                                             ↓
                                    Laravel Storage (store images)
                                             ↓
                                    Laravel Queue Job (process images)
                                             ↓
                                    External ML API (if needed)
                                    OR Laravel-based processing
                                             ↓
                                    MySQL (save measurements)
                                             ↓
                                    Response with Measurements
```

#### ML Integration Options
```
Option 1: External Python API
Laravel → HTTP Request → Python FastAPI → TensorFlow/PyTorch → Response

Option 2: PHP ML Libraries
Laravel → PHP-ML / RubixML → Process → Response
```

---

### 5. Location Module

#### المسؤوليات
- التحقق من نطاق الخدمة
- إدارة العناوين
- حساب المسافات
- Geofencing

#### التقنيات
- **Framework**: Laravel 10/11
- **Database**: MySQL (يمكن استخدام MySQL Spatial Data Types أو JSON لحفظ الإحداثيات)
- **Geospatial**: يمكن استخدام Laravel package مثل `mstaack/laravel-postgis` أو حساب المسافات باستخدام Haversine formula
- **Cache**: Redis (للمسافات المحسوبة)

#### Laravel Routes
```php
// routes/api.php
POST   /api/location/check-service-area
GET    /api/location/addresses
POST   /api/location/addresses
PATCH  /api/location/addresses/{id}
DELETE /api/location/addresses/{id}
```

#### Data Flow
```
User Request (coordinates) → Laravel Route → Location Controller
                                                   ↓
                                          Eloquent Query
                                                   ↓
                                          Calculate Distance (Haversine)
                                          OR MySQL Spatial Functions
                                                   ↓
                                          Check if within radius
                                                   ↓
                                          Redis Cache (if applicable)
                                                   ↓
                                          Response
```

#### MySQL Distance Calculation Example
```sql
-- Haversine formula for distance calculation
SELECT 
    id,
    (6371 * acos(
        cos(radians(:latitude)) * 
        cos(radians(latitude)) * 
        cos(radians(longitude) - radians(:longitude)) + 
        sin(radians(:latitude)) * 
        sin(radians(latitude))
    )) AS distance_km
FROM user_addresses
HAVING distance_km <= :radius_km
ORDER BY distance_km;
```

---

### 6. Fabric Module

#### المسؤوليات
- إدارة الأقمشة
- الفلترة (الوقفة، الوزن، اللون)
- إدارة المشتنا المميزة
- أسعار الأقمشة

#### التقنيات
- **Framework**: Laravel 10/11
- **Database**: MySQL (fabrics, fabric_colors tables)
- **Cache**: Redis (للقماش الشائع) - Laravel Cache
- **Filtering**: Laravel Query Builder / Eloquent Scopes

#### Laravel Routes
```php
// routes/api.php
GET    /api/fabrics
GET    /api/fabrics/{id}
POST   /api/fabrics/{id}/select
GET    /api/fabrics/filters
```

#### Data Flow
```
User Request → Laravel Route → Fabric Controller
                                      ↓
                              Eloquent Query (with filters)
                                      ↓
                              MySQL + Redis Cache
                                      ↓
                              Laravel Resource
                                      ↓
                              Response
```

---

### 7. Payment Module

#### المسؤوليات
- معالجة المدفوعات
- إدارة الفواتير
- المبالغ المقتطعة/المسترجعة للزيارات
- Webhooks من Payment Gateway

#### التقنيات
- **Framework**: Laravel 10/11
- **Database**: MySQL (orders, payments tables)
- **Payment Gateway**: Laravel Cashier (Stripe) أو Laravel Payment Packages (PayPal/Paymob)
- **Queue**: Laravel Queue (للمعالجة غير المتزامنة)

#### Laravel Routes
```php
// routes/api.php
POST   /api/payments/process
POST   /api/payments/appointment-fee
GET    /api/payments/{id}
POST   /api/payments/webhook
```

#### Data Flow
```
User Payment Request → Laravel Route → Payment Controller
                                              ↓
                                    Payment Gateway Package
                                    (Stripe/PayPal/Paymob)
                                              ↓
                                    Laravel Event (PaymentProcessed)
                                              ↓
                                    Update Order Status (via Listener)
                                              ↓
                                    Notification Event (trigger)
```

---

### 8. Notification Module

#### المسؤوليات
- إشعارات Push
- إشعارات SMS
- إشعارات البريد الإلكتروني
- إدارة تفضيلات الإشعارات

#### التقنيات
- **Framework**: Laravel 10/11
- **Push Notifications**: Laravel Notification Channels (FCM)
- **SMS**: Laravel Notification Channels (Twilio/Nexmo)
- **Email**: Laravel Mail (SMTP/SendGrid/Mailgun)
- **Queue**: Laravel Queue (للمعالجة غير المتزامنة)
- **Events**: Laravel Events & Listeners

#### Laravel Routes
```php
// routes/api.php
POST   /api/notifications/send
GET    /api/notifications
GET    /api/notifications/preferences
PATCH  /api/notifications/preferences
```

#### Data Flow
```
Laravel Event → Event Listener → Notification Class
                                             ↓
                                    Laravel Queue Job
                                             ↓
                                    Process Notification
                                    (FCM/SMS/Email Channel)
                                             ↓
                                    External Service
                                    (FCM/Twilio/SendGrid)
                                             ↓
                                    Notification Delivered
```

---

## 🔄 Communication Within Laravel Application

### Internal Module Communication
- **Use Cases**: 
  - Module-to-Module calls
  - Shared services and helpers
  - Repository pattern

- **Implementation**: 
  - Laravel Service Providers
  - Dependency Injection
  - Facades and Helpers
  - Repository Pattern

### Asynchronous Communication (Laravel Queue)
- **Use Cases**:
  - Background jobs
  - Event-driven architecture
  - Notifications
  - Heavy processing tasks

- **Implementation**:
  - Laravel Queue (Redis/Database driver)
  - Laravel Events & Listeners
  - Laravel Jobs
  - Pub/Sub via Events

### Event-Driven Architecture Example
```
Order Created Event → OrderCreatedListener
                  ↓
        ┌─────────┴─────────┐
        ↓                   ↓
Payment Job         Notification Job
(process payment)   (send confirmation)
        ↓                   ↓
Update Order Status  Send Email/SMS/Push
```

---

## 📊 Database Design Strategy

### Primary Database (MySQL)
- **Use Cases**: 
  - Structured relational data
  - ACID transactions
  - Complex queries
  - Full-text search (MySQL Full-Text Indexes)

- **Tables**: Users, Products, Orders, Appointments, etc.
- **Management Tool**: phpMyAdmin (للإدارة والإدارة اليومية)

### Cache Layer (Redis)
- **Use Cases**:
  - Session storage
  - Frequently accessed data
  - Rate limiting counters
  - Queue management (Bull)

- **Data Types**:
  - Strings (sessions, tokens)
  - Hashes (user data)
  - Lists (queues)
  - Sorted Sets (leaderboards)

### Document Store (MongoDB)
- **Use Cases**:
  - Logs and analytics
  - Unstructured data
  - Event logs

### Object Storage (S3)
- **Use Cases**:
  - Images (products, measurements)
  - Videos
  - Documents

---

## 🚀 Deployment Architecture

### Traditional Deployment
```
┌─────────────────────────────────────────────────────┐
│              Laravel Application                     │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ┌───────────────────────────────────────────────┐ │
│  │         Nginx / Apache                        │ │
│  │         (Web Server + Reverse Proxy)          │ │
│  └───────────────────────────────────────────────┘ │
│                      │                              │
│  ┌───────────────────────────────────────────────┐ │
│  │         PHP-FPM                               │ │
│  │         Laravel Application                   │ │
│  │         (All Modules in one app)              │ │
│  └───────────────────────────────────────────────┘ │
│                      │                              │
│  ┌──────────┬──────────┬──────────┬──────────────┐ │
│  │  MySQL   │  Redis   │  Queue   │  Storage     │ │
│  │ (Primary)│  (Cache) │  Worker  │  (Files)     │ │
│  └──────────┴──────────┴──────────┴──────────────┘ │
│                                                      │
└─────────────────────────────────────────────────────┘
```

### Deployment Options

#### Option 1: Laravel Forge
- **Automatic Server Provisioning**
- **Zero-downtime Deployments**
- **SSL Certificate Management**
- **Queue Worker Management**
- **Database Backups**

#### Option 2: Laravel Vapor (Serverless)
- **AWS Lambda**
- **Auto-scaling**
- **Pay-per-use**
- **Built-in Queue Processing**

#### Option 3: Traditional VPS
- **Manual Setup** (Nginx + PHP-FPM)
- **Docker Compose** (للتطوير)
- **Supervisor** (للـ Queue Workers)

### Load Balancing
- **Nginx** as reverse proxy and load balancer
- **Multiple PHP-FPM Workers**
- **Database Read Replicas** (if needed)
- **Redis Cluster** (for high availability)

---

## 🔐 Security Architecture

### API Gateway Security
```
Request → API Gateway
            ├─ Authentication (JWT Validation)
            ├─ Authorization (Role-based)
            ├─ Rate Limiting
            ├─ Input Validation
            ├─ CORS
            └─ Request Logging
```

### Service-to-Service Security
- **mTLS**: Mutual TLS between services
- **Service Mesh**: Istio for automatic mTLS
- **API Keys**: For external service communication

### Data Security
- **Encryption at Rest**: Database encryption
- **Encryption in Transit**: TLS 1.3
- **Secrets Management**: AWS Secrets Manager / HashiCorp Vault

---

## 📈 Monitoring & Observability

### Logging
- **Laravel Logging**: Built-in logging system
- **Log Channels**: Single, Daily, Stack, Syslog, Errorlog
- **Laravel Telescope**: Debugging and monitoring tool (Development)
- **Laravel Horizon**: Queue monitoring dashboard
- **Log Levels**: Error, Warning, Info, Debug
- **Log Files**: `storage/logs/laravel.log`

### Application Monitoring
- **Laravel Telescope**: 
  - View all requests
  - Database queries
  - Queue jobs
  - Cache operations
  - Events & Listeners
- **Laravel Horizon**:
  - Queue job monitoring
  - Failed jobs management
  - Queue metrics

### Error Tracking
- **Sentry** (recommended) أو **Bugsnag**
- Real-time error tracking
- Performance monitoring
- Release tracking

### Health Checks
- **Custom Health Check Route**: `/api/health`
- **Database Connection**: Check MySQL connection
- **Redis Connection**: Check Redis connection
- **Queue Worker**: Monitor queue workers status

---

## 🔄 CI/CD Pipeline

### Continuous Integration
```
Code Push → GitHub Actions / GitLab CI
              ├─ Install Dependencies (Composer)
              ├─ PHPUnit Tests
              ├─ PHPStan / PHP CS Fixer (Code Quality)
              ├─ Security Scan (Laravel Security Checker)
              └─ Build Frontend Assets (npm run build)
```

### Continuous Deployment

#### Laravel Forge
```
Code Push → Forge Webhook
              ├─ Pull Latest Code
              ├─ Install Dependencies
              ├─ Run Migrations
              ├─ Build Assets
              ├─ Restart PHP-FPM
              └─ Restart Queue Workers
```

#### Laravel Envoyer (Zero-downtime)
```
Code Push → Envoyer
              ├─ Deploy to New Release Directory
              ├─ Install Dependencies
              ├─ Run Migrations
              ├─ Build Assets
              ├─ Symlink to Current
              ├─ Restart Services
              └─ Keep Previous Release (for rollback)
```

#### Manual Deployment
```
Git Pull → Install Dependencies → Run Migrations → 
Build Assets → Clear Cache → Restart Services
```

---

## 🌍 Multi-Region Deployment (Future)

### Strategy
- **Primary Region**: Egypt (Middle East)
- **Replica Regions**: As needed
- **Database Replication**: Read replicas in each region
- **CDN**: CloudFront for static assets

### Data Consistency
- **Primary Write**: To primary region
- **Read Replicas**: From nearest region
- **Eventual Consistency**: For non-critical data

---

## 📋 Infrastructure as Code

### Terraform / CloudFormation
- **Infrastructure Definition**: Code-based
- **Version Control**: Git
- **Reproducibility**: Same infrastructure everywhere
- **Cost Management**: Resource tagging

### Example Resources
- VPC, Subnets, Security Groups
- RDS (PostgreSQL), ElastiCache (Redis)
- ECS/EKS Clusters
- Load Balancers
- S3 Buckets

---

## 🔧 Development Environment

### Local Development Setup
```
Laravel Application Setup:
  ├─ PHP 8.2+ (via XAMPP/Laragon/Homestead)
  ├─ MySQL 8.0+ / MariaDB
  ├─ Redis
  ├─ Composer (Dependency Manager)
  └─ Node.js & NPM (for frontend assets)

Docker Option:
docker-compose up
  ├─ MySQL
  ├─ Redis
  ├─ phpMyAdmin
  └─ Laravel App (via Dockerfile)
```

### Laravel Project Structure
```
app/
  ├─ Http/
  │   ├─ Controllers/
  │   │   ├─ AuthController.php
  │   │   ├─ ProductController.php
  │   │   ├─ AppointmentController.php
  │   │   └─ ...
  │   ├─ Requests/ (Form Validation)
  │   └─ Resources/ (API Resources)
  ├─ Models/
  │   ├─ User.php
  │   ├─ Product.php
  │   └─ ...
  ├─ Services/ (Business Logic)
  ├─ Events/ & Listeners/
  └─ Jobs/ (Queue Jobs)

routes/
  ├─ api.php (API Routes)
  ├─ web.php (Web Routes - Inertia.js)
  └─ console.php

database/
  ├─ migrations/
  └─ seeders/

resources/
  └─ js/
      ├─ Pages/ (Inertia.js Pages)
      └─ Components/ (Vue Components)
```

### Service Dependencies
```
Laravel Application:
  ├─ MySQL (Primary Database)
  ├─ Redis (Cache & Sessions)
  ├─ Laravel Queue Worker (Background Jobs)
  └─ Laravel Scheduler (Cron Jobs)

External Services:
  ├─ Twilio (SMS/OTP)
  ├─ SendGrid/Mailgun (Email)
  ├─ Stripe/PayPal (Payment)
  └─ FCM (Push Notifications)
```

---

## 📝 Best Practices

### Laravel Application Design
1. **Modular Structure**: Organize code into modules/namespaces
2. **Service Classes**: Business logic in service classes, not controllers
3. **Repository Pattern**: Optional, for complex data access
4. **API Versioning**: `/api/v1/`, `/api/v2/` using route groups
5. **Form Requests**: Validation logic in dedicated request classes
6. **API Resources**: Transform data for API responses
7. **Error Handling**: Consistent JSON error responses

### Database
1. **Connection Pooling**: Manage database connections
2. **Read Replicas**: Scale reads
3. **Partitioning**: For large tables (orders)
4. **Indexing**: Optimize queries

### Caching
1. **Cache-Aside Pattern**: Application manages cache
2. **TTL**: Appropriate expiration times
3. **Invalidation**: Clear cache on updates

### Security
1. **Least Privilege**: Services have minimum required permissions
2. **Defense in Depth**: Multiple security layers
3. **Regular Updates**: Keep dependencies updated
4. **Security Scanning**: Automated security checks

---

## 📚 Additional Resources

- **Service Mesh**: Consider Istio for advanced traffic management
- **API Documentation**: Swagger/OpenAPI for API docs
- **Testing**: Unit, Integration, E2E tests
- **Performance Testing**: Load testing with k6 / JMeter

---

**تاريخ الإنشاء**: 2024-12-23  
**الإصدار**: 1.0

