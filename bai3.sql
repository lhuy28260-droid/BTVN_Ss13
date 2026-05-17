-- log_id: Khóa chính, tự động tăng.
-- medicine_id: Mã thuốc bị thay đổi giá.
-- old_price: Giá cũ (lấy từ OLD.price).
-- new_price: Giá mới (lấy từ NEW.price).
-- change_type: Trạng thái ('TĂNG GIÁ' hoặc 'GIẢM GIÁ').
-- price_diff: Số tiền chênh lệch tuyệt đối.
-- changed_at: Thời điểm ghi log (mặc định hiện tại).

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18, 2),
    new_price DECIMAL(18, 2),
    change_type VARCHAR(20),
    price_diff DECIMAL(18, 2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

DELIMITER //

CREATE TRIGGER trg_AfterPriceUpdate
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    --  Kiểm tra tính hợp lệ của giá mới (Phải > 0)
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
        
    --  Chỉ xử lý nếu giá thực sự có sự thay đổi
    ELSEIF NEW.price <> OLD.price THEN
        -- Khai báo biến tạm để tính toán
        SET @diff = ABS(NEW.price - OLD.price);
        SET @type = CASE 
                        WHEN NEW.price > OLD.price THEN 'TĂNG GIÁ'
                        ELSE 'GIẢM GIÁ'
                    END;

        -- Ghi dữ liệu vào bảng nhật ký
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_diff)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, @type, @diff);
        
    END IF;
END //

DELIMITER ;