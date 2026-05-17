-- Thử chuyển trạng thái từ 'Pending' sang 'Completed'
UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 104;

-- OLD đại diện cho trạng thái hiện tại đang nằm trong Database.
-- Quy tắc là "Nếu dữ liệu đã là Completed thì không cho sửa".
-- Trigger cũ lại đi kiểm tra NEW.status = 'Completed'
-- nghĩa là cứ hễ ai định chuyển trạng thái thành 'Completed' thì nó chặn lại ngay

DROP TRIGGER IF EXISTS PreventStatusRevert;

DELIMITER //
-- 3. Tạo lại Trigger với logic bảo vệ dữ liệu cũ (OLD)
CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Nếu trạng thái hiện tại trong CSDL đã là 'Completed'
    IF OLD.status = 'Completed' THEN
        -- Chặn đứng mọi hành vi chỉnh sửa
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Hồ sơ này đã đóng sổ (Completed). Tuyệt đối không được phép thay đổi dữ liệu!';
    END IF;
END //

DELIMITER ;