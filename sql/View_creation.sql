-- Creating view 

 -- view 1- Experiment summary and Lift View 
 
 
USE AB_Testing;

CREATE view Experiment_Summary_and_Lift AS
SELECT
    experiment_group,
    COUNT(*) AS participants,
    SUM(eligible_for_test = 1) AS eligible_participants,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,

    ROUND(
        SUM(clicks) * 100.0 / NULLIF(SUM(impressions), 0), 2
    ) AS CTR_pct,

    SUM(converted) AS conversions,

    ROUND(
        SUM(converted) * 100.0 /
        NULLIF(SUM(eligible_for_test = 1), 0), 2
    ) AS CVR_pct,

    SUM(revenue_gbp) AS revenue_gbp,
    SUM(campaign_cost_gbp) AS cost_gbp,

    ROUND(
        SUM(revenue_gbp) /
        NULLIF(SUM(eligible_for_test = 1), 0), 2
    ) AS revenue_per_eligible_participant,

    ROUND(
        SUM(revenue_gbp) /
        NULLIF(SUM(campaign_cost_gbp), 0), 2
    ) AS ROAS

FROM AB_final_accepted_data
WHERE eligible_for_test = 1
GROUP BY experiment_group;
SELECT *
FROM Experiment_Summary_and_Lift;

-- view 2 --

USE AB_Testing;

CREATE VIEW Funnel_Channel_View AS
SELECT
    channel,
    campaign_name,
    experiment_group,

    COUNT(*) AS participants,
    SUM(eligible_for_test) AS eligible_participants,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(converted) AS conversions,
    SUM(revenue_gbp) AS revenue_gbp,
    SUM(campaign_cost_gbp) AS cost_gbp,

    ROUND(
        SUM(clicks) * 100.0 /
        NULLIF(SUM(impressions), 0), 2
    ) AS CTR_pct,

    ROUND(
        SUM(converted) * 100.0 /
        NULLIF(SUM(eligible_for_test), 0), 2
    ) AS CVR_pct,

    CASE
        WHEN SUM(campaign_cost_gbp) > 0
        THEN ROUND(
            SUM(revenue_gbp) /
            SUM(campaign_cost_gbp), 2
        )
        ELSE NULL
    END AS ROAS

FROM AB_final_accepted_data
WHERE eligible_for_test = 1
GROUP BY channel, campaign_name, experiment_group;


CREATE VIEW Funnel_Channel_Lift_View AS
SELECT
    t.*,

    ROUND(
        t.CVR_pct - c.CVR_pct, 2
    ) AS absolute_CVR_lift_pp,

    ROUND(
        (t.CVR_pct - c.CVR_pct) * 100 /
        NULLIF(c.CVR_pct, 0), 2
    ) AS relative_CVR_lift_pct

FROM Funnel_Channel_View t

LEFT JOIN Funnel_Channel_View c
    ON t.channel = c.channel
    AND t.campaign_name = c.campaign_name
    AND c.experiment_group = 'Control'
WHERE t.experiment_group = 'Treatment';

SELECT *
FROM Funnel_Channel_View;

SELECT *
FROM Funnel_Channel_Lift_View;

-- view 3

USE AB_Testing;

CREATE OR REPLACE VIEW Segment_Device_Country_View AS
SELECT
    customer_segment,
    device_type,
    country,
    experiment_group,

    COUNT(*) AS participants,
    SUM(eligible_for_test) AS eligible_participants,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(converted) AS conversions,
    SUM(revenue_gbp) AS revenue_gbp,
    SUM(campaign_cost_gbp) AS cost_gbp,

    ROUND(
        SUM(clicks) * 100.0 /
        NULLIF(SUM(impressions), 0), 2
    ) AS CTR_pct,

    ROUND(
        SUM(converted) * 100.0 /
        NULLIF(SUM(eligible_for_test), 0), 2
    ) AS CVR_pct,

    CASE
        WHEN SUM(campaign_cost_gbp) > 0
        THEN ROUND(
            SUM(revenue_gbp) / SUM(campaign_cost_gbp), 2
        )
        ELSE NULL
    END AS ROAS

FROM AB_final_accepted_data
WHERE eligible_for_test = 1
GROUP BY
    customer_segment,
    device_type,
    country,
    experiment_group;
    
    
CREATE OR REPLACE VIEW Segment_Device_Country_Lift_View AS
SELECT
    t.*,

    c.eligible_participants AS control_eligible_participants,

    ROUND(
        t.CVR_pct - c.CVR_pct, 2
    ) AS absolute_CVR_lift_pp,

    ROUND(
        (t.CVR_pct - c.CVR_pct) * 100 /
        NULLIF(c.CVR_pct, 0), 2
    ) AS relative_CVR_lift_pct

FROM Segment_Device_Country_View t

LEFT JOIN Segment_Device_Country_View c
    ON t.customer_segment <=> c.customer_segment
    AND t.device_type <=> c.device_type
    AND t.country <=> c.country
    AND c.experiment_group = 'Control'

WHERE t.experiment_group = 'Treatment';

SELECT *
FROM Segment_Device_Country_Lift_View
ORDER BY customer_segment, device_type, country;

-- view 4 


USE AB_Testing;

CREATE VIEW Daily_Trend AS
SELECT
    event_date,
    experiment_group,

    COUNT(*) AS participants,
    SUM(eligible_for_test) AS eligible_participants,

    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(converted) AS conversions,

    ROUND(
        SUM(clicks) * 100.0 /
        NULLIF(SUM(impressions), 0), 2
    ) AS CTR_pct,

    ROUND(
        SUM(converted) * 100.0 /
        NULLIF(SUM(eligible_for_test), 0), 2
    ) AS CVR_pct,

    SUM(revenue_gbp) AS revenue_gbp,

    SUM(
        CASE
            WHEN converted = 1 AND clicks = 0
            THEN 1
            ELSE 0
        END
    ) AS conversions_without_click,

    ROUND(
        SUM(
            CASE
                WHEN converted = 1 AND clicks = 0
                THEN 1
                ELSE 0
            END
        ) * 100.0 /
        NULLIF(SUM(converted), 0),
        2
    ) AS conversion_without_click_pct

FROM AB_final_accepted_data
WHERE eligible_for_test = 1
GROUP BY event_date, experiment_group;


CREATE VIEW Data_Completeness_view AS
SELECT
    d.*,
    a.rejected_count,
    a.review_count

FROM Daily_Trend d

CROSS JOIN (
    SELECT
        rejected_count,
        review_count
    FROM AB_load_audit
    WHERE status = 'Succeeded'
    ORDER BY start_time DESC
    LIMIT 1
) a;

SELECT *
FROM Data_Completeness_view
ORDER BY event_date, experiment_group;

