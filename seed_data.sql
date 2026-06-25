-- =======================================================================
-- SEED DATA - study_management database
-- Chạy lệnh: psql -U postgres -d study_management -f seed_data.sql
-- Hoặc mở file trong pgAdmin và Execute
-- =======================================================================

\c study_management

-- =======================================================================
-- 1. CATEGORIES (Danh mục tài liệu)
-- =======================================================================
INSERT INTO categories (category_name) VALUES
    ('Lý thuyết'),
    ('Bài tập'),
    ('Đề thi'),
    ('Đề thi có đáp án'),
    ('Slide bài giảng'),
    ('Tóm tắt / Cheatsheet'),
    ('Luận văn / Đồ án'),
    ('Tài liệu tham khảo');

-- =======================================================================
-- 2. DEPARTMENTS (Khoa / Viện)
-- =======================================================================
INSERT INTO departments (dept_name) VALUES
    ('Khoa Công nghệ Thông tin'),
    ('Khoa Kinh tế'),
    ('Khoa Điện - Điện tử'),
    ('Khoa Cơ khí'),
    ('Khoa Toán - Tin'),
    ('Khoa Ngoại ngữ'),
    ('Khoa Quản trị Kinh doanh');

-- =======================================================================
-- 3. USERS (Người dùng)
-- Lưu ý: password lưu plain text (khớp với HelloController.java)
-- =======================================================================
INSERT INTO users (username, password, email, role, department_id, status, is_banned_upload, is_banned_comment, warning_count) VALUES
    -- Admin
    ('admin',       'Admin@123',    'admin@university.edu.vn',          'admin',   1, 'active', FALSE, FALSE, 0),

    -- Giảng viên
    ('gv_trungnah', 'Gv@123456',   'trungnah@fit.edu.vn',              'teacher', 1, 'active', FALSE, FALSE, 0),
    ('gv_linhpham', 'Gv@123456',   'linhpham@econ.edu.vn',             'teacher', 2, 'active', FALSE, FALSE, 0),
    ('gv_minhle',   'Gv@123456',   'minhle@eee.edu.vn',                'teacher', 3, 'active', FALSE, FALSE, 0),

    -- Sinh viên - Khoa CNTT
    ('sv_an',       'Sv@123456',   'nguyenvanan@student.edu.vn',       'student', 1, 'active', FALSE, FALSE, 0),
    ('sv_binh',     'Sv@123456',   'tranvanbinh@student.edu.vn',       'student', 1, 'active', FALSE, FALSE, 0),
    ('sv_chi',      'Sv@123456',   'levanchi@student.edu.vn',          'student', 1, 'active', FALSE, FALSE, 0),
    ('sv_dung',     'Sv@123456',   'phamthidung@student.edu.vn',       'student', 1, 'active', FALSE, FALSE, 0),

    -- Sinh viên - Khoa Kinh tế
    ('sv_em',       'Sv@123456',   'hoangem@student.edu.vn',           'student', 2, 'active', FALSE, FALSE, 0),
    ('sv_phong',    'Sv@123456',   'nguyenphong@student.edu.vn',       'student', 2, 'active', FALSE, FALSE, 0),

    -- Sinh viên - Khoa Điện
    ('sv_giang',    'Sv@123456',   'vugiang@student.edu.vn',           'student', 3, 'active', FALSE, FALSE, 0),

    -- Tài khoản bị khóa (để test)
    ('sv_locked',   'Sv@123456',   'locked@student.edu.vn',            'student', 1, 'locked', FALSE, FALSE, 2),

    -- Tài khoản bị cấm upload (để test)
    ('sv_banned',   'Sv@123456',   'banned@student.edu.vn',            'student', 1, 'active', TRUE,  FALSE, 1);

-- =======================================================================
-- 4. SUBJECTS (Môn học)
-- =======================================================================
INSERT INTO subjects (subject_name, department_id) VALUES
    -- Khoa CNTT
    ('Cơ sở dữ liệu',                  1),
    ('Lập trình Java',                  1),
    ('Cấu trúc dữ liệu và Giải thuật',  1),
    ('Mạng máy tính',                   1),
    ('Lập trình Web',                   1),
    ('Trí tuệ nhân tạo',                1),

    -- Khoa Kinh tế
    ('Kinh tế vi mô',                   2),
    ('Kinh tế vĩ mô',                   2),
    ('Kế toán tài chính',               2),
    ('Marketing căn bản',               2),

    -- Khoa Điện - Điện tử
    ('Kỹ thuật điện',                   3),
    ('Điện tử tương tự',                3),
    ('Điện tử số',                      3),

    -- Khoa Toán - Tin
    ('Giải tích 1',                     5),
    ('Đại số tuyến tính',               5),
    ('Xác suất thống kê',               5);

