-- Склад магазина. Заполните пропуски <ВПИШИТЕ ...> и выполните:
-- docker exec -i shopdb mysql -p<пароль> shop < queries.sql

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  price INT
);

INSERT INTO products (name, price) VALUES
  ('хлеб', 40),
  ('молоко', 80),
  ('сыр', 350),
  ('<ВПИШИТЕ свой товар>', <ВПИШИТЕ цену числом>);

-- ВПИШИТЕ условие так, чтобы вывелись только товары дешевле 100:
SELECT name, price FROM products WHERE price <ВПИШИТЕ условие>;
