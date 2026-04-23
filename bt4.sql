/* =============================================================================
BÀI TẬP 4: GIẢI QUYẾT KHỦNG HOẢNG NÂNG CẤP DỮ LIỆU SỐ ĐIỆN THOẠI
=============================================================================

1. PHÂN TÍCH & ĐỀ XUẤT GIẢI PHÁP:
   - Giải pháp 1: Dùng lệnh ALTER TABLE trực tiếp để đổi kiểu dữ liệu.
   - Giải pháp 2: Tạo cột mới (VARCHAR), copy dữ liệu qua, rồi xóa cột cũ.

2. SO SÁNH & LỰA CHỌN:
   + Giải pháp 1: 
     - Ưu: Code cực ngắn, nhanh với bảng nhỏ.
     - Nhược: Với 2 triệu dòng, nó sẽ "khóa" bảng (Table Lock) rất lâu, làm sập ứng dụng.
   + Giải pháp 2:
     - Ưu: An toàn, không làm gián đoạn hệ thống đang vận hành.
     - Nhược: Tốn bộ nhớ gấp đôi tạm thời và viết code phức tạp hơn.

=> LỰA CHỌN: Giải pháp 1 (kèm tối ưu) để thực thi nhanh gọn nhưng phải tắt Safe Mode.
=============================================================================
*/

-- BƯỚC 1: Chọn database làm việc
CREATE DATABASE IF NOT EXISTS bai_tap_4;
USE bai_tap_4;

-- BƯỚC 2: Giả lập bảng USERS có sẵn 2 triệu dòng (Để có cái mà sửa)
CREATE TABLE IF NOT EXISTS USERS (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50),
    Phone INT 
);

-- BƯỚC 3: TẮT CHẾ ĐỘ BẢO VỆ (Để tránh lỗi 1175 khi cập nhật hàng loạt)
SET SQL_SAFE_UPDATES = 0;

-- BƯỚC 4: THỰC THI THAY ĐỔI CẤU TRÚC (DDL)
-- Đổi kiểu dữ liệu từ INT sang VARCHAR(15) để chứa được số 0 ở đầu
ALTER TABLE USERS 
MODIFY COLUMN Phone VARCHAR(15) NOT NULL;

-- BƯỚC 5: CẬP NHẬT DỮ LIỆU (DML)
-- Gắn lại số 0 vào đầu những số điện thoại bị mất số 0
UPDATE USERS 
SET Phone = CONCAT('0', Phone) 
WHERE Phone NOT LIKE '0%';

-- BƯỚC 6: BẬT LẠI CHẾ ĐỘ BẢO VỆ
SET SQL_SAFE_UPDATES = 1;

/* CHỐT GIẢI PHÁP: 
Lệnh duy nhất giải quyết dứt điểm là ALTER TABLE kết hợp với UPDATE. 
Hệ thống sẽ hoạt động bình thường ngay sau khi lệnh hoàn tất.
*/