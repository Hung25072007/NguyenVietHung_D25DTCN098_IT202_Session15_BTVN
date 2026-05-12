CREATE DATABASE ArmyManagement;
USE ArmyManagement;

CREATE TABLE UNITS (
	unit_id INT PRIMARY KEY,
    unit_name VARCHAR(100) NOT NULL,
    location  VARCHAR(100) NOT NULL,
    commander_name  VARCHAR(150) NOT NULL
);

CREATE TABLE SOLDIERS (
	soldier_id INT PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    rank_level VARCHAR(100),
    unit_id INT,
    phone_number INT UNIQUE,
    birth_date DATE,
    FOREIGN KEY(unit_id) REFERENCES UNITS(unit_id)
);

CREATE TABLE MISSIONS (
	mission_id  INT PRIMARY KEY,
    mission_name VARCHAR(100) NOT NULL,
    start_date DATE,
    budget INT CHECK (budget >= 0),
    status ENUM('Planned', 'Ongoing', 'Completed')
);

CREATE TABLE ASSIGNMENTS (
	assignment_id  INT PRIMARY KEY,
    soldier_id INT,
    mission_id INT,
    role VARCHAR(100) NOT NULL,
    assigned_date DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY(soldier_id) REFERENCES SOLDIERS(soldier_id),
    FOREIGN KEY(mission_id) REFERENCES MISSIONS(mission_id)
);

CREATE TABLE TRAINING_LOG (
	log_id INT PRIMARY KEY,
    soldier_id INT,
    activity_name VARCHAR(200),
    result_score INT CHECK(0.0 >= result_score <= 10.0) DEFAULT 5.0,
    log_date DATE,
    FOREIGN KEY(soldier_id) REFERENCES SOLDIERS(soldier_id)
);

