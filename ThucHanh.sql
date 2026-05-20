CREATE DATABASE telecom_maintenance_system;

USE telecom_maintenance_system;

CREATE TABLE telecom_towers (
    tower_id INT PRIMARY KEY,
    tower_name VARCHAR(100) NOT NULL,
    serial_number VARCHAR(50) UNIQUE,
    location_zone VARCHAR(50) NOT NULL,
    commission_date DATE,
    CHECK (commission_date < CURRENT_DATE)
);

CREATE TABLE engineers (
    engineer_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    skill_level VARCHAR(20) NOT NULL,
    phone_number VARCHAR(20) UNIQUE,
    safety_rating DECIMAL(2,1) DEFAULT 5.0,
    CHECK (safety_rating BETWEEN 0.0 AND 5.0)
);

CREATE TABLE maintenance_orders (
    order_id INT PRIMARY KEY,
    tower_id INT,
    engineer_id INT,
    scheduled_time DATETIME NOT NULL,
    operation_cost DECIMAL(12,2),
    order_status ENUM('Assigned', 'Executed', 'Aborted'),
    CHECK (operation_cost > 0),
    FOREIGN KEY (tower_id) REFERENCES telecom_towers(tower_id),
    FOREIGN KEY (engineer_id) REFERENCES engineers(engineer_id)
);

CREATE TABLE technical_logs (
    log_id INT PRIMARY KEY,
    order_id INT,
    hardware_status VARCHAR(255) NOT NULL,
    bandwidth_cap VARCHAR(50) NOT NULL,
    action_taken TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES maintenance_orders(order_id)
);

CREATE TABLE incident_reports (
    incident_id INT PRIMARY KEY,
    log_id INT,
    engineer_id INT,
    reported_time DATETIME NOT NULL,
    root_cause TEXT,
    FOREIGN KEY (log_id) REFERENCES technical_logs(log_id),
    FOREIGN KEY (engineer_id) REFERENCES engineers(engineer_id)
);

INSERT INTO telecom_towers VALUES
(1, 'Trạm Đông Đô', 'SN-9901-X', 'Zone A', '1999-12-03'),
(2, 'Trạm Tây Sơn', 'SN-9902-Y', 'Zone B', '1996-11-25'),
(3, 'Trạm Nam Hải', 'SN-9903-Z', 'Zone C', '2001-07-08'),
(4, 'Trạm Bắc Bình', 'SN-9904-W', 'Zone A', '1998-01-19'),
(5, 'Trạm Trung Trung', 'SN-9905-V', 'Zone D', '2000-09-30');

INSERT INTO engineers VALUES
(1, 'KS. Nguyễn Văn Hải', 'Bậc 5', '0931112223', 4.8),
(2, 'KS. Trần Thu Hà', 'Bậc 4', '0932223334', 5.0),
(3, 'KS. Lê Quốc Tuấn', 'Bậc 6', '0933334445', 4.6),
(4, 'KS. Phạm Minh Châu', 'Bậc 3', '0934445556', 4.9),
(5, 'KS. Hoàng Gia Bảo', 'Bậc 5', '0935556667', 4.7);

INSERT INTO maintenance_orders VALUES
(7001, 1, 1, '2024-05-20 08:00:00', 200000, 'Assigned'),
(7002, 2, 2, '2024-05-20 09:30:00', 250000, 'Executed'),
(7003, 3, 3, '2024-05-20 10:15:00', 300000, 'Assigned'),
(7004, 4, 5, '2024-05-21 07:00:00', 350000, 'Executed'),
(7005, 5, 4, '2024-05-21 08:45:00', 220000, 'Aborted');

INSERT INTO technical_logs VALUES
(8001, 7002, 'Nhiệt độ cao', '150 Mbps', 'Xả tải, tra keo tản nhiệt', '2024-05-20 10:00:00'),
(8002, 7004, 'Sụt nguồn nhẹ', '300 Mbps', 'Đấu nối lại lốc nguồn phụ', '2024-05-21 08:00:00'),
(8003, 7001, 'Nhiễu tần số', '100 Mbps', 'Cấu hình lại bộ lọc sóng', '2024-05-20 09:00:00'),
(8004, 7003, 'Suy hao quang', '200 Mbps', 'Thay mới dây nhảy quang', '2024-05-20 11:00:00'),
(8005, 7005, 'Lỗi cổng chào', '0 Mbps', 'Không xử lý do lệnh hủy', '2024-05-21 09:00:00');

INSERT INTO incident_reports VALUES
(1, 8003, 1, '2024-05-20 09:05:00', 'Đã kiểm tra xung đột tần số'),
(2, 8001, 2, '2024-05-20 10:05:00', 'Hoàn tất cấu hình phần cứng'),
(3, 8004, 3, '2024-05-20 11:10:00', 'Phát hiện đứt cáp ngầm nhẹ'),
(4, 8002, 5, '2024-05-21 08:10:00', 'Đạt độ ổn định công suất'),
(5, 8005, 4, '2024-05-21 09:05:00', 'Trạm dừng hoạt động ngoại cảnh');

