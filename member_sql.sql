--Ho Viet Anh Duc
--1.1 khởi tạo Composite Index tối ưu quy trình đăng nhập và quét trạng thái
CREATE INDEX IF NOT EXISTS idx_users_security_composite 
ON users (email, status, role);


--1.2 View bảo mật danh bạ giảng viên
CREATE OR REPLACE VIEW view_admin_faculty_analytics AS
SELECT 
    u.user_id, 
    u.username, 
    u.email, 
    d.dept_name,
    COUNT(m.material_id) OVER(PARTITION BY u.user_id) AS total_contributed_materials,
    DENSE_RANK() OVER(PARTITION BY u.department_id ORDER BY COUNT(m.material_id) DESC) AS faculty_rank_in_dept
FROM users u
JOIN departments d ON u.department_id = d.department_id
LEFT JOIN materials m ON u.user_id = m.uploaded_by
WHERE u.role = 'teacher' AND u.status = 'active'
GROUP BY u.user_id, u.username, u.email, d.dept_name, u.department_id, m.material_id;


--1.3 Hàm rà soát và tự động xử phạt tài khoản vi phạm (Censor Control Logic)
CREATE OR REPLACE FUNCTION fn_censor_and_punish_user(p_user_id INT)
RETURNS VARCHAR AS $$
DECLARE
    v_rejected_count INT;
    v_active_reports INT;
    v_user_status VARCHAR(20);
BEGIN
    SELECT status INTO v_user_status FROM users WHERE user_id = p_user_id;
    IF v_user_status = 'locked' THEN
        RETURN 'ACCOUNT_ALREADY_LOCKED';
    END IF;
    SELECT COUNT(*) INTO v_rejected_count FROM materials WHERE uploaded_by = p_user_id AND status = 'rejected';
    SELECT COUNT(*) INTO v_active_reports FROM reports WHERE user_id = p_user_id AND status = 'pending';
    IF v_rejected_count >= 5 OR v_active_reports >= 10 THEN
        UPDATE users SET status = 'locked' WHERE user_id = p_user_id;
        RETURN 'ACTION_TAKEN: Account has been locked due to safety policy violations.';
    ELSE
        RETURN 'ACTION_NONE: Account behavior parameters are within acceptable limits.';
    END IF;
END;
$$ LANGUAGE plpgsql;


--1.4 Truy vấn phát hiện xung đột hoặc trùng lặp Email/Tên đăng nhập hệ thống
SELECT username, email, COUNT(*) AS duplicate_instances
FROM users
GROUP BY username, email
HAVING COUNT(*) > 1;


--1.5 Thống kê phân tích xu hướng hoạt động của User theo từng Khoa/Viện
SELECT 
    d.department_id, 
    d.dept_name, 
    COUNT(u.user_id) AS total_users,
    SUM(CASE WHEN u.status = 'locked' THEN 1 ELSE 0 END) AS locked_users,
    ROUND((SUM(CASE WHEN u.status = 'locked' THEN 1 ELSE 0 END)::NUMERIC / NULLIF(COUNT(u.user_id), 0)) * 100, 2) AS violation_rate_percent
FROM departments d
LEFT JOIN users u ON d.department_id = u.department_id
GROUP BY d.department_id, d.dept_name
ORDER BY violation_rate_percent DESC;


--1.6 Truy vấn Ad-hoc: Tìm kiếm tài khoản có đóng góp vượt trội (Top Contributors)
SELECT u.user_id, u.username, u.email, COUNT(m.material_id) AS approved_materials_count
FROM users u
JOIN materials m ON u.user_id = m.uploaded_by
WHERE u.role = 'student' AND m.status = 'approved'
GROUP BY u.user_id, u.username, u.email
ORDER BY approved_materials_count DESC
LIMIT 5;


--1.7 Truy vấn kiểm tra lịch sử thao tác hệ thống của các tài khoản Admin 
SELECT user_id, username, email 
FROM users 
WHERE role = 'admin' AND status = 'active'
ORDER BY user_id ASC;


--1.8 View phân tích mật độ phân bố quyền truy cập hệ thống (Role Distribution View)
CREATE OR REPLACE VIEW view_role_distribution_analytics AS
SELECT 
    role,
    COUNT(*) AS total_accounts,
    SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) AS active_accounts,
    SUM(CASE WHEN status = 'locked' THEN 1 ELSE 0 END) AS locked_accounts
FROM users
GROUP BY role;


--1.9 Truy vấn rà soát các tài khoản sinh viên "mồ côi" (Chưa được phân về Khoa/Viện cụ thể) 
SELECT user_id, username, email, created_at
FROM users
WHERE department_id IS NULL AND role = 'student'
ORDER BY username ASC;


