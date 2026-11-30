CREATE SCHEMA AB_Testing;

USE AB_Testing;

CREATE TABLE AB_staging_accepted_data (
    participant_id INT PRIMARY KEY NOT NULL,
    event_date DATE,
    experiment_group VARCHAR(50) NOT NULL,
    channel VARCHAR(20),
    customer_segment VARCHAR(30),
    device_type VARCHAR(30),
    impressions INT,
    clicks INT,
    converted INT,
    revenue_gbp DECIMAL(12,2),
    campaign_cost_gbp DECIMAL(12,2),
    eligible_for_test INT,
    country VARCHAR(30),
    campaign_name VARCHAR(50),
    conversion_without_click_flag BOOLEAN
);
describe ab_staging_accepted_data;

CREATE TABLE AB_final_accepted_data (
    participant_id INT PRIMARY KEY NOT NULL,
    event_date DATE NOT NULL,
    experiment_group VARCHAR(50) NOT NULL,
    channel VARCHAR(20),
    customer_segment VARCHAR(30),
    device_type VARCHAR(30),
    impressions INT,
    clicks INT,
    converted INT,
    revenue_gbp DECIMAL(12,2),
    campaign_cost_gbp DECIMAL(12,2),
    eligible_for_test INT NOT NULL,
    country VARCHAR(30),
    campaign_name VARCHAR(50),
    conversion_without_click_flag BOOLEAN,

    CONSTRAINT experiment_group_chk
        CHECK (experiment_group IN ('Control', 'Treatment')),

    CONSTRAINT converted_chk
        CHECK (converted IN (0, 1)),

    CONSTRAINT eligible_chk
        CHECK (eligible_for_test IN (0, 1)),

    CONSTRAINT impressions_chk
        CHECK (impressions >= 0),

    CONSTRAINT click_chk
        CHECK (clicks >= 0),

    CONSTRAINT click_impression_chk
        CHECK (clicks <= impressions)
);
describe ab_final_accepted_data;
SHOW CREATE TABLE AB_final_accepted_data;