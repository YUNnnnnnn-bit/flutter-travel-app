# UI Features Guide

## My Trips Screen (Quản Lý Chuyến Đi)

### Chức Năng Cho Guides (Hướng Dẫn Viên)

#### 1. Xem Danh Sách Trips Của Mình
- Khi đăng nhập với role `guide`, màn hình "My Trips" sẽ hiển thị danh sách tất cả trips bạn đã tạo
- Mỗi trip hiển thị:
  - Hình ảnh (nếu có)
  - Tiêu đề trip
  - Vị trí (location)
  - Thời lượng (duration)
  - Giá tiền (price)
  - Nút chỉnh sửa và xóa

#### 2. Tạo Trip Mới
**Cách làm:**
1. Nhấn nút `+` (Floating Action Button) ở góc dưới phải
2. Điền thông tin:
   - **Trip Title** (bắt buộc): Tên của chuyến đi
   - **Description** (optional): Mô tả chi tiết về chuyến đi
   - **Duration** (bắt buộc): Ví dụ "3 days", "2 weeks"
   - **Price** (bắt buộc): Giá theo đơn vị tiền tệ
   - **Location** (bắt buộc): Địa điểm chuyến đi
   - **Image URL** (optional): Đường dẫn hình ảnh
3. Nhấn **Create** để tạo trip

#### 3. Chỉnh Sửa Trip
**Cách làm:**
1. Tìm trip muốn chỉnh sửa
2. Nhấn nút **Edit**
3. Sửa các thông tin cần thiết
4. Nhấn **Update** để lưu

#### 4. Xóa Trip
**Cách làm:**
1. Tìm trip muốn xóa
2. Nhấn nút **Delete**
3. Xác nhận xóa trong dialog

### Chức Năng Cho Travelers (Du Khách)

#### 1. Xem Danh Sách Trips Khả Dụng
- Khi đăng nhập với role `traveler`, "My Trips" sẽ hiển thị danh sách trips bạn đã booking hoặc quan tâm
- Không có nút chỉnh sửa/xóa (chỉ guides mới được phép)

---

## Notifications Screen (Thông Báo)

### Chức Năng Chung

#### 1. Xem Danh Sách Thông Báo
- Hiển thị danh sách các thông báo theo thời gian mới nhất trước
- Mỗi notification hiển thị:
  - Icon và màu sắc phân loại (theo type)
  - Tiêu đề thông báo
  - Nội dung chi tiết
  - Thời gian (relative time: "5 minutes ago", "2 hours ago")
  - Trạng thái đã đọc (unread notifications có nền xanh nhạt)

#### 2. Các Loại Thông Báo (Notification Types)

| Type | Icon | Màu | Ý Nghĩa |
|------|------|------|---------|
| offer | 🎁 | Vàng | Bạn nhận được offer mới từ ai đó |
| payment | 💰 | Xanh | Thanh toán được xử lý |
| review | ⭐ | Xanh dương | Bạn nhận được review |
| trip | 📍 | Tím | Thông tin liên quan đến chuyến đi |
| message | 📧 | Cam | Tin nhắn mới |

#### 3. Đánh Dấu Notification Đã Đọc
**Cách làm:**
1. Nhấn vào menu (3 chấm) bên phải notification
2. Chọn **Mark as read**
3. Notification sẽ mất nền xanh, tính vào unread_count giảm đi

#### 4. Xóa Notification
**Cách làm:**
1. Nhấn vào menu (3 chấm) bên phải notification
2. Chọn **Delete**
3. Notification sẽ bị xóa khỏi danh sách

#### 5. Số Thông Báo Chưa Đọc
- Ở đầu danh sách, header sẽ hiển thị số lượng notifications chưa đọc (từ API response)

---

## Cách Gửi Thông Báo Cho User

### Từ Backend
Khi xảy ra sự kiện (ví dụ: ai đó gửi offer), server có thể tự động gửi notification:

```javascript
// Example: Gửi notification khi có offer mới
const response = await fetch('http://localhost:3036/api/notifications', {
  method: 'POST',
  headers: {
    'Authorization': 'Bearer ' + token,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    user_id: traveler_id,
    type: 'offer',
    title: 'New Offer Received',
    message: `${guide_name} sent you an offer for ${trip_title}`,
    related_trip_id: trip_id,
    related_offer_id: offer_id
  })
});
```

---

## Integration Checklist

- [x] Backend: Trips API (Create, Read, Update, Delete, List)
- [x] Backend: Notifications API (Create, Read, Mark as Read, Delete)
- [x] Database: trips table with guide_id
- [x] Database: notifications table
- [x] Frontend: My Trips Screen với full CRUD
- [x] Frontend: Notifications Screen với display & management
- [x] API Documentation
- [ ] Real-time notifications (Optional - sử dụng WebSocket hoặc polling)
- [ ] Trip booking system (Khi traveler book trip)
- [ ] Automatic notification triggers (Khi có offer, payment, etc.)

---

## Testing Guide

### Tạo Test Data

1. **Login as Guide**
   - Email: `Huydu769@gmail.com`
   - Password: `123456789`

2. **Tạo Trip Mới**
   - Click `+` button
   - Điền form
   - Click **Create**

3. **Lấy Trip ID từ Response**
   - Lưu lại trip ID từ created response

4. **Gửi Notification (từ Server)**
   ```bash
   curl -X POST http://localhost:3036/api/notifications \
     -H "Authorization: Bearer <token>" \
     -H "Content-Type: application/json" \
     -d '{
       "user_id": 1,
       "type": "trip",
       "title": "Trip Booked",
       "message": "Your trip has been booked successfully",
       "related_trip_id": 1
     }'
   ```

5. **Login as Traveler**
   - Email: `user@test.com`
   - Password: `1234567890`

6. **Check Notifications Screen**
   - Thông báo mới sẽ hiển thị ở đầu danh sách

---

## Notes

- Tất cả API endpoints yêu cầu JWT token trong Authorization header
- Guides có quyền full (create, read, update, delete) trips của chính họ
- Travelers chỉ có quyền view danh sách trips
- Notifications được lưu trữ vĩnh viễn trong database
- Mỗi notification có is_read flag để tracking trạng thái