-- =======================================================================
-- 5. MATERIALS (Tài liệu)
-- status: 'approved', 'pending', 'rejected', 'hidden'
-- =======================================================================
INSERT INTO materials (title, file_url, status, uploaded_by, subject_id, category_id, download_count, avg_rating, report_count) VALUES
    -- CNTT - Cơ sở dữ liệu (subject_id=1)
    ('Slide Bài giảng CSDL - Chương 1: Tổng quan',             'https://drive.google.com/file/d/slide_csdl_c1',         'approved', 2, 1, 5, 128, 4.50, 0),
    ('Slide Bài giảng CSDL - Chương 2: Mô hình ER',            'https://drive.google.com/file/d/slide_csdl_c2',         'approved', 2, 1, 5,  95, 4.30, 0),
    ('Bài tập CSDL có lời giải - Tuần 3',                       'https://drive.google.com/file/d/bt_csdl_t3',            'approved', 5, 1, 2, 210, 4.80, 0),
    ('Đề thi CSDL HK1 2023-2024 + Đáp án',                     'https://drive.google.com/file/d/de_thi_csdl_hk1_2024',  'approved', 5, 1, 4, 342, 4.90, 0),
    ('Tóm tắt lý thuyết CSDL - Ôn thi cuối kỳ',                'https://drive.google.com/file/d/tomtat_csdl',           'approved', 6, 1, 6,  87, 4.20, 0),
    ('Đề thi CSDL HK2 2022-2023 (chưa có đáp án)',             'https://drive.google.com/file/d/de_thi_csdl_hk2_2023',  'approved', 7, 1, 3,  56, 3.70, 1),

    -- CNTT - Lập trình Java (subject_id=2)
    ('Tài liệu Java cơ bản - Oracle Official',                  'https://docs.oracle.com/javase/tutorial/',              'approved', 2, 2, 8,  76, 4.00, 0),
    ('Bài tập Java OOP có giải - 50 bài',                       'https://drive.google.com/file/d/bt_java_oop',           'approved', 5, 2, 2, 189, 4.70, 0),
    ('Slide JavaFX - Xây dựng giao diện Desktop',               'https://drive.google.com/file/d/slide_javafx',          'approved', 3, 2, 5,  63, 4.10, 0),
    ('Đề thi Java cuối kỳ 2023 + Đáp án chi tiết',             'https://drive.google.com/file/d/de_thi_java_2023',      'approved', 6, 2, 4, 278, 4.85, 0),

    -- CNTT - Cấu trúc dữ liệu (subject_id=3)
    ('Slide CTDL - Cây nhị phân và ứng dụng',                   'https://drive.google.com/file/d/slide_ctdl_tree',       'approved', 2, 3, 5,  54, 4.20, 0),
    ('Bài tập CTDL - Graph & Sorting Algorithms',               'https://drive.google.com/file/d/bt_ctdl_graph',         'approved', 7, 3, 2, 112, 4.50, 0),
    ('Đề thi CTDL giữa kỳ 2024',                               'https://drive.google.com/file/d/de_thi_ctdl_gk2024',    'pending',  8, 3, 3,   0, 0.00, 0),

    -- CNTT - Mạng máy tính (subject_id=4)
    ('Tài liệu tham khảo Mạng - Computer Networking Kurose',    'https://drive.google.com/file/d/ref_mmt_kurose',        'approved', 4, 4, 8,  45, 4.00, 0),
    ('Đề thi Mạng máy tính HK1 2023',                          'https://drive.google.com/file/d/de_thi_mmt_hk1',        'approved', 5, 4, 3,  98, 4.30, 0),

    -- Kinh tế vi mô (subject_id=7)
    ('Slide Kinh tế vi mô - Chương 1 đến 5',                   'https://drive.google.com/file/d/slide_ktvm',            'approved', 3, 7, 5,  67, 3.90, 0),
    ('Đề thi Kinh tế vi mô - Bộ 5 đề thi thử',                'https://drive.google.com/file/d/de_thi_ktvm',           'approved', 9, 7, 3, 134, 4.40, 0),
    ('Bài tập Kinh tế vi mô có lời giải',                      'https://drive.google.com/file/d/bt_ktvm',               'approved', 10,7, 2,  89, 4.20, 0),

    -- Giải tích 1 (subject_id=14)
    ('Lý thuyết Giải tích 1 - Đầy đủ',                         'https://drive.google.com/file/d/lt_giaich1',           'approved', 4,14, 1,  72, 4.10, 0),
    ('Đề thi Giải tích 1 tổng hợp 10 năm',                     'https://drive.google.com/file/d/de_thi_gt1',           'approved', 5,14, 4, 305, 4.95, 0),

    -- Tài liệu đang chờ duyệt (pending) - để test chức năng admin
    ('Đồ án CSDL - Hệ thống quản lý thư viện',                 'https://drive.google.com/file/d/doan_csdl_thuvien',    'pending',  6, 1, 7,   0, 0.00, 0),
    ('Slide Lập trình Web - HTML CSS JS cơ bản',                'https://drive.google.com/file/d/slide_web_basic',      'pending',  8, 5, 5,   0, 0.00, 0),

    -- Tài liệu bị từ chối (rejected) - để test
    ('Tài liệu vi phạm bản quyền (test rejected)',              'https://drive.google.com/file/d/vi_pham',              'rejected', 13,1, 8,   0, 0.00, 3),

    -- Tài liệu bị ẩn (hidden) - để test
    ('Tài liệu bị ẩn do nhiều report (test hidden)',            'https://drive.google.com/file/d/hidden_doc',           'hidden',   11,3, 2,  12, 2.00, 5);

