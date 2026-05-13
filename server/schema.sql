-- Tạo database và bảng users cho đăng nhập/đăng ký
CREATE DATABASE IF NOT EXISTS it23m
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE it23m;




CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('traveler', 'guide') NOT NULL DEFAULT 'traveler',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
  FOREIGN KEY (guide_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_guide_id (guide_id),
  INDEX idx_location (location)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE offers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sender_email VARCHAR(255) NOT NULL,
  fee DECIMAL(10,2) NOT NULL,
  offer_text TEXT NOT NULL,
  trip_title VARCHAR(255),
  trip_location VARCHAR(255),
  status ENUM('pending', 'accepted', 'rejected') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE conversations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user1_id INT NOT NULL,
  user2_id INT NOT NULL,
  last_message TEXT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_users (user1_id, user2_id),
  FOREIGN KEY (user1_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (user2_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  conversation_id INT NOT NULL,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  message TEXT NOT NULL,
  image_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
  FOREIGN KEY (related_trip_id) REFERENCES trips(id) ON DELETE SET NULL,
  INDEX idx_user_id (user_id),
  INDEX idx_is_read (is_read),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thêm user mẫu với mật khẩu đã hash bằng bcrypt
-- password gốc: 1234567890
INSERT INTO users (first_name, last_name, email, password_hash, role)
VALUES (
  'Test',
  'User',
  'user@test.com',
  '$2b$10$qgfr906uNfh.EfDmwK4vLO7YoKu3FpQ/xsf6oTc2SjoAXuPnC8zWu',
  'traveler'
);

-- Thêm user guide mẫu
INSERT INTO users (first_name, last_name, email, password_hash, role)
VALUES (
  'Guide',
  'Test',
  'guide@test.com',
  '$2b$10$qgfr906uNfh.EfDmwK4vLO7YoKu3FpQ/xsf6oTc2SjoAXuPnC8zWu',
  'guide'
);

-- Thêm trips mẫu
INSERT INTO trips (guide_id, title, description, duration, price, location, image_url)
VALUES 
  (2, 'Danang - Ba Na - Hoi An Tour', 'Discover the beauty of Danang with our experienced guide', '3 days', 400.00, 'Danang, Vietnam', 'assets/images/sunrise.png'),
  (2, 'Ho Chi Minh City Discovery', 'Explore the vibrant city of Ho Chi Minh', '2 days', 350.00, 'Ho Chi Minh City, Vietnam', 'assets/images/patrick.png'),
  (2, 'Danang Beach & Culture', 'Perfect blend of beach relaxation and cultural exploration', '2 days', 380.00, 'Danang, Vietnam', 'assets/images/sunrise.png'),
  (2, 'Saigon Street Food Tour', 'Taste the best street food in Ho Chi Minh City', '1 day', 150.00, 'Ho Chi Minh City, Vietnam', 'assets/images/patrick.png'),
  (2, 'Hoi An Ancient Town Walking', 'Experience the charm of ancient Hoi An', '1 day', 120.00, 'Hoi An, Vietnam', 'assets/images/sunrise.png'),
  (2, 'Mekong Delta Adventure', 'Explore the unique lifestyle of Mekong Delta', '2 days', 320.00, 'Hochiminh, Vietnam', 'assets/images/patrick.png'),
  (2, 'Vietnam Cultural Experience', 'Immerse yourself in Vietnamese culture and traditions', '3 days', 450.00, 'Hochiminh, Vietnam', 'assets/images/sunrise.png');

-- Thêm offer mẫu
INSERT INTO offers (sender_email, fee, offer_text, trip_title, trip_location)
VALUES (
  'user@test.com',
  15.00,
  'I can show you the best food and hidden spots in Danang.',
  'Danang City Tour',
  'Danang, Vietnam'
);

-- Thêm notifications mẫu
INSERT INTO notifications (user_id, type, title, message, related_trip_id, related_offer_id)
VALUES
  (1, 'offer', 'New offer received', 'You have received a new offer for Danang - Ba Na - Hoi An Tour from Guide Test.', 1, 1),
  (1, 'trip', 'Trip confirmed', 'Your trip "Danang Beach & Culture" has been confirmed by Guide Test.', 3, NULL),
  (1, 'payment', 'Payment received', 'Your payment for the Mekong Delta Adventure has been processed successfully.', 6, NULL),
  (1, 'review', 'Leave a review', 'Please leave a review for your recent trip to Ho Chi Minh City Discovery.', 2, NULL),
  (2, 'message', 'New traveler message', 'A traveler sent you a message about the Ho Chi Minh City Discovery tour.', 2, NULL);

-- Thêm columns cho profile management
ALTER TABLE users ADD COLUMN bio TEXT;
ALTER TABLE users ADD COLUMN phone VARCHAR(20);
ALTER TABLE users ADD COLUMN avatar_url VARCHAR(500);
