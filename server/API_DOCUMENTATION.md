# API Documentation - Trips & Notifications

## Base URL
```
http://localhost:3036/api
```

## Authentication
Tất cả các endpoint (trừ login/register) yêu cầu JWT token được gửi trong header:
```
Authorization: Bearer <token>
```

---

## 1. TRIPS API

### 1.1 Tạo Trip Mới
**Endpoint:** `POST /api/trips`

**Permission:** Chỉ guide

**Request Body:**
```json
{
  "title": "Danang City Tour",
  "description": "Khám phá vẻ đẹp của Đà Nẵng",
  "duration": "3 days",
  "price": 400.00,
  "location": "Danang, Vietnam",
  "image_url": "https://example.com/image.jpg"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Trip tạo thành công.",
  "data": {
    "id": 1,
    "guide_id": 2,
    "title": "Danang City Tour",
    "description": "Khám phá vẻ đẹp của Đà Nẵng",
    "duration": "3 days",
    "price": 400.00,
    "location": "Danang, Vietnam",
    "image_url": "https://example.com/image.jpg"
  }
}
```

---

### 1.2 Lấy Danh Sách Trips
**Endpoint:** `GET /api/trips`

**Query Parameters:**
- `location` (optional): Lọc theo location (LIKE search)
- `minPrice` (optional): Giá tối thiểu
- `maxPrice` (optional): Giá tối đa
- `limit` (optional): Số lượng kết quả (default: 20)
- `offset` (optional): Vị trí bắt đầu (default: 0)

**Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "guide_id": 2,
      "guide_name": "John Doe",
      "title": "Danang City Tour",
      "description": "Khám phá vẻ đẹp của Đà Nẵng",
      "duration": "3 days",
      "price": 400.00,
      "location": "Danang, Vietnam",
      "image_url": "https://example.com/image.jpg",
      "status": "active",
      "created_at": "2024-05-11T10:30:00Z"
    }
  ]
}
```

---

### 1.3 Lấy Chi Tiết Trip
**Endpoint:** `GET /api/trips/:tripId`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Danang City Tour",
    "description": "Khám phá vẻ đẹp của Đà Nẵng",
    "duration": "3 days",
    "price": 400.00,
    "location": "Danang, Vietnam",
    "image_url": "https://example.com/image.jpg",
    "status": "active",
    "created_at": "2024-05-11T10:30:00Z",
    "updated_at": "2024-05-11T10:30:00Z",
    "guide": {
      "id": 2,
      "first_name": "John",
      "last_name": "Doe",
      "email": "john@example.com",
      "avatar_url": "https://example.com/avatar.jpg",
      "phone": "+84123456789",
      "bio": "Experienced tour guide"
    }
  }
}
```

---

### 1.4 Cập Nhật Trip
**Endpoint:** `PUT /api/trips/:tripId`

**Permission:** Chỉ owner guide

**Request Body:** (Tất cả fields là optional)
```json
{
  "title": "Updated Trip Title",
  "description": "Updated description",
  "duration": "2 days",
  "price": 350.00,
  "location": "Hoian, Vietnam",
  "image_url": "https://example.com/new-image.jpg",
  "status": "inactive"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Trip cập nhật thành công."
}
```

---

### 1.5 Xóa Trip
**Endpoint:** `DELETE /api/trips/:tripId`

**Permission:** Chỉ owner guide

**Response (200):**
```json
{
  "success": true,
  "message": "Trip xóa thành công."
}
```

---

### 1.6 Lấy Trips của Guide
**Endpoint:** `GET /api/trips/guide/:guideId`

