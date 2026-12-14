-- Run on the RESTORED instance
USE w4d1;
SELECT @@hostname AS rds_host, DATABASE() AS db;
SELECT id, name, email, age FROM users ORDER BY id;
SELECT COUNT(*) AS user_count FROM users;