--1.10 Lệnh làm mới thủ công dữ liệu logic kiểm duyệt người dùng 
SELECT user_id, username, fn_censor_and_punish_user(user_id) AS evaluation_result
FROM users
WHERE role = 'student';


--Nguyen Quoc Trung
--2.1 Thiết lập Chỉ mục GIN phục vụ bộ máy tìm kiếm toàn văn bản (Vietnamese Full-Text Search)
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX IF NOT EXISTS idx_materials_title_fts_gin ON materials USING GIN(title gin_trgm_ops);


--2.2 View an toàn phân phối tài liệu học tập cho thiết bị di động (Mobile Gateway View)
CREATE OR REPLACE VIEW view_mobile_approved_materials_gateway AS
SELECT 
    m.material_id, 
    m.title, 
    m.file_url, 
    m.download_count, 
    m.avg_rating,
    s.subject_name, 
    d.dept_name, 
    c.category_name, 
    u.username AS uploader_display_name
FROM materials m
JOIN subjects s ON m.subject_id = s.subject_id
JOIN departments d ON s.department_id = d.department_id
JOIN categories c ON m.category_id = c.category_id
JOIN users u ON m.uploaded_by = u.user_id
WHERE m.status = 'approved';


--2.3 Trigger tự động kiểm duyệt nội dung dựa trên cấp bậc tài khoản (BEFORE INSERT)
CREATE OR REPLACE FUNCTION fn_logic_auto_material_censorship()
RETURNS TRIGGER AS $$
DECLARE
    v_uploader_role VARCHAR(20);
BEGIN
    SELECT role INTO v_uploader_role FROM users WHERE user_id = NEW.uploaded_by;
    
    IF v_uploader_role = 'teacher' THEN
        NEW.status := 'approved';
    ELSE
        NEW.status := 'pending';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auto_censor_before_insert
BEFORE INSERT ON materials
FOR EACH ROW
EXECUTE FUNCTION fn_logic_auto_material_censorship();


--2.4 Truy vấn cốt lõi: Tìm kiếm tài liệu bằng từ khóa Tiếng Việt không dấu (Mô phỏng bộ gõ Mobile)
SELECT material_id, title, file_url, subject_name, category_name
FROM view_mobile_approved_materials_gateway
WHERE title ILIKE '%Cau truc du lieu%'
ORDER BY download_count DESC;


--2.5 Truy vấn phân tích cây thư mục tài liệu: Lọc chuyên sâu đa điều kiện
SELECT material_id, title, file_url, download_count, avg_rating
FROM view_mobile_approved_materials_gateway
WHERE dept_name = 'Trường Công nghệ Thông tin và Truyền thông (SoICT)'
    AND subject_name = 'Kiến trúc máy tính'
    AND category_name = 'Đề thi Cuối Kỳ';


--2.6 Truy vấn thống kê tài liệu chờ phê duyệt (Màn hình làm việc của Admin Censor) 
SELECT m.material_id, m.title, u.username AS applicant, s.subject_name, m.created_at
FROM materials m
JOIN users u ON m.uploaded_by = u.user_id
JOIN subjects s ON m.subject_id = s.subject_id
WHERE m.status = 'pending'
ORDER BY m.created_at ASC;


--2.7 Phân tích thống kê: Các môn học đang thiếu hụt tài liệu tham khảo chính quy
SELECT s.subject_id, s.subject_name, d.dept_name
FROM subjects s
JOIN departments d ON s.department_id = d.department_id
LEFT JOIN materials m ON s.subject_id = m.subject_id AND m.status = 'approved'
WHERE m.material_id IS NULL;


--2.8 Truy vấn tối ưu hóa hệ thống: Phát hiện và xử lý các tài liệu bị từ chối duyệt 
SELECT material_id, title, file_url, uploaded_by
FROM materials
WHERE status = 'rejected'
ORDER BY material_id DESC;


--2.9 View tổng hợp số lượng tài liệu theo từng danh mục phân loại (Category Metrics View) 
CREATE OR REPLACE VIEW view_material_category_distribution AS
SELECT c.category_name, COUNT(m.material_id) AS total_materials, SUM(m.download_count) AS total_downloads
FROM categories c
LEFT JOIN materials m ON c.category_id = m.category_id AND m.status = 'approved'
GROUP BY c.category_name;


--2.10 Truy vấn Ad-hoc: Tìm kiếm tài liệu có kích thước hoặc định dạng lỗi logic chuỗi 
SELECT material_id, title, file_url 
FROM materials 
WHERE file_url NOT LIKE 'https://%' OR LENGTH(title) < 5;


