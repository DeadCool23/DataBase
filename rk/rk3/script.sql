-- Задание №1
CREATE DATABASE rk3;
 
CREATE TABLE satellite (
id SERIAL PRIMARY KEY,
name VARCHAR(100) NOT NULL,
start_date DATE NOT NULL,
country VARCHAR(50) NOT NULL
);
 
INSERT INTO satellite (name, start_date, country)
VALUES
('Спутник-1', '2050-01-01', 'Россия'),
('ШиЦзян-16-02', '2049-12-01', 'Китай');
 
CREATE TABLE flight (
id SERIAL PRIMARY KEY,
satellite_id INT REFERENCES satellite(id),
launch_time TIME NOT NULL,
launch_date DATE NOT NULL,
week_day VARCHAR(20) NOT NULL,
type INT CHECK (type IN (0, 1))
);
 
INSERT INTO flight (satellite_id, launch_time, launch_date, week_day, type)
VALUES
(1, '9:00:00', '2050-05-11', 'Среда', 1),
(1, '23:05:00', '2051-06-14', 'Среда', 0),
(1, '23:50:00', '2051-10-10', 'Вторник', 1),
(2, '15:15:00', '2050-05-11', 'Среда', 1),
(1, '12:15:00', '2052-01-01', 'Понедельник', 0);
 
-- План запроса №1
-- Описание на естественном языке
-- Запрос ищет идентификаторы космических аппаратов (спутников), 
-- для которых существует как минимум 5 полётов (записей в таблице flight).
 
-- EXPLAIN
SELECT satellite_id
FROM flight
GROUP BY satellite_id
HAVING COUNT(*) >= 5;
 
-- План запроса №2
-- Описание на естественном языке
-- Запрос находит пары космических аппаратов (спутников), 
-- которые принадлежат одной и той же стране. 
-- При этом исключаются дублирующиеся и одинаковые пары.
 
-- EXPLAIN
SELECT s1.id AS satellite1_id, s2.id AS satellite2_id
FROM satellite s1
JOIN satellite s2
ON s1.country = s2.country
WHERE s1.id < s2.id;
 
-- ========================================
-- Задание №2
 
-- Запрос №1
SELECT country
FROM satellite s
JOIN flight f ON s.id = f.satellite_id
WHERE EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM s.start_date) > 80
AND f.launch_date <= CURRENT_DATE
AND f.type = 1
AND NOT EXISTS (
SELECT 1
FROM flight f2
WHERE f2.satellite_id = s.id
AND f2.type = 0
AND f2.launch_date >= s.start_date
)
GROUP BY s.country
HAVING COUNT(s.id) = (SELECT COUNT(*) FROM satellite WHERE country = s.country);
 
-- Запрос №2
SELECT s.name
FROM satellite s
JOIN flight f1 ON s.id = f1.satellite_id
WHERE f1.launch_date < DATE(EXTRACT(YEAR FROM CURRENT_DATE) || '-09-01')
AND f1.type = 1
AND EXISTS (
SELECT 1
FROM flight f2
WHERE f2.satellite_id = s.id
AND f2.launch_date > DATE(EXTRACT(YEAR FROM CURRENT_DATE) || '-12-31')
AND f2.type = 0
)
AND NOT EXISTS (
SELECT 1
FROM flight f3
WHERE f3.satellite_id = s.id
AND f3.launch_date BETWEEN DATE(EXTRACT(YEAR FROM CURRENT_DATE) || '-09-01') AND DATE(EXTRACT(YEAR FROM CURRENT_DATE) || '-12-31')
)
GROUP BY s.name
 
-- Запрос №3
SELECT s.name, MAX(f.launch_date) AS last_arrival
FROM satellite s
JOIN flight f ON s.id = f.satellite_id
WHERE f.type = 0
AND f.launch_date BETWEEN (EXTRACT(YEAR FROM CURRENT_DATE) - 1 || '-01-01')::DATE AND (EXTRACT(YEAR FROM CURRENT_DATE) - 1 || '-12-31')::DATE -- Прилет в прошлом году
GROUP BY s.name
ORDER BY last_arrival DESC
LIMIT 1;