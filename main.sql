-- Створення таблиці entities
CREATE TABLE entities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_name VARCHAR(255) NOT NULL,
    code VARCHAR(10)
);

-- Створення таблиці infectious_cases_normalized
CREATE TABLE infectious_cases_normalized (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    year INT NOT NULL,
    number_yaws FLOAT,
    polio_cases FLOAT,
    cases_guinea_worm FLOAT,
    number_rabies FLOAT,
    number_malaria FLOAT,
    number_hiv FLOAT,
    number_tuberculosis FLOAT,
    number_smallpox FLOAT,
    number_cholera_cases FLOAT,
    FOREIGN KEY (entity_id) REFERENCES entities(id)
);

-- Заповнення таблиці entities унікальними значеннями
INSERT INTO entities (entity_name, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases;

-- Заповнення таблиці infectious_cases_normalized з даними з таблиці infectious_cases
INSERT INTO infectious_cases_normalized (
    entity_id, year, number_yaws, polio_cases, cases_guinea_worm, number_rabies, 
    number_malaria, number_hiv, number_tuberculosis, number_smallpox, number_cholera_cases
)
SELECT 
    e.id, 
    i.Year,
    NULLIF(i.Number_yaws, '') + 0,
    NULLIF(i.polio_cases, '') + 0,
    NULLIF(i.cases_guinea_worm, '') + 0,
    NULLIF(i.Number_rabies, '') + 0,
    NULLIF(i.Number_malaria, '') + 0,
    NULLIF(i.Number_hiv, '') + 0,
    NULLIF(i.Number_tuberculosis, '') + 0,
    NULLIF(i.Number_smallpox, '') + 0,
    NULLIF(i.Number_cholera_cases, '') + 0
FROM infectious_cases i
JOIN entities e 
    ON i.Entity = e.entity_name AND (i.Code = e.code OR (i.Code IS NULL AND e.code IS NULL));


-- Перевірка кількості записів у таблиці infectious_cases
SELECT COUNT(*) AS total_records FROM infectious_cases;

-- Для кожної унікальної комбінації Entity та Code або їх id порахуйте середнє, мінімальне, максимальне значення та суму для атрибута Number_rabies.
SELECT 
    e.entity_name,
    e.code,
    ROUND(AVG(ic.number_rabies), 2) AS avg_rabies,
    MIN(ic.number_rabies) AS min_rabies,
    MAX(ic.number_rabies) AS max_rabies,
    SUM(ic.number_rabies) AS total_rabies
FROM infectious_cases_normalized ic
JOIN entities e ON ic.entity_id = e.id
WHERE ic.number_rabies IS NOT NULL
GROUP BY e.entity_name, e.code
ORDER BY avg_rabies DESC
LIMIT 10;

-- Для оригінальної або нормованої таблиці для колонки Year побудуйте з використанням вбудованих SQL-функцій:
-- атрибут, що створює дату першого січня відповідного року,
-- атрибут, що дорівнює поточній даті,
-- атрибут, що дорівнює різниці в роках двох вищезгаданих колонок.
SELECT 
    ic.id,
    ic.year,
    STR_TO_DATE(CONCAT(ic.year, '-01-01'), '%Y-%m-%d') AS first_january_date,
    CURDATE() AS today_date,
    TIMESTAMPDIFF(
        YEAR, 
        STR_TO_DATE(CONCAT(ic.year, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    ) AS year_difference
FROM infectious_cases_normalized ic
LIMIT 20;

-- Створіть і використайте функцію, що будує такий же атрибут, як і в попередньому завданні: функція має приймати на вхід значення року, а повертати різницю в роках між поточною датою та датою, створеною з атрибута року (1996 рік → ‘1996-01-01’).
CREATE FUNCTION pandemic.year_diff_from_year(input_year INT)
RETURNS INT
DETERMINISTIC
RETURN TIMESTAMPDIFF(
    YEAR,
    STR_TO_DATE(CONCAT(input_year, '-01-01'), '%Y-%m-%d'),
    CURDATE()
);

-- Використання створеної функції для отримання різниці в роках між поточною датою та датою, створеною з атрибута року.
SELECT 
    ic.id,
    ic.year,
    pandemic.year_diff_from_year(ic.year) AS years_difference
FROM infectious_cases_normalized ic
LIMIT 20;