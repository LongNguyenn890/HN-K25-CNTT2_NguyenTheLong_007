CREATE DATABASE clinicdb;
USE clinicdb;

CREATE TABLE Patients (
	patient_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    gender VARCHAR(10) NOT NULL,
    date_of_birth DATE NOT NULL
);

DELIMITER //
CREATE TRIGGER chk_date
BEFORE INSERT
ON Patients
FOR EACH ROW
BEGIN
	IF NEW.date_of_birth > CURRENT_DATE()
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: Ngay sinh phai nho hon ngay sinh hien tai';
	END IF;
END
// DELIMITER ;

CREATE TABLE Doctors (
	doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(50) NOT NULL,
    specialty VARCHAR(50) NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    rating DECIMAL(2,1) CHECK (rating BETWEEN 0 AND 5) DEFAULT 5
);

CREATE TABLE Appointments (
	appointment_id INT PRIMARY KEY,
    patient_id INT,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    doctor_id INT,
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    appointment_time DATETIME NOT NULL,
    fee DECIMAL(10,2) CHECK(fee > 0),
    status VARCHAR(15) CHECK (status IN ('Booked', 'Completed', 'Cancelled'))
);

CREATE TABLE Medical_Records (
	record_id INT PRIMARY KEY,
    appointment_id INT,
    FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id),
    symptoms VARCHAR(100) NOT NULL,
    diagnosis VARCHAR(100) NOT NULL,
    prescription TEXT,
    record_date DATETIME DEFAULT (CURRENT_TIMESTAMP())
);


CREATE TABLE Visit_Log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    record_id INT,
    FOREIGN KEY (record_id) REFERENCES Medical_Records(record_id),
    doctor_id INT,
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id),
    log_time DATETIME NOT NULL,
    note TEXT
);

INSERT INTO Patients (full_name, phone_number, gender, date_of_birth)
VALUES
	('Nguyen Thi Lan', '0901234567', 'Female', '1999-12-03'),
    ('Tran Van Minh', '0902345678', 'Male', '1996-11-25'),
    ('Le Hoai Phuong', '0913456789', 'Female', '2001-07-08'),
    ('Pham Duc Anh' , '0984567890', 'Male', '1998-01-19'),
    ('Hoang Ngoc Mai', '0975678901', 'Female', '2000-09-30');
    
INSERT INTO Doctors (full_name, specialty, phone_number, rating)
VALUES
	('BS.Nguyen Van Hai', 'Noi', '0931112223', 4.8),
    ('BS.Tran Thu Ha', 'Nhi', '0932223334', 5),
    ('BS.Le Quoc Tuan', 'Ngoai', '0933334445', 4.6),
    ('BS.Pham Minh Chau', 'Da lieu', '0934445556', 4.9),
    ('BS.Hoang Gia Bao', 'Tim mach', '0935556667', 4.7);
    
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_time, fee, status)
VALUES
	(7001, 1, 1, '2024-05-20 08:00', 200000, 'Booked'),
    (7002, 2, 2, '2024-05-20 09:30', 250000, 'Completed'),
    (7003, 3, 3, '2024-05-20 10:15', 300000, 'Booked'),
    (7004, 4, 5, '2024-05-21 07:00', 350000, 'Completed'),
    (7005, 5, 4, '2024-05-21 08:45', 220000, 'Cancelled');
    
INSERT INTO Medical_Records (record_id, appointment_id, symptoms, diagnosis, prescription, record_date)
VALUES
		(8001, 7002, 'Sốt cao, ho', 'Viêm họng', 'Paracetamol + siro ho', '2024-05-20 10:00'),
		(8002, 7004, 'Đau ngực nhẹ', 'Theo dõi tim mạch', 'Vitamin + tái khám', '2024-05-21 08:00'),
        (8003, 7001, 'Đau bụng', 'Rối loạn tiêu hóa', 'Men tiêu hóa', '2024-05-20 09:00'),
        (8004, 7003, 'Đau vai gáy', 'Căng cơ', 'Giảm đau + Nghỉ', '2024-05-20 11:00'),
        (8005, 7005, 'Ngứa da', 'Dị ứng', 'Bôi thuốc ngoài da', '2024-05-21 09:00');
        