--Nguyen Viet Ngoc
--3.1 Khởi tạo Chỉ mục một phần tối ưu hóa không gian lưu trữ (Partial Index)
CREATE INDEX IF NOT EXISTS idx_reports_pending_partial 
ON reports (material_id, user_id) 
WHERE status = 'pending';


--3.2 Materialized View phân tích hiệu năng đóng góp tri thức của các Khoa/Viện
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_dept_academic_contribution_summary AS
SELECT 
    d.dept_name,
    COUNT(DISTINCT m.material_id) AS total_approved_resources,
    SUM(m.download_count) AS aggregate_downloads,
    ROUND(AVG(m.avg_rating), 2) AS collective_satisfaction_score
FROM departments d
JOIN users u ON d.department_id = u.department_id
JOIN materials m ON u.user_id = m.uploaded_by
WHERE m.status = 'approved'
GROUP BY d.dept_name
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_dept_summary_uid ON mv_dept_academic_contribution_summary (dept_name);


--3.3 Trigger Cache 1: Tự động cộng dồn lượt tải thời gian thực (Real-time Download Counter)
CREATE OR REPLACE FUNCTION fn_trigger_sync_download_cache()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE materials
    SET download_count = download_count + 1
    WHERE material_id = NEW.material_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_after_download_sync_cache
AFTER INSERT ON downloads
FOR EACH ROW
EXECUTE FUNCTION fn_trigger_sync_download_cache();


--3.4 Trigger Cache 2: Tự động tính toán lại Điểm đánh giá trung bình khi có biến động
CREATE OR REPLACE FUNCTION fn_trigger_sync_rating_cache()
RETURNS TRIGGER AS $$
DECLARE
    v_mat_id INT;
BEGIN
    IF (TG_OP = 'DELETE') THEN v_mat_id := OLD.material_id;
    ELSE v_mat_id := NEW.material_id;
    END IF;

    UPDATE materials
    SET avg_rating = (
        SELECT COALESCE(ROUND(AVG(rating_score), 2), 0.00)
        FROM ratings
        WHERE material_id = v_mat_id
    )
    WHERE material_id = v_target_material_id;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_on_rating_change_sync_cache
AFTER INSERT OR UPDATE OR DELETE ON ratings
FOR EACH ROW
EXECUTE FUNCTION fn_trigger_sync_rating_cache();

--3.5 Trigger cô lập nội dung độc hại: Tự động ẩn tài liệu khi bị Report quá tải
CREATE OR REPLACE FUNCTION fn_trigger_auto_quarantine_material()
RETURNS TRIGGER AS $$
DECLARE
    v_report_weight INT;
BEGIN
    SELECT COUNT(*) INTO v_report_weight FROM reports WHERE material_id = NEW.material_id AND status = 'pending';
    
    IF v_report_weight >= 5 THEN
        UPDATE materials SET status = 'pending' WHERE material_id = NEW.material_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_on_new_report_quarantine
AFTER INSERT ON reports
FOR EACH ROW
EXECUTE FUNCTION fn_trigger_auto_quarantine_material();

--3.6 TRUY VẤN XU HƯỚNG SIÊU TỐC (Top Trending Materials): Khai thác triệt để hạ tầng Cache
SELECT title, download_count, avg_rating 
FROM view_mobile_approved_materials_gateway
ORDER BY download_count DESC, avg_rating DESC
LIMIT 5;


--3.7 Truy vấn lấy danh mục tài liệu yêu thích (Bookmark) của một Sinh viên cụ thể
SELECT m.material_id, m.title, m.file_url, m.avg_rating
FROM bookmarks b
JOIN materials m ON b.material_id = m.material_id
WHERE b.user_id = 5 AND m.status = 'approved';


--3.8 Báo cáo phân tích Gap: Tìm các tài liệu chất lượng cao nhưng chưa có lượt tải (0 Downloads)
SELECT material_id, title, avg_rating, uploader_display_name
FROM view_mobile_approved_materials_gateway
WHERE download_count = 0 AND avg_rating >= 4.5;


--3.9 Truy vấn luồng dữ liệu bình luận thảo luận của một tài liệu học tập cụ thể 
SELECT r.comment, r.rating_score, u.username AS reviewer
FROM ratings r
JOIN users u ON r.user_id = u.user_id
WHERE r.material_id = 12
ORDER BY r.created_at DESC;


--3.10 Thống kê chi tiết số lượng đơn tố cáo vi phạm chưa xử lý phân tách theo lý do 
SELECT reason, COUNT(*) AS pending_reports_count
FROM reports
WHERE status = 'pending'
GROUP BY reason
ORDER BY pending_reports_count DESC;
