create database Ex06;
use Ex06;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    comments_count INT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users (username) VALUES
('alice'),
('bob');

INSERT INTO posts (user_id, content) VALUES
(1, 'Bài viết đầu tiên của Alice'),
(2, 'Bài viết của Bob');

START TRANSACTION;

INSERT INTO comments (post_id, user_id, content)
VALUES (1, 2, 'Bài viết hay quá!');  

UPDATE posts
SET comments_count = comments_count + 1
WHERE post_id = 1;

COMMIT;

SELECT * FROM comments;
SELECT post_id, comments_count FROM posts;

START TRANSACTION;

INSERT INTO comments (post_id, user_id, content)
VALUES (999, 1, 'Test lỗi rollback');

UPDATE posts
SET comments_count = comments_count + 1
WHERE post_id = 999;

ROLLBACK;

SELECT * FROM comments;
SELECT post_id, comments_count FROM posts;

DELIMITER $$

CREATE PROCEDURE add_comment(
    IN p_post_id INT,
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Lỗi: Không thể thêm bình luận. Giao dịch đã bị ROLLBACK.' AS message;
    END;

    START TRANSACTION;

    INSERT INTO comments (post_id, user_id, content)
    VALUES (p_post_id, p_user_id, p_content);

    UPDATE posts
    SET comments_count = comments_count + 1
    WHERE post_id = p_post_id;

    COMMIT;
    SELECT 'Bình luận thành công!' AS message;

END$$

DELIMITER ;

CALL add_comment(1, 2, 'Bài này rất hữu ích!'); 
CALL add_comment(999, 1, 'Test lỗi');         
