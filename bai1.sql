-- Xóa (DROP) trigger cũ đang bị lỗi logic
DROP TRIGGER IF EXISTS PreventPastAppointments;

DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Kiểm tra nếu ngày hẹn MỚI (NEW) nhỏ hơn thời điểm hiện tại
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Không thể dời lịch khám về một thời điểm trong quá khứ!';
    END IF;
END //

DELIMITER ;