INSERT INTO UNITS(unit_id,unit_name,location,commander_name)
VALUES
(1, 'Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
(2, 'Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
(3, 'Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
(4, 'Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
(5, 'Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

INSERT INTO SOLDIERS(soldier_id,full_name,rank_level,phone_number,unit_id,birth_date)
VALUES
(101, 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
(102, 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
(103, 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
(104, 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
(105, 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');

INSERT INTO MISSIONS(mission_id,mission_name,start_date,budget,status)
VALUES
(501, 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');

INSERT INTO ASSIGNMENTS(assignment_id,soldier_id,mission_id,role,assigned_date)
VALUES
(1, 101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
(2, 102, 501, 'Trinh sát', '2024-01-01'),
(3, 103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
(4, 104, 504, 'Pháo thủ', '2024-03-20'),
(5, 105, 505, 'Tuần tra viên', '2024-02-15');

INSERT INTO TRAINING_LOG(log_id,soldier_id,activity_name,result_score,log_date)
VALUES
(1, 101, 'Bắn súng AK47', 9.5, '2024-01-10'),
(2, 102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
(3, 103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
(4, 104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
(5, 105, 'Bơi sinh tồn', 7.0, '2024-03-01');

-- 1. Tăng budget (ngân sách) thêm 15% cho các nhiệm vụ có trạng thái Ongoing và có ngân sách dưới 500,000,000.
UPDATE MISSIONS 
SET budget = budget * 1.15
WHERE status = 'Ongoing' AND budget < 500000000;

-- 2. Xóa các nhật ký huấn luyện (training_log) có điểm result_score dưới 3.0 và ghi nhận trước năm 2024.
DELETE FROM TRAINING_LOG
WHERE result_score  < 3.0 AND log_date < '2024-01-01';

-- 3. Liệt kê full_name, rank_level và unit_id của các quân nhân có cấp bậc là "Thượng úy" hoặc thuộc đơn vị có ID là 1.
SELECT full_name, rank_level,unit_id FROM SOLDIERS
WHERE rank_level = 'Thượng úy' OR unit_id = 1;

-- 4. Liệt kê các nhiệm vụ có ngân sách từ 100tr đến 500tr và tên nhiệm vụ bắt đầu bằng chữ "Chiến dịch".
SELECT mission_id,mission_name,budget FROM MISSIONS
WHERE budget BETWEEN 1000000000 AND 5000000000 AND mission_name LIKE 'Chiến dịch%';

-- 5. Hiển thị danh sách quân nhân sắp xếp theo ngày sinh tăng dần, chỉ lấy 3 người ở trang thứ 2 (sử dụng LIMIT, OFFSET).
SELECT * FROM SOLDIERS
ORDER BY birth_date ASC
LIMIT 3 OFFSET 2;

-- 6. Hiển thị danh sách gồm: Họ tên quân nhân, Tên đơn vị, Tên nhiệm vụ và Vai trò của quân nhân đó trong nhiệm vụ.
SELECT s.full_name, u.unit_name, m.mission_name, a.role FROM SOLDIERS s
JOIN UNITS u ON s.unit_id = u.unit_id
JOIN ASSIGNMENTS a ON s.soldier_id = a.soldier_id
JOIN MISSIONS m ON a.mission_id = m.mission_id;

-- 7. Thống kê tổng ngân sách các nhiệm vụ Completed theo từng đơn vị (hiển thị Tên đơn vị và Tổng ngân sách), chỉ lấy đơn vị có tổng trên 1 tỷ.
SELECT u.unit_name AS tennhiemvu, SUM(m.budget) as tongngansach FROM UNITS u
JOIN SOLDIERS s ON u.unit_id = s.unit_id
JOIN ASSIGNMENTS a ON s.soldier_id = a.soldier_id
JOIN MISSIONS m ON a.mission_id = m.mission_id
WHERE m.status = 'Completed'
GROUP BY u.unit_id, u.unit_name
HAVING SUM(m.budget) > 1000000000;

-- 8. Tìm quân nhân có điểm trung bình huấn luyện (result_score) cao nhất trong toàn quân.
SELECT s.soldier_id, s.full_name, s.rank_level, s.unit_id, AVG(t.result_score) AS avg_score
FROM SOLDIERS s 
JOIN TRAINING_LOG t 
ON t.soldier_id = s.soldier_id
GROUP BY s.soldier_id, s.full_name, s.rank_level, s.unit_id
ORDER BY avg_score DESC
LIMIT 1;

-- 9. Tạo Index trên bảng SOLDIERS cho cột full_name và rank_level để tối ưu tìm kiếm.
CREATE INDEX soldiers_name_rank 
ON SOLDIERS (full_name, rank_level);

-- 10. Tạo một View tên vw_UnitSummary hiển thị: Tên đơn vị, Số lượng quân nhân thuộc đơn vị đó, và Số nhiệm vụ đơn vị đó đang tham gia.
CREATE VIEW vw_UnitSummary AS (
	SELECT unit_name, 
    COUNT(s.soldier_id) AS soluongquannhan,
    COUNT(a.mission_id) AS sonhiemvuthamgia
    FROM UNITS u
    LEFT JOIN SOLDIERS s ON u.unit_id = s.unit_id
	LEFT JOIN ASSIGNMENTS a ON s.soldier_id = a.soldier_id
	GROUP BY u.unit_id, u.unit_name
);

-- 11. Viết Trigger: Khi một nhiệm vụ được cập nhật sang trạng thái Completed, tự động ghi vào training_log một bản ghi cho tất cả quân nhân tham gia nhiệm vụ đó với nội dung "Mission Accomplished".
DELIMITER // 
CREATE TRIGGER after_update_status
AFTER UPDATE ON MISSIONS
FOR EACH ROW
BEGIN

END
// DEIMITER ;

-- 13. Viết SP nhận vào soldier_id. Nếu quân nhân đó có điểm huấn luyện trung bình > 8.0 thì trả về "Excellent", từ 5.0 - 8.0 trả về "Good", dưới 5.0 trả về "Need Training".
DELIMITER //
CREATE PROCEDURE sp_diemhuanluyen (
	IN p_soldier_id INT,
    OUT p_thongbao VARCHAR(100)
)
BEGIN
	DECLARE v_avg_score DECIMAL(4,2);
    
    SELECT AVG(result_score) INTO v_avg_score FROM TRAINING_LOG 
    WHERE soldier_id = p_soldier_id;
    
    IF v_avg_score > 8.0 THEN
		SET p_thongbao = "Excellent";
	ELSEIF v_avg_score >= 5.0 AND v_avg_score <= 8.0 THEN
		SET p_thongbao = "Good";
	ELSE 
		SET p_thongbao = "Need Training";
	END IF;
END
// DELIMITER ;