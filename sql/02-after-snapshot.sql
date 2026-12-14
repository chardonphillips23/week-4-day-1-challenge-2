-- Run on the ORIGINAL instance after the snapshot: this row should NOT appear in the restored copy
USE w4d1;
INSERT INTO users (name, email, age) VALUES ('Grace Hopper', 'grace@example.com', 85);
SELECT id, name FROM users ORDER BY id;