INSERT INTO Visit_Log (record_id, doctor_id, log_time, note)
VALUES
	(8003, 1, '2024-05-20 09:05', 'Đã khám lần đầu'),
    (8001, 2, '2024-05-20 10:05', 'Hoàn tất khám'),
    (8004, 3, '2024-05-20 11:10', 'Tư vấn vật lý trị liệu'),
    (8002, 5, '2024-05-21 08:11', 'Hướng dẫn tái khám'),
    (8005, 4, '2024-05-21 09:05', 'Bệnh nhân hủy hẹn');
    
-- Viết câu lệnh tăng 10% phí khám cho các phiếu hẹn thỏa mãn đồng thời:
-- Có trạng thái Completed
-- Thuộc bệnh nhân có năm sinh < 2000
UPDATE Appointments
SET fee = fee * 1.1
WHERE status = 'Completed' AND patient_id IN (
	SELECT patient_id
    FROM Patients
    WHERE YEAR(date_of_birth) < '2000'
);

-- Viết câu lệnh xóa các bản ghi trong visit_log thỏa mãn:
-- Có log_time trước ngày 20/05/2024
DELETE FROM Visit_Log
WHERE DATE(log_time) < '2024-05-20';

-- Viết câu lệnh xóa các bản ghi trong visit_log thỏa mãn: Có log_time trước ngày 20/05/2024
SELECT full_name, specialty, rating
FROM Doctors
WHERE rating > 4.7 OR specialty LIKE 'Nhi';

--  Liệt kê các thông tin bệnh nhân gồm full_name và phone_number của những bệnh nhân có ngày sinh trong khoảng từ 1998-01-01 đến 2001-12-31 và số điện thoại bắt đầu bằng “090”.
SELECT full_name, phone_number
FROM Patients
WHERE (date_of_birth BETWEEN '1998-01-01' AND '2001-12-31') AND phone_number LIKE '090%';

-- Liệt kê các phiếu hẹn gồm appointment_id, appointment_time và fee, trong đó danh sách được sắp xếp theo fee giảm dần và chỉ hiển thị 2 phiếu ở trang thứ hai
SELECT appointment_id, appointment_time, fee
FROM Appointments
ORDER BY fee DESC
LIMIT 2 OFFSET 2;

-- Liệt kê các thông tin khám gồm họ tên bệnh nhân, họ tên bác sĩ, chuyên khoa, phí khám và thời điểm hẹn khám, với dữ liệu được lấy từ các bảng liên quan trong hệ thống
SELECT p.full_name AS patient_name, d.full_name AS doctor_name, d.specialty, a.fee, a.appointment_time
FROM Patients p
JOIN Appointments a ON a.patient_id = p.patient_id
JOIN Doctors d ON d.doctor_id = a.doctor_id;

-- Liệt kê các thông tin bác sĩ gồm họ tên bác sĩ và tổng phí khám mà bác sĩ đó đã thực hiện (chỉ tính phiếu Completed), chỉ hiển thị những bác sĩ có tổng phí lớn hơn 500.000
SELECT d.full_name , SUM(fee)
FROM Doctors d
JOIN Appointments a ON a.doctor_id = d.doctor_id
WHERE a.status = 'Completed'
GROUP BY a.doctor_id;

--  Liệt kê các thông tin bác sĩ gồm doctor_id, full_name và rating của những bác sĩ có điểm đánh giá cao nhất
SELECT doctor_id, full_name, rating
FROM Doctors
WHERE rating = (
	SELECT MAX(rating)
    FROM Doctors
);

-- Tạo một chỉ mục trên bảng appointments dựa trên hai thông tin là trạng thái hẹn khám và phí khám nhằm phục vụ việc tối ưu truy vấn
CREATE INDEX idx_status_fee ON Appointments(status, fee);

