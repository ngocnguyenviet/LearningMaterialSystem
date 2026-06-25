-- =======================================================================
-- 1. BẢNG DANH MỤC PHÂN LOẠI (Lý thuyết, Bài tập, Đề thi...)
-- =======================================================================
-- tao database
CREATE DATABASE study_management;
-- connect to database
\c study_management

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(255) NOT NULL UNIQUE
);

-- =======================================================================
-- 2. BẢNG KHOA / VIỆN
-- =======================================================================
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    dept_name VARCHAR(255) NOT NULL UNIQUE
);

-- =======================================================================
-- 3. BẢNG NGƯỜI DÙNG (Sinh viên, Giảng viên, Admin)
-- =======================================================================
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    role VARCHAR(50) DEFAULT 'student', -- 'admin', 'teacher', 'student'
    department_id INT,
    status VARCHAR(20) DEFAULT 'active', -- 'active', 'locked' (Khóa toàn bộ tài khoản)
    
    -- [Bổ sung nâng cấp nghiệp vụ]: Kiểm soát quyền chi tiết
    is_banned_upload BOOLEAN DEFAULT FALSE,  -- Bị cấm đăng tải tài liệu
    is_banned_comment BOOLEAN DEFAULT FALSE, -- Bị cấm bình luận/đánh giá
    warning_count INT DEFAULT 0,             -- Số lần bị cảnh cáo
    
    CONSTRAINT fk_users_departments 
        FOREIGN KEY (department_id) 
        REFERENCES departments(department_id) 
        ON DELETE SET NULL
);

-- =======================================================================
-- 4. BẢNG MÔN HỌC
-- =======================================================================
CREATE TABLE subjects (
    subject_id SERIAL PRIMARY KEY,
    subject_name VARCHAR(255) NOT NULL,
    department_id INT,
    
    CONSTRAINT fk_subjects_departments 
        FOREIGN KEY (department_id) 
        REFERENCES departments(department_id) 
        ON DELETE CASCADE
);

-- =======================================================================
-- 5. BẢNG TÀI LIỆU (Trọng tâm của ứng dụng)
-- =======================================================================
CREATE TABLE materials (
    material_id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'hidden'
    uploaded_by INT, 
    subject_id INT,
    category_id INT,
    
    -- Các trường lưu bộ đệm (Cache) để tăng tốc độ hiển thị trên giao diện App di động
    download_count INT DEFAULT 0,
    avg_rating DECIMAL(3,2) DEFAULT 0.00,
    report_count INT DEFAULT 0, -- [Bổ sung nâng cấp]: Đếm số lượt report để tự động ẩn file
    
    -- [Tối ưu khóa ngoại cho uploaded_by]: Giữ tính toàn vẹn nhưng không xóa file khi user mất
    CONSTRAINT fk_materials_users
        FOREIGN KEY (uploaded_by)
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    CONSTRAINT fk_materials_subjects 
        FOREIGN KEY (subject_id) 
        REFERENCES subjects(subject_id) 
        ON DELETE SET NULL,
        
    CONSTRAINT fk_materials_categories 
        FOREIGN KEY (category_id) 
        REFERENCES categories(category_id) 
        ON DELETE SET NULL
);

-- Thêm chỉ mục (Index) Full-Text Search cho cột tiêu đề để tối ưu tìm kiếm thông minh trên App
CREATE INDEX idx_materials_title_search ON materials USING gin(to_tsvector('english', title));

-- =======================================================================
-- 6. BẢNG LỊCH SỬ TẢI
-- =======================================================================
CREATE TABLE downloads (
    download_id SERIAL PRIMARY KEY,
    user_id INT, 
    material_id INT,
    download_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_downloads_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE SET NULL,
        
    CONSTRAINT fk_downloads_materials 
        FOREIGN KEY (material_id) 
        REFERENCES materials(material_id) 
        ON DELETE CASCADE
);

-- =======================================================================
-- 7. BẢNG ĐÁNH GIÁ VÀ BÌNH LUẬN
-- =======================================================================
CREATE TABLE ratings (
    rating_id SERIAL PRIMARY KEY,
    user_id INT, 
    material_id INT,
    rating_score INT NOT NULL CONSTRAINT chk_rating_score CHECK (rating_score BETWEEN 1 AND 5),
    comment TEXT,
    rating_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_user_material_rating UNIQUE (user_id, material_id),
    
    CONSTRAINT fk_ratings_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE SET NULL,
        
    CONSTRAINT fk_ratings_materials 
        FOREIGN KEY (material_id) 
        REFERENCES materials(material_id) 
        ON DELETE CASCADE
);

-- =======================================================================
-- 8. BẢNG BOOKMARKS (Yêu thích cá nhân)
-- =======================================================================
CREATE TABLE bookmarks (
    bookmark_id SERIAL PRIMARY KEY,
    user_id INT,
    material_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT unique_user_material_bookmark UNIQUE (user_id, material_id),
    
    CONSTRAINT fk_bookmarks_users 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE,
        
    CONSTRAINT fk_bookmarks_materials 
        FOREIGN KEY (material_id) 
        REFERENCES materials(material_id) 
        ON DELETE CASCADE
);

-- =======================================================================
-- 9. BẢNG BÁO CÁO VI PHẠM
-- =======================================================================
CREATE TABLE reports (
    report_id SERIAL PRIMARY KEY,
    user_id INT,
    material_id INT,
    reason TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending', -- 'pending', 'processed'
    report_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_reports_users 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id) 
        ON DELETE SET NULL,
        
    CONSTRAINT fk_reports_materials 
        FOREIGN KEY (material_id) 
        REFERENCES materials(material_id) 
        ON DELETE CASCADE
);