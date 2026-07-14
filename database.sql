-- 1. Tạo Cơ sở dữ liệu mới (Nếu chưa tồn tại thì tạo)
CREATE DATABASE IF NOT EXISTS mamquest_db;
-- 2. Lệnh BẮT BUỘC: Yêu cầu MySQL sử dụng cơ sở dữ liệu này
USE mamquest_db;
-- 1. Bảng Users (Tài khoản Phụ huynh/Giáo viên)
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    role ENUM('PARENT', 'TEACHER') NOT NULL, -- [cite: 243]
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    subscription_plan ENUM('FREE', 'PLUS', 'FAMILY_PRO') DEFAULT 'FREE', -- [cite: 245]
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Bảng Children (Hồ sơ Trẻ em)
CREATE TABLE children (
    child_id VARCHAR(50) PRIMARY KEY,
    parent_id VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 0),
    pin_code VARCHAR(10),
    current_points INT DEFAULT 0 CHECK (current_points >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 3. Bảng Tasks (Nhiệm vụ hằng ngày)
CREATE TABLE tasks (
    task_id VARCHAR(50) PRIMARY KEY,
    child_id VARCHAR(50) NOT NULL,
    creator_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    reward_points INT NOT NULL CHECK (reward_points > 0),
    status ENUM('TODO', 'PENDING_APPROVAL', 'APPROVED', 'REJECTED') DEFAULT 'TODO',
    proof_image_url TEXT, -- [cite: 260]
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (child_id) REFERENCES children(child_id) ON DELETE CASCADE,
    FOREIGN KEY (creator_id) REFERENCES users(user_id)
);

-- 4. Bảng Goals (Mục tiêu lớn của trẻ)
CREATE TABLE goals (
    goal_id VARCHAR(50) PRIMARY KEY,
    child_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    target_points INT NOT NULL CHECK (target_points > 0),
    progress_points INT DEFAULT 0 CHECK (progress_points >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (child_id) REFERENCES children(child_id) ON DELETE CASCADE
);

-- 5. Bảng Rewards (Sàn Phần thưởng)
CREATE TABLE rewards (
    reward_id VARCHAR(50) PRIMARY KEY,
    creator_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    points_cost INT NOT NULL CHECK (points_cost > 0),
    reward_type ENUM('TINH_THAN', 'TRAI_NGHIEM', 'VAT_CHAT') NOT NULL, -- [cite: 273]
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (creator_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 6. Bảng Transactions (Lịch sử biến động điểm)
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY, -- Sử dụng AUTO_INCREMENT cho MySQL
    child_id VARCHAR(50) NOT NULL,
    amount INT NOT NULL,
    reason VARCHAR(255) NOT NULL, -- [cite: 284]
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (child_id) REFERENCES children(child_id) ON DELETE CASCADE
);

-- 7. Bảng Daily_Streaks (Chuỗi thói quen)
CREATE TABLE daily_streaks (
    streak_id VARCHAR(50) PRIMARY KEY,
    child_id VARCHAR(50) NOT NULL,
    current_streak INT DEFAULT 0, -- [cite: 286]
    last_active_date DATE, -- [cite: 287]
    FOREIGN KEY (child_id) REFERENCES children(child_id) ON DELETE CASCADE
);