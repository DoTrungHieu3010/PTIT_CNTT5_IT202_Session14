create database Ex03;
use Ex03;

DELIMITER $$

CREATE PROCEDURE pay_salary(IN p_emp_id INT)
BEGIN
    DECLARE v_salary DECIMAL(10,2);
    DECLARE v_balance DECIMAL(15,2);
    DECLARE v_bank_error BOOLEAN DEFAULT FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Có lỗi xảy ra. Giao dịch đã được ROLLBACK.' AS message;
    END;

    START TRANSACTION;

    SELECT salary 
    INTO v_salary
    FROM employees
    WHERE emp_id = p_emp_id;

    IF v_salary IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Nhân viên không tồn tại!';
    END IF;

    SELECT balance 
    INTO v_balance
    FROM company_funds
    LIMIT 1
    FOR UPDATE;

    IF v_balance < v_salary THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quỹ công ty không đủ tiền để trả lương!';
    END IF;

    UPDATE company_funds
    SET balance = balance - v_salary;

    INSERT INTO payroll (emp_id, salary, pay_date)
    VALUES (p_emp_id, v_salary, CURDATE());

    IF p_emp_id = 3 THEN
        SET v_bank_error = TRUE;
    END IF;

    IF v_bank_error = TRUE THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi hệ thống ngân hàng. Giao dịch đã bị hủy!';
    END IF;

    COMMIT;
    SELECT 'Trả lương thành công!' AS message;

END$$

DELIMITER ;

CALL pay_salary(1);

SELECT * FROM company_funds;

SELECT * FROM payroll;