UPDATE maintenance_orders mo
JOIN telecom_towers tt
ON mo.tower_id = tt.tower_id
SET mo.operation_cost = mo.operation_cost * 1.1
WHERE mo.order_status = 'Executed'
AND YEAR(tt.commission_date) < 2000;

DELETE FROM incident_reports
WHERE reported_time < '2024-05-20';

SELECT full_name, skill_level, safety_rating
FROM engineers
WHERE safety_rating > 4.7
OR skill_level = 'Bậc 4';

SELECT tower_name, serial_number
FROM telecom_towers
WHERE commission_date BETWEEN '1998-01-01' AND '2001-12-31'
AND serial_number LIKE 'SN-990%';

SELECT order_id, scheduled_time, operation_cost
FROM maintenance_orders
ORDER BY operation_cost DESC
LIMIT 2 OFFSET 2;

SELECT 
    tt.tower_name,
    e.full_name,
    e.skill_level,
    mo.operation_cost,
    mo.scheduled_time
FROM maintenance_orders mo
JOIN telecom_towers tt
ON mo.tower_id = tt.tower_id
JOIN engineers e
ON mo.engineer_id = e.engineer_id;

SELECT 
    e.full_name,
    SUM(mo.operation_cost) AS total_cost
FROM engineers e
JOIN maintenance_orders mo
ON e.engineer_id = mo.engineer_id
WHERE mo.order_status = 'Executed'
GROUP BY e.engineer_id, e.full_name
HAVING SUM(mo.operation_cost) > 500000;

SELECT engineer_id, full_name, safety_rating
FROM engineers
WHERE safety_rating = (
    SELECT MAX(safety_rating)
    FROM engineers
);

CREATE INDEX idx_order_status_cost
ON maintenance_orders(order_status, operation_cost);

CREATE VIEW vw_engineer_summary AS
SELECT
    e.full_name,
    COUNT(mo.order_id) AS total_orders,
    SUM(mo.operation_cost) AS total_cost
FROM engineers e
JOIN maintenance_orders mo
ON e.engineer_id = mo.engineer_id
WHERE mo.order_status <> 'Aborted'
GROUP BY e.engineer_id, e.full_name;

DELIMITER $$

CREATE TRIGGER trg_after_update_order
AFTER UPDATE ON maintenance_orders
FOR EACH ROW
BEGIN
    DECLARE v_log_id INT;

    IF NEW.order_status = 'Executed'
    AND OLD.order_status <> 'Executed' THEN

        SELECT log_id
        INTO v_log_id
        FROM technical_logs
        WHERE order_id = NEW.order_id
        LIMIT 1;

        INSERT INTO incident_reports (
            incident_id,
            log_id,
            engineer_id,
            reported_time,
            root_cause
        )
        VALUES (
            (SELECT IFNULL(MAX(incident_id),0) + 1 FROM incident_reports),
            v_log_id,
            NEW.engineer_id,
            NOW(),
            'System check completed'
        );

    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_after_insert_order
AFTER INSERT ON maintenance_orders
FOR EACH ROW
BEGIN
    IF NEW.order_status = 'Executed' THEN

        UPDATE engineers
        SET safety_rating = LEAST(safety_rating + 0.1, 5.0)
        WHERE engineer_id = NEW.engineer_id;

    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE check_engineer_budget(
    IN p_engineer_id INT,
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE v_total DECIMAL(12,2);

    SELECT IFNULL(SUM(operation_cost),0)
    INTO v_total
    FROM maintenance_orders
    WHERE engineer_id = p_engineer_id
    AND order_status = 'Executed';

    IF v_total > 1000000 THEN
        SET p_message = 'High budget management';

    ELSEIF v_total = 1000000 THEN
        SET p_message = 'Target budget met';

    ELSE
        SET p_message = 'Normal status';

    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE reassign_engineer(
    IN p_order_id INT,
    IN p_new_engineer_id INT
)
BEGIN
    DECLARE v_log_id INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    UPDATE maintenance_orders
    SET engineer_id = p_new_engineer_id
    WHERE order_id = p_order_id;

    SELECT log_id
    INTO v_log_id
    FROM technical_logs
    WHERE order_id = p_order_id
    LIMIT 1;

    INSERT INTO incident_reports (
        incident_id,
        log_id,
        engineer_id,
        reported_time,
        root_cause
    )
    VALUES (
        (SELECT IFNULL(MAX(incident_id),0) + 1 FROM incident_reports),
        v_log_id,
        p_new_engineer_id,
        NOW(),
        'Engineer reassigned due to emergency'
    );

    COMMIT;
END$$

DELIMITER ;