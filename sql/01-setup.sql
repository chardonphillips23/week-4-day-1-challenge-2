-- Week 4 Day 1 Challenge 2: database operations on RDS MySQL
CREATE DATABASE IF NOT EXISTS w4d1;
USE w4d1;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    age INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (name, email, age) VALUES
('Alice Johnson', 'alice@example.com', 28),
('Bob Smith', 'bob@example.com', 34),
('Carol Davis', 'carol@example.com', 22),
('David Wilson', 'david@example.com', 31),
('Eve Brown', 'eve@example.com', 26);

UPDATE users SET age = 30 WHERE name = 'Alice Johnson';
DELETE FROM users WHERE name = 'Eve Brown';
INSERT INTO users (name, email, age) VALUES ('Frank Miller', 'frank@example.com', 45);

SELECT @@hostname AS rds_host, VERSION() AS mysql_version, DATABASE() AS db;
SELECT id, name, email, age FROM users ORDER BY id;
SELECT COUNT(*) AS user_count, ROUND(AVG(age),1) AS avg_age FROM users;