**Response (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "guide_id": 2,
      "title": "Danang City Tour",
      "description": "Khám phá vẻ đẹp của Đà Nẵng",
      "duration": "3 days",
      "price": 400.00,
      "location": "Danang, Vietnam",
      "image_url": "https://example.com/image.jpg",
      "status": "active",
      "created_at": "2024-05-11T10:30:00Z",
      "updated_at": "2024-05-11T10:30:00Z"
    }
  ]
}
```

---

## 2. NOTIFICATIONS API

### 2.1 Gửi Notification
**Endpoint:** `POST /api/notifications`

**Request Body:**
```json
{
  "user_id": 1,
  "type": "offer",
  "title": "Bạn có một offer mới",
  "message": "John Doe đã gửi offer cho chuyến đi của bạn",
  "related_trip_id": 5,
  "related_offer_id": 10
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Notification gửi thành công.",
  "data": {
    "id": 1,
    "user_id": 1,
    "type": "offer",
    "title": "Bạn có một offer mới",
    "message": "John Doe đã gửi offer cho chuyến đi của bạn",
    "related_trip_id": 5,
    "related_offer_id": 10,
    "is_read": false,
    "created_at": "2024-05-11T10:30:00Z"
  }
}
```

---

### 2.2 Lấy Danh Sách Notifications
**Endpoint:** `GET /api/notifications/:userId`

**Query Parameters:**
- `limit` (optional): Số lượng kết quả (default: 20)
- `offset` (optional): Vị trí bắt đầu (default: 0)
- `unread_only` (optional): Chỉ lấy chưa đọc (true/false)

**Response (200):**
```json
{
  "success": true,
  "unread_count": 5,
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "type": "offer",
      "title": "Bạn có một offer mới",
      "message": "John Doe đã gửi offer cho chuyến đi của bạn",
      "related_trip_id": 5,
      "related_offer_id": 10,
      "is_read": false,
      "created_at": "2024-05-11T10:30:00Z"
    }
  ]
}
```

---

### 2.3 Đánh Dấu Notification Đã Đọc
**Endpoint:** `PUT /api/notifications/:notifId/read`

**Response (200):**
```json
{
  "success": true,
  "message": "Notification đánh dấu đã đọc."
}
```

---

### 2.4 Đánh Dấu Tất Cả Notifications Đã Đọc
**Endpoint:** `PUT /api/notifications/mark-all-read/:userId`

**Response (200):**
```json
{
  "success": true,
  "message": "Đánh dấu 5 notifications đã đọc."
}
```

---

### 2.5 Xóa Notification
**Endpoint:** `DELETE /api/notifications/:notifId`

**Response (200):**
```json
{
  "success": true,
  "message": "Notification xóa thành công."
}
```

---

## Error Responses

### 401 Unauthorized
```json
{
  "success": false,
  "message": "Access token required."
}
```

### 403 Forbidden
```json
{
  "success": false,
  "message": "Chỉ guide mới được tạo trip."
}
```

### 404 Not Found
```json
{
  "success": false,
  "message": "Trip không tìm thấy."
}
```

### 400 Bad Request
```json
{
  "success": false,
  "message": "Thiếu thông tin bắt buộc."
}
```

### 500 Server Error
```json
{
  "success": false,
  "message": "Lỗi server khi tạo trip."
}
```

---

## Notification Types

| Type | Icon | Color | Ứng dụng |
|------|------|-------|----------|
| offer | card_giftcard | Yellow | Offer mới |
| payment | attach_money | Green | Thanh toán |
| review | rate_review | Blue | Review |
| trip | location_on | Purple | Thông tin trip |
| message | mail | Orange | Tin nhắn |

---

## Database Schema

### trips table
```sql
CREATE TABLE trips (
  id INT AUTO_INCREMENT PRIMARY KEY,
  guide_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  duration VARCHAR(50),
  price DECIMAL(10,2),
  location VARCHAR(255),
  image_url VARCHAR(500),
  status ENUM('active', 'inactive', 'cancelled') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (guide_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### notifications table
```sql
CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type VARCHAR(50) NOT NULL,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  related_trip_id INT,
  related_offer_id INT,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (related_trip_id) REFERENCES trips(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```