-- =======================================================================
-- 6. DOWNLOADS (Lịch sử tải)
-- =======================================================================
INSERT INTO downloads (user_id, material_id, download_date) VALUES
    -- sv_an (user_id=5) tải nhiều tài liệu
    (5,  1,  NOW() - INTERVAL '10 days'),
    (5,  2,  NOW() - INTERVAL '9 days'),
    (5,  3,  NOW() - INTERVAL '8 days'),
    (5,  4,  NOW() - INTERVAL '7 days'),
    (5, 10,  NOW() - INTERVAL '5 days'),
    (5, 20,  NOW() - INTERVAL '3 days'),

    -- sv_binh (user_id=6)
    (6,  3,  NOW() - INTERVAL '12 days'),
    (6,  4,  NOW() - INTERVAL '11 days'),
    (6,  8,  NOW() - INTERVAL '6 days'),
    (6, 15,  NOW() - INTERVAL '4 days'),

    -- sv_chi (user_id=7)
    (7,  4,  NOW() - INTERVAL '15 days'),
    (7,  5,  NOW() - INTERVAL '14 days'),
    (7, 10,  NOW() - INTERVAL '10 days'),
    (7, 12,  NOW() - INTERVAL '8 days'),

    -- sv_dung (user_id=8)
    (8,  1,  NOW() - INTERVAL '20 days'),
    (8,  7,  NOW() - INTERVAL '18 days'),
    (8, 11,  NOW() - INTERVAL '2 days'),

    -- sv_em (user_id=9)
    (9, 16,  NOW() - INTERVAL '7 days'),
    (9, 17,  NOW() - INTERVAL '6 days'),
    (9, 18,  NOW() - INTERVAL '5 days'),

    -- sv_phong (user_id=10)
    (10, 17, NOW() - INTERVAL '3 days'),
    (10, 18, NOW() - INTERVAL '2 days'),
    (10, 19, NOW() - INTERVAL '1 day'),
    (10, 20, NOW()),

    -- sv_giang (user_id=11)
    (11,  4, NOW() - INTERVAL '30 days'),
    (11, 10, NOW() - INTERVAL '25 days'),
    (11, 20, NOW() - INTERVAL '10 days'),

    -- giảng viên cũng tải
    (3,  1, NOW() - INTERVAL '5 days'),
    (4, 16, NOW() - INTERVAL '3 days');

