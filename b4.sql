CREATE DATABASE clinic_payment_system;
USE clinic_payment_system;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100),
    total_debt DECIMAL(18,2)
);


CREATE TABLE wallets (
    wallet_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    balance DECIMAL(18,2),
    status VARCHAR(20),

    FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
);

CREATE TABLE payment_transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    payment_amount DECIMAL(18,2),
    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    transaction_status VARCHAR(50),

    FOREIGN KEY (patient_id)
    REFERENCES patients(patient_id)
);

INSERT INTO patients(patient_name, total_debt)
VALUES
('John Smith', 500000),
('Emma Brown', 300000),
('Michael Lee', 800000),
('Sophia Wilson', 200000),
('Daniel Taylor', 100000);


INSERT INTO wallets(patient_id, balance, status)
VALUES
(1, 700000, 'Active'),
(2, 100000, 'Active'),
(3, 900000, 'Inactive'),
(4, 50000, 'Active'),
(5, 1000000, 'Active');

INSERT INTO payment_transactions(
    patient_id,
    payment_amount,
    transaction_status
)
VALUES
(1, 100000, 'Success'),
(2, 50000, 'Success'),
(3, 200000, 'Failed'),
(4, 30000, 'Success'),
(5, 150000, 'Success');


DELIMITER //

CREATE PROCEDURE ProcessWalletPayment (
	IN p_patient_id INT,
    IN p_payment DEC(18,2),
    OUT messages TEXT
)
proc: BEGIN
	DECLARE v_balance DEC(18,2);
    DECLARE v_status VARCHAR(20);
    
    IF (p_payment <= 0) THEN
        SET messages = 'Thất bại: Số tiền thanh toán không hợp lệ';
        LEAVE proc;
    END IF;
    START TRANSACTION;
    
    SELECT balance, status
    INTO v_balance, v_status
    FROM wallets 
    WHERE patient_id = p_patient_id;
    
    
    IF ( p_payment > v_balance ) THEN
		ROLLBACK;
		SET messages = 'Thất bại: Số dư ví không đủ';	
        LEAVE proc;
	END IF;
    
    UPDATE wallets 
    SET balance = balance - p_payment
    WHERE patient_id = p_patient_id;
    
    UPDATE patients
    SET total_debt = total_debt - p_payment
    WHERE patient_id = p_patient_id;
    
    COMMIT;
    SET messages = 'Giao dịch thành công!';

END //

DELIMITER ;

-- Hợp lệ
CALL ProcessWalletPayment(1,3000,@msg);
SELECT @msg;

-- Giao dịch âm
CALL ProcessWalletPayment(1,-3000,@msg);
SELECT @msg;

-- Số dư không đủ
CALL ProcessWalletPayment(1,30000000,@msg);
SELECT @msg;