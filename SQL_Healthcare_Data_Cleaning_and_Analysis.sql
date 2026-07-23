SELECT * FROM healthcare_data;

-- 	AGE -- 
SELECT COUNT(*) FROM healthcare_data WHERE Age = 'nan';

UPDATE healthcare_data
SET Age = NULL
WHERE Age = 'nan';


SELECT DISTINCT Age
FROM healthcare_data
WHERE Age NOT REGEXP '^[0-9]+$';

UPDATE healthcare_data
SET Age = '40'
WHERE Age = 'forty';

SELECT DISTINCT Age
FROM healthcare_data
WHERE Age NOT REGEXP '^[0-9]+$';

ALTER TABLE healthcare_data
MODIFY COLUMN Age INT;




-- GENDER--
SELECT DISTINCT Gender FROM healthcare_data;




-- CONDITION --
SELECT DISTINCT `Condition` FROM healthcare_data;

SELECT * FROM healthcare_data WHERE `Condition` = 'None';

UPDATE healthcare_data
SET `Condition` = NULL
WHERE `Condition` = 'None';

SELECT COUNT(*) FROM healthcare_data
WHERE `Condition` IS NULL AND Medication = 'NONE';





-- MEDICATION --
UPDATE healthcare_data
SET Medication = NULL
WHERE Medication = 'NONE';

SELECT DISTINCT Medication FROM healthcare_data;





-- VISIT DATE -- 
SELECT DISTINCT `Visit Date` FROM healthcare_data
ORDER BY `Visit Date`;

ALTER TABLE healthcare_data ADD COLUMN Visit_Date_Clean DATE;

UPDATE healthcare_data
SET Visit_Date_Clean = CASE
    WHEN `Visit Date` REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$' 
        THEN STR_TO_DATE(`Visit Date`, '%m/%d/%Y')
    WHEN `Visit Date` REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$' 
        THEN STR_TO_DATE(`Visit Date`, '%m-%d-%Y')
    WHEN `Visit Date` REGEXP '^[0-9]{4}\\.[0-9]{2}\\.[0-9]{2}$' 
        THEN STR_TO_DATE(`Visit Date`, '%Y.%m.%d')
    WHEN `Visit Date` REGEXP '^[0-9]{4}/[0-9]{2}/[0-9]{2}$' 
        THEN STR_TO_DATE(`Visit Date`, '%Y/%m/%d')
    WHEN `Visit Date` REGEXP '^[A-Za-z]+ [0-9]{1,2}, [0-9]{4}$' 
        THEN STR_TO_DATE(`Visit Date`, '%M %e, %Y')
    ELSE NULL
END;

SELECT `Visit Date`, Visit_Date_Clean 
FROM healthcare_data 
WHERE Visit_Date_Clean IS NULL AND `Visit Date` IS NOT NULL;

ALTER TABLE healthcare_data DROP COLUMN `Visit Date`;
ALTER TABLE healthcare_data CHANGE Visit_Date_Clean Visit_Date DATE;





-- BLOOD PRESSURE -- 
SELECT DISTINCT `Blood Pressure` from healthcare_data;

UPDATE healthcare_data
SET `Blood Pressure` = NULL
WHERE `Blood Pressure` = 'NaN';

SELECT DISTINCT Cholesterol from healthcare_data;

UPDATE healthcare_data
SET Cholesterol = NULL
WHERE Cholesterol = 'NaN';

ALTER TABLE healthcare_data
MODIFY COLUMN Cholesterol INT;





-- EMAIL -- 
SELECT DISTINCT Email FROM healthcare_data;

UPDATE healthcare_data
SET Email = NULL
WHERE Email = 'nan' OR Email = '';





-- PHONE NUMBER -- 

SELECT DISTINCT `Phone Number` from healthcare_data;

UPDATE healthcare_data
SET `Phone Number` = NULL
WHERE `Phone Number` = 'nan' OR `Phone Number` = '';

SELECT DISTINCT `Phone Number` from healthcare_data;

SELECT COUNT(*) FROM healthcare_data WHERE `Phone Number` IS NULL;

SELECT `Phone Number`, LENGTH(`Phone Number`) 
FROM healthcare_data
WHERE `Phone Number` = '' OR TRIM(`Phone Number`) = '';

UPDATE healthcare_data
SET `Phone Number` = NULL
WHERE TRIM(`Phone Number`) = '' ;




-- SEPARATING SYSTOLIC AND  DIASTOLIC BP --

ALTER TABLE healthcare_data ADD COLUMN Systolic_BP INT;
ALTER TABLE healthcare_data ADD COLUMN Diastolic_BP INT;

