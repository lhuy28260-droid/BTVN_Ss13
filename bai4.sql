-- Số lượng Trigger: Cần 02 Trigger.
-- Một cho sự kiện INSERT (khi thêm lịch mới).
-- Một cho sự kiện UPDATE (khi dời lịch hoặc đổi trạng thái).
-- Thời điểm kích hoạt: Bắt buộc là BEFORE. 
-- Mệnh đề truy vấn (WHERE) cốt lõi:
-- Kiểm tra trùng doctor_id và appointment_date
-- Ngoại lệ 1: Chỉ xét những lịch không phải là 'Cancelled'.
-- Ngoại lệ 2 (Dành cho Update): Phải loại trừ chính bản ghi đang sửa (appointment_id <> NEW.appointment_id) để không tự "đấm" chính mình.

DELIMITER //

CREATE TRIGGER trg_CheckDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    -- Kiểm tra sự tồn tại của một lịch khác trùng giờ, trùng bác sĩ và chưa bị hủy
    IF EXISTS (
        SELECT 1 FROM Appointments 
        WHERE doctor_id = NEW.doctor_id 
          AND appointment_date = NEW.appointment_date 
          AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //


-- 2. Trigger kiểm soát khi CẬP NHẬT lịch khám (UPDATE)
CREATE TRIGGER trg_CheckDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Chỉ kiểm tra nếu người dùng thay đổi Ngày giờ hoặc thay đổi Bác sĩ hoặc phục hồi lịch bị hủy
    -- Thỏa mãn Ngoại lệ 2: appointment_id <> NEW.appointment_id
    IF EXISTS (
        SELECT 1 FROM Appointments 
        WHERE doctor_id = NEW.doctor_id 
          AND appointment_date = NEW.appointment_date 
          AND status <> 'Cancelled'
          AND appointment_id <> NEW.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

-- Thành công: Chèn một bác sĩ khác hoặc giờ khác
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status) 
VALUES (1, 1, '2026-05-20 09:00:00', 'Pending');

-- Bị chặn & Báo lỗi: Trùng bác sĩ 1 và trùng giờ 08:00
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status) 
VALUES (2, 1, '2026-05-20 08:00:00', 'Pending');

-- Bước 1: Hủy lịch cũ của bác sĩ 1 lúc 08:00
UPDATE Appointments SET status = 'Cancelled' WHERE doctor_id = 1 AND appointment_date = '2026-05-20 08:00:00';

-- Bước 2: Chèn lịch mới vào đúng giờ đó -> Thành công
INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status) 
VALUES (3, 1, '2026-05-20 08:00:00', 'Pending');

-- Thành công: Chuyển từ 'Pending' sang 'Completed' mà không bị báo trùng với chính nó
UPDATE Appointments SET status = 'Completed' 
WHERE doctor_id = 1 AND appointment_date = '2026-05-20 08:00:00' AND patient_id = 3;