-- =======================================================================
-- 7. RATINGS (Đánh giá và bình luận)
-- rating_score: 1 đến 5 | UNIQUE (user_id, material_id)
-- =======================================================================
INSERT INTO ratings (user_id, material_id, rating_score, comment, rating_date) VALUES
    -- Đánh giá tài liệu CSDL (material_id=1)
    (5,  1, 5, 'Slide rất chi tiết, dễ hiểu, cảm ơn thầy!',              NOW() - INTERVAL '9 days'),
    (6,  1, 4, 'Nội dung tốt nhưng cần thêm ví dụ thực tế.',              NOW() - INTERVAL '8 days'),
    (7,  1, 5, 'Tuyệt vời, giúp mình hiểu rõ phần tổng quan.',           NOW() - INTERVAL '7 days'),

    -- Đánh giá bài tập CSDL (material_id=3)
    (5,  3, 5, 'Bài tập có lời giải rất chi tiết, cực kỳ hữu ích!',     NOW() - INTERVAL '7 days'),
    (6,  3, 5, 'Mình làm hết bộ này và đã qua môn, cảm ơn bạn nhiều!',  NOW() - INTERVAL '5 days'),
    (7,  3, 4, 'Tài liệu hay, một số bài giải hơi tắt.',                 NOW() - INTERVAL '4 days'),
    (8,  3, 5, 'Rất hữu ích cho việc ôn thi!',                           NOW() - INTERVAL '3 days'),

    -- Đánh giá đề thi CSDL (material_id=4)
    (5,  4, 5, 'Đề thi sát với đề thật, có đáp án rõ ràng!',            NOW() - INTERVAL '6 days'),
    (6,  4, 5, 'Mình dùng tài liệu này để ôn và được 9 điểm 😄',        NOW() - INTERVAL '4 days'),
    (7,  4, 4, 'Đề thi khá khó nhưng có đáp án chi tiết nên ổn.',       NOW() - INTERVAL '3 days'),
    (9,  4, 5, 'Cực kỳ hữu ích!',                                        NOW() - INTERVAL '2 days'),

    -- Đánh giá bài tập Java (material_id=8)
    (5,  8, 5, 'Bộ 50 bài tập OOP rất bài bản, học Java cần có ngay!',  NOW() - INTERVAL '4 days'),
    (6,  8, 4, 'Tốt, nhưng một số bài chưa có giải thích.',             NOW() - INTERVAL '3 days'),
    (11, 8, 5, 'Mình luyện hết bộ này trước khi thi, rất ổn!',          NOW() - INTERVAL '2 days'),

    -- Đánh giá đề thi Java (material_id=10)
    (7, 10, 5, 'Đề thi sát với chương trình học, đáp án chi tiết!',     NOW() - INTERVAL '3 days'),
    (8, 10, 5, 'Quá hữu ích luôn!',                                      NOW() - INTERVAL '2 days'),

    -- Đánh giá bài tập CTDL (material_id=12)
    (7, 12, 4, 'Bài tập hay, cần thêm phần dynamic programming.',        NOW() - INTERVAL '5 days'),
    (8, 12, 5, 'Graph và sorting đầy đủ, rất ổn!',                       NOW() - INTERVAL '3 days'),

    -- Đánh giá tài liệu Kinh tế (material_id=17)
    (9, 17, 4, 'Bộ đề thi thử khá sát đề thật.',                        NOW() - INTERVAL '5 days'),
    (10,17, 5, 'Tuyệt! Mình ôn 5 đề này và thi được 8.5.',              NOW() - INTERVAL '3 days'),

    -- Đánh giá đề thi Giải tích (material_id=20)
    (5, 20, 5, 'Bộ đề 10 năm đầy đủ nhất mình từng thấy!',             NOW() - INTERVAL '2 days'),
    (10,20, 5, 'Không thể tốt hơn, cảm ơn người đã chia sẻ!',          NOW() - INTERVAL '1 day'),

    -- Đánh giá thấp - tài liệu kém chất lượng (material_id=6)
    (9,  6, 3, 'Đề thi nhưng không có đáp án, hơi tiếc.',               NOW() - INTERVAL '10 days'),
    (10, 6, 4, 'Đề khó, cần thêm đáp án.',                              NOW() - INTERVAL '8 days');

