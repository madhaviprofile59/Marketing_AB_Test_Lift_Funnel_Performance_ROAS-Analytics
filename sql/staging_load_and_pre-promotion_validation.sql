select count(*) from ab_staging_accepted_data;


USE AB_Testing;

LOAD DATA LOCAL INFILE
'C:/Users/madha/Desktop/Projects/Marketing_AB_Test_Lift_Funnel_Performance_ROAS Analytics/processed/ABTesitng_data_for_sql.csv'
INTO TABLE AB_staging_accepted_data
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

-- checking whether local file is enabled 
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile'; -- reruning the load data local infile 

show warnings;
SELECT COUNT(*)
FROM AB_Testing.AB_staging_accepted_data;

TRUNCATE TABLE AB_Testing.AB_staging_accepted_data; -- removing incorrect record
ALTER TABLE AB_Testing.AB_staging_accepted_data
MODIFY COLUMN participant_id VARCHAR(20) NOT NULL;-- correcting participant_id datatype
ALTER TABLE AB_Testing.AB_final_accepted_data
MODIFY COLUMN participant_id VARCHAR(20) NOT NULL; -- correcting final table

-- verifying the changes 
DESCRIBE AB_Testing.AB_staging_accepted_data;

SELECT COUNT(*)
FROM AB_Testing.AB_staging_accepted_data;

-- checks before promoting data to final table
SELECT participant_id, COUNT(*) AS duplicate_count
FROM AB_staging_accepted_data
GROUP BY participant_id
HAVING duplicate_count > 1;

-- Null check 
SELECT COUNT(*) AS null_count
FROM AB_staging_accepted_data
WHERE participant_id IS NULL
   OR event_date IS NULL
   OR experiment_group IS NULL
   OR eligible_for_test IS NULL;
   
-- range check 
SELECT COUNT(*) AS invalid_range_count
FROM AB_staging_accepted_data
WHERE impressions < 0
   OR clicks < 0;

-- Business rule check 
SELECT COUNT(*) AS invalid_business_rule_count
FROM AB_staging_accepted_data
WHERE experiment_group NOT IN ('Control', 'Treatment')
   OR converted NOT IN (0, 1)
   OR eligible_for_test NOT IN (0, 1)
   OR clicks > impressions;

-- Assignment check
SELECT participant_id,
       COUNT(*) AS assignment_count
FROM AB_staging_accepted_data
GROUP BY participant_id
HAVING COUNT(*) <> 1;

-- Reconciliation check 
SELECT
    COUNT(*) AS sql_staging_count,
    49531 AS python_accepted_count,
    COUNT(*) - 49531 AS difference
FROM AB_staging_accepted_data;



