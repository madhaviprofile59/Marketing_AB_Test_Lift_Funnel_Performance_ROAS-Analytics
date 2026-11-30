
USE AB_Testing;

CREATE TABLE AB_load_audit (
    run_id CHAR(36) PRIMARY KEY,
    source_filename VARCHAR(255) NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME,
    input_count INT,
    accepted_count INT,
    rejected_count INT,
    staged_count INT,
    final_count INT,
    load_type VARCHAR(20),
    status VARCHAR(20) NOT NULL
);
select count(*) from ab_final_accepted_data;

-- loading data to final table - Full_refresh
SET @run_id = UUID();
INSERT INTO AB_load_audit (
    run_id,
    source_filename,
    start_time,
    input_count,
    accepted_count,
    rejected_count,
    staged_count,
    load_type,
    status
)
VALUES (
    @run_id,
    'ABTesitng_data_for_sql.csv',
    NOW(),
    50000,
    49531,
    330,
    49531,
    'Full-refresh',
    'Started'
);


START TRANSACTION;

INSERT INTO AB_final_accepted_data
SELECT *
FROM AB_staging_accepted_data;

SELECT COUNT(*) AS final_count
FROM AB_final_accepted_data;

UPDATE AB_load_audit
SET
    final_count = 49531,
    status = 'Succeeded',
    end_time = NOW()
WHERE run_id = @run_id;

COMMIT;

-- Final reconciliation 
SELECT *
FROM AB_Testing.AB_load_audit
ORDER BY start_time DESC
LIMIT 1;