-- Tạo một khung nhìn dữ liệu hiển thị họ tên bác sĩ, tổng số phiếu hẹn mà bác sĩ đã nhận và tổng doanh thu phí khám mà bác sĩ đó mang lại, trong đó không tính các phiếu bị hủy
CREATE VIEW vw_total_fee_of_doctor AS
	SELECT d.full_name, COUNT(a.appointment_id) AS appointment_quantity, SUM(a.fee) AS total_fee
    FROM Doctors d
    JOIN Appointments a ON d.doctor_id = a.doctor_id
    GROUP BY a.doctor_id;

-- Viết một trigger sao cho khi trạng thái của một phiếu hẹn trong bảng appointments được cập nhật sang giá trị Completed thì hệ thống tự động thêm một bản ghi mới vào bảng visit_log với các thông tin sau:
-- appointment_id/record_id: hồ sơ tương ứng của phiếu vừa cập nhật
-- doctor_id: bác sĩ của phiếu hẹn
-- note: Visit completed
-- log_time: thời gian hiện tại của hệ thống
DROP TRIGGER IF EXISTS trg_insert_visit_log;
DELIMITER //
CREATE TRIGGER trg_insert_visit_log
AFTER UPDATE
ON Appointments
FOR EACH ROW
BEGIN
	DECLARE v_record_id INT;
    SELECT record_id INTO v_record_id
    FROM Medical_Records
    WHERE appointment_id = OLD.appointment_id;
    
	IF NEW.status = 'Completed'
    THEN
	INSERT INTO Visit_Log (record_id, doctor_id, note, log_time)
	VALUES
		(v_record_id, OLD.doctor_id, 'Visit Completed', CURRENT_TIMESTAMP());
	END IF;
END
// DELIMITER ;

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 7001;

-- Viết một trigger sao cho khi thêm mới một bản ghi vào bảng appointments có trạng thái Completed thì hệ thống tự động tăng điểm đánh giá của bác sĩ tương ứng trong bảng doctors thêm 0.1, nhưng đảm bảo điểm đánh giá không vượt quá 5.0
DROP TRIGGER IF EXISTS trg_increase_rating;
DELIMITER //
CREATE TRIGGER trg_increase_rating
AFTER INSERT 
ON Appointments
FOR EACH ROW
BEGIN
	DECLARE v_rating DECIMAL(2,1);
    
    SELECT Rating INTO v_rating
    FROM Doctors
    WHERE doctor_id = NEW.doctor_id;
    
	IF NEW.status = 'Completed'
    THEN
		UPDATE Doctors
        SET rating = rating + 0.1
        WHERE doctor_id = NEW.doctor_id;
        
        IF v_rating > 5
        THEN 
			SET v_rating = 5;
		END IF;
	END IF;
	
END
// DELIMITER ;

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_time, fee, status)
VALUES
	(7008, 5, 1, CURRENT_TIMESTAMP(),250000,'Completed');
    
--  Viết một stored procedure nhận vào mã bác sĩ và trả về một thông báo kết quả, trong đó:
-- Nếu tổng phí khám Completed của bác sĩ > 1,000,000 thì trả về High revenue.
-- Nếu bằng nhau thì trả về Target met.
-- Nếu nhỏ hơn thì trả về Normal.

DELIMITER //
CREATE PROCEDURE sp_compare_revenue(
	IN p_doctor_id INT,
    OUT message VARCHAR(50)
)
BEGIN
	DECLARE v_total_fee DECIMAL(10,2);
    SELECT SUM(fee) INTO v_total_fee
    FROM appointments
    WHERE doctor_id = p_doctor_id AND status = 'Completed'
    GROUP BY doctor_id;
    
    IF v_total_fee > 1000000
    THEN 
		SET message = 'High revenue';
	ELSEIF v_total_fee = 1000000
	THEN
		SET message = 'Target met';
	ELSE
		SET message = 'Normal';
	END IF;
END
// DELIMITER ;

CALL sp_compare_revenue(1, @message);
SELECT @message; 


