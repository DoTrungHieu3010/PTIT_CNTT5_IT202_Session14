create database Ex05;
use Ex05;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    posts_count INT DEFAULT 0
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

INSERT INTO users (username) VALUES 
('alice'),
('bob');

SELECT * FROM users;

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (1, 'Đây là bài viết đầu tiên của Alice');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 1;

COMMIT;

SELECT * FROM posts;
SELECT * FROM users;

START TRANSACTION;

INSERT INTO posts (user_id, content)
VALUES (999, 'Bài viết với user không tồn tại');

UPDATE users
SET posts_count = posts_count + 1
WHERE user_id = 999;

ROLLBACK;

SELECT * FROM posts;
SELECT * FROM users;
