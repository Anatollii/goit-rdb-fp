-- 1

CREATE SCHEMA pandemic;

USE pandemic;

DROP TABLE IF EXISTS infectious_cases_raw;

CREATE TABLE infectious_cases_raw (
    Entity TEXT,
    Code TEXT,
    Year TEXT,
    Number_yaws TEXT,
    polio_cases TEXT,
    cases_guinea_worm TEXT,
    Number_rabies TEXT,
    Number_malaria TEXT,
    Number_hiv TEXT,
    Number_tuberculosis TEXT,
    Number_smallpox TEXT,
    Number_cholera_cases TEXT
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/infectious_cases.csv'
INTO TABLE infectious_cases_raw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT COUNT(*) AS total_rows
FROM infectious_cases_raw;

SELECT 
    Entity,
    Code,
    Year,
    COUNT(*) AS cnt
FROM infectious_cases_raw
GROUP BY Entity, Code, Year
HAVING COUNT(*) > 1;

-- 2

CREATE TABLE entities (
entity_id INT AUTO_INCREMENT PRIMARY KEY,
entity TEXT,
code VARCHAR(10)
);

INSERT INTO entities (entity, code)
SELECT DISTINCT Entity, Code
FROM infectious_cases_raw;


CREATE TABLE infectious_cases (
case_id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    Year INT,
    Number_yaws TEXT,
    polio_cases TEXT,
    cases_guinea_worm TEXT,
    Number_rabies TEXT,
    Number_malaria TEXT,
    Number_hiv TEXT,
    Number_tuberculosis TEXT,
    Number_smallpox TEXT,
    Number_cholera_cases TEXT,
    FOREIGN KEY (entity_id) REFERENCES entities(entity_id)
);

INSERT INTO infectious_cases (
    entity_id,
    Year,
    Number_yaws,
    polio_cases,
    cases_guinea_worm,
    Number_rabies,
    Number_malaria,
    Number_hiv,
    Number_tuberculosis,
    Number_smallpox,
    Number_cholera_cases
)
SELECT
    e.entity_id,
    CAST(r.Year AS UNSIGNED),
    r.Number_yaws,
    r.polio_cases,
    r.cases_guinea_worm,
    r.Number_rabies,
    r.Number_malaria,
    r.Number_hiv,
    r.Number_tuberculosis,
    r.Number_smallpox,
    r.Number_cholera_cases
FROM infectious_cases_raw r
JOIN entities e
    ON r.Entity = e.entity
   AND r.Code = e.code;
   
SELECT COUNT(*) FROM infectious_cases;


-- 3


WITH rabies_num AS (
    SELECT
        ic.entity_id,
        e.entity,
        e.code,
        CAST(ic.Number_rabies AS DECIMAL(12,6)) AS rabies_num
    FROM infectious_cases ic
    JOIN entities e
        ON ic.entity_id = e.entity_id
    WHERE ic.Number_rabies <> ''
      AND ic.Number_rabies IS NOT NULL
)
SELECT
    entity_id,
    entity,
    code,
    AVG(rabies_num) AS avg_rabies,
    MIN(rabies_num) AS min_rabies,
    MAX(rabies_num) AS max_rabies,
    SUM(rabies_num) AS sum_rabies
FROM rabies_num
GROUP BY entity_id, entity, code
ORDER BY avg_rabies DESC
LIMIT 10;

-- 4

WITH TemproralDates AS (
	SELECT
		CASE_id,
        Entity_id,
        Year,
        MAKEDATE(YEAR, 1) as Full_date,
        CURDATE() as Now_date
	FROM infectious_cases
)

SELECT 
	Case_id, 
    Entity_id, 
    Year, 
    Full_date,
    Now_date,
    DATEDIFF(Now_date, Full_date) as Diff_date
FROM TemproralDates;


SELECT 
    Year,
    MAKEDATE(Year, 1) AS Full_date,
    CURDATE() AS Now_date,
    TIMESTAMPDIFF(YEAR, MAKEDATE(Year, 1), CURDATE()) AS Diff_years
    
FROM infectious_cases;


-- 5

DELIMITER //
CREATE FUNCTION Diff_date(input_year INT)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
	DECLARE result INT;
    SET result = TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE());
    RETURN result;
END //

DELIMITER ;

SELECT
	Year,
    Diff_date(Year) as diff_years
FROM infectious_cases;