-- =======================================================================
-- 8. BOOKMARKS (Yêu thích)
-- =======================================================================
INSERT INTO bookmarks (user_id, material_id, created_at) VALUES
    -- sv_an bookmark
    (5,  3, NOW() - INTERVAL '8 days'),
    (5,  4, NOW() - INTERVAL '7 days'),
    (5, 10, NOW() - INTERVAL '5 days'),
    (5, 20, NOW() - INTERVAL '3 days'),

    -- sv_binh bookmark
    (6,  4, NOW() - INTERVAL '11 days'),
    (6,  8, NOW() - INTERVAL '6 days'),
    (6, 17, NOW() - INTERVAL '2 days'),

    -- sv_chi bookmark
    (7,  4, NOW() - INTERVAL '14 days'),
    (7, 12, NOW() - INTERVAL '8 days'),
    (7,  5, NOW() - INTERVAL '5 days'),

    -- sv_dung bookmark
    (8,  3, NOW() - INTERVAL '15 days'),
    (8, 10, NOW() - INTERVAL '3 days'),

    -- sv_em bookmark
    (9, 16, NOW() - INTERVAL '6 days'),
    (9, 17, NOW() - INTERVAL '5 days'),
    (9, 18, NOW() - INTERVAL '4 days'),

    -- sv_phong bookmark
    (10, 18, NOW() - INTERVAL '2 days'),
    (10, 20, NOW() - INTERVAL '1 day'),

    -- sv_giang bookmark
    (11,  4, NOW() - INTERVAL '20 days'),
    (11,  8, NOW() - INTERVAL '10 days');

-- =======================================================================
-- 9. REPORTS (Báo cáo vi phạm)
-- status: 'pending', 'processed'
-- =======================================================================
INSERT INTO reports (user_id, material_id, reason, status, report_date) VALUES
    -- Report tài liệu đề thi không có đáp án (material_id=6)
    (9,  6, 'Tài liệu thiếu đáp án, tiêu đề ghi nhầm là "có đáp án".', 'pending',   NOW() - INTERVAL '9 days'),

    -- Report tài liệu vi phạm bản quyền (material_id=23)
    (5, 23, 'Tài liệu vi phạm bản quyền của nhà xuất bản.', 'pending',    NOW() - INTERVAL '5 days'),
    (6, 23, 'Sách scan lậu, không được phép chia sẻ.',       'pending',    NOW() - INTERVAL '4 days'),
    (7, 23, 'Nội dung vi phạm bản quyền.',                   'processed',  NOW() - INTERVAL '3 days'),

    -- Report tài liệu bị ẩn (material_id=24 - đã bị ẩn do nhiều report)
    (5, 24, 'Nội dung không liên quan đến môn học.',          'processed',  NOW() - INTERVAL '20 days'),
    (6, 24, 'Tài liệu chứa nội dung không phù hợp.',         'processed',  NOW() - INTERVAL '18 days'),
    (7, 24, 'Spam, không phải tài liệu học tập.',             'processed',  NOW() - INTERVAL '15 days'),
    (8, 24, 'Không đúng môn học như tiêu đề.',                'processed',  NOW() - INTERVAL '12 days'),
    (9, 24, 'Vi phạm nội quy cộng đồng.',                    'processed',  NOW() - INTERVAL '10 days');

-- =======================================================================
-- KIỂM TRA DỮ LIỆU SAU KHI SEED
-- =======================================================================
SELECT 'categories'  AS bang, COUNT(*) AS so_luong FROM categories
UNION ALL
SELECT 'departments' AS bang, COUNT(*) AS so_luong FROM departments
UNION ALL
SELECT 'users'       AS bang, COUNT(*) AS so_luong FROM users
UNION ALL
SELECT 'subjects'    AS bang, COUNT(*) AS so_luong FROM subjects
UNION ALL
SELECT 'materials'   AS bang, COUNT(*) AS so_luong FROM materials
UNION ALL
SELECT 'downloads'   AS bang, COUNT(*) AS so_luong FROM downloads
UNION ALL
SELECT 'ratings'     AS bang, COUNT(*) AS so_luong FROM ratings
UNION ALL
SELECT 'bookmarks'   AS bang, COUNT(*) AS so_luong FROM bookmarks
UNION ALL
SELECT 'reports'     AS bang, COUNT(*) AS so_luong FROM reports;