UPDATE healthcare_data
SET Systolic_BP = CAST(SUBSTRING_INDEX(`Blood Pressure`, '/', 1) AS UNSIGNED),
    Diastolic_BP = CAST(SUBSTRING_INDEX(`Blood Pressure`, '/', -1) AS UNSIGNED)
WHERE `Blood Pressure` IS NOT NULL;

SELECT COUNT(*) FROM healthcare_data
WHERE `Blood Pressure` IS NOT NULL 
  AND (Systolic_BP IS NULL OR Diastolic_BP IS NULL);






-- CHECK FOR OUT OF RANGE BLOOD PRESSURE --   
SELECT * FROM healthcare_data
WHERE Systolic_BP < 50 OR Systolic_BP > 250
   OR Diastolic_BP < 30 OR Diastolic_BP > 150;
   
   
   
   
-- PEOPLE WITH HIGH RISKS --
SELECT COUNT(*) FROM healthcare_data WHERE Systolic_BP >= 140 OR Diastolic_BP >= 90;
SELECT COUNT(*) FROM healthcare_data WHERE Cholesterol >= 240;


SELECT MIN(Cholesterol), MAX(Cholesterol), AVG(Cholesterol)
FROM healthcare_data;


SELECT `Patient Name`, Age, Systolic_BP, Diastolic_BP, Cholesterol
FROM healthcare_data
WHERE (Systolic_BP >= 140 OR Diastolic_BP >= 90)
  AND Cholesterol >= 200;
  
  
  
  
-- CLASSIFYING PATIENTS -- 
SELECT `Patient Name`, Age, Systolic_BP, Diastolic_BP, Cholesterol,
    CASE 
        WHEN (Systolic_BP >= 140 OR Diastolic_BP >= 90) AND Cholesterol >= 200 
            THEN 'High Risk - BP and Cholesterol'
        WHEN (Systolic_BP >= 140 OR Diastolic_BP >= 90) 
            THEN 'High Risk - Blood Pressure'
        WHEN Cholesterol >= 200 
            THEN 'High Risk - Cholesterol'
        ELSE 'Normal'
    END AS Risk_Status
FROM healthcare_data;




-- CHECKING FOR DUPLICATES --
SELECT `Patient Name`, Age, Visit_Date, Systolic_BP, Diastolic_BP, Cholesterol, COUNT(*)
FROM healthcare_data
GROUP BY `Patient Name`, Age, Visit_Date, Systolic_BP, Diastolic_BP, Cholesterol
HAVING COUNT(*) > 1;


SELECT `Patient Name`, Visit_Date, COUNT(*)
FROM healthcare_data
GROUP BY `Patient Name`, Visit_Date
HAVING COUNT(*) > 1;


SELECT `Patient Name`, Visit_Date, 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT CONCAT_WS('|', Age, Systolic_BP, Diastolic_BP, Cholesterol, `Condition`, Medication)) AS distinct_versions
FROM healthcare_data
GROUP BY `Patient Name`, Visit_Date
HAVING COUNT(*) > 1;



WITH duplicates AS (
  SELECT *,
    ROW_NUMBER() OVER (
      PARTITION BY `Patient Name`, Age, Visit_Date, Systolic_BP, Diastolic_BP, Cholesterol, `Condition`, Medication
      ORDER BY `Patient Name`
    ) AS row_num
  FROM healthcare_data
)
SELECT * FROM duplicates
WHERE (`Patient Name`, Age, Visit_Date, Systolic_BP, Diastolic_BP, Cholesterol, `Condition`, Medication) IN (
    SELECT `Patient Name`, Age, Visit_Date, Systolic_BP, Diastolic_BP, Cholesterol, `Condition`, Medication
    FROM duplicates
    WHERE row_num > 1
)
ORDER BY `Patient Name`, Age, Visit_Date, row_num;

ALTER TABLE healthcare_data ADD COLUMN id INT AUTO_INCREMENT PRIMARY KEY FIRST;

DELETE t1 FROM healthcare_data t1
INNER JOIN healthcare_data t2
ON t1.`Patient Name` = t2.`Patient Name`
   AND t1.Age = t2.Age
   AND t1.Visit_Date = t2.Visit_Date
   AND t1.Systolic_BP <=> t2.Systolic_BP
   AND t1.Diastolic_BP <=> t2.Diastolic_BP
   AND t1.Cholesterol <=> t2.Cholesterol
   AND t1.`Condition` <=> t2.`Condition`
   AND t1.Medication <=> t2.Medication
   AND t1.id > t2.id  -- keep the lower id, delete the higher, needs a unique id column
WHERE t1.Gender <> t2.Gender;
   
