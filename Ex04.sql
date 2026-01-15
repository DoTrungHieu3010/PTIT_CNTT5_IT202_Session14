CREATE database Ex04;
use Ex04;

DELIMITER $$

CREATE PROCEDURE enroll_course(
    IN p_student_name VARCHAR(50),
    IN p_course_name VARCHAR(100)
)
BEGIN
    DECLARE v_student_id INT;
    DECLARE v_course_id INT;
    DECLARE v_seats INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Có lỗi xảy ra. Giao dịch đã bị ROLLBACK.' AS message;
    END;

    START TRANSACTION;

    SELECT student_id
    INTO v_student_id
    FROM students
    WHERE student_name = p_student_name
    LIMIT 1;

    IF v_student_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không tìm thấy sinh viên!';
    END IF;

    SELECT course_id, available_seats
    INTO v_course_id, v_seats
    FROM courses
    WHERE course_name = p_course_name
    LIMIT 1
    FOR UPDATE;

    IF v_course_id IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không tìm thấy môn học!';
    END IF;

    IF v_seats > 0 THEN

        INSERT INTO enrollments (student_id, course_id)
        VALUES (v_student_id, v_course_id);

        UPDATE courses
        SET available_seats = available_seats - 1
        WHERE course_id = v_course_id;

        COMMIT;
        SELECT 'Đăng ký học phần thành công!' AS message;

    ELSE
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Môn học đã hết chỗ!';
    END IF;

END$$

DELIMITER ;

CALL enroll_course('Nguyễn Văn An', 'Lập trình C');

CALL enroll_course('Trần Thị Ba', 'Cơ sở dữ liệu');

SELECT * FROM enrollments;

SELECT * FROM courses;
