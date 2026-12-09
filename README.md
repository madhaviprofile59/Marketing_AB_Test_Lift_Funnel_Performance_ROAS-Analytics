
# Marketing A/B Testing | Lift, Funnel Performance & ROAS Analytics

## Project Overview

This project analyses a marketing A/B experiment to understand whether the **Treatment** group performs better than the **Control** group in terms of conversions, engagement and revenue efficiency.

The project follows an end-to-end data analytics workflow using:

- **Python** for data cleaning, validation and statistical analysis.
- **MySQL** for data storage, ETL execution, audit logging and reporting views.
- **Power BI** for data visualisation, KPI monitoring and business insights.

**Project Status:** Data preparation, SQL processing, reporting views and Power BI Page 1 (Experiment Summary) are completed. The remaining dashboard pages are in progress.

---

## Business Objectives

The project aims to answer the following questions:

1. Does the Treatment group improve conversion rates compared with Control?
2. Which variant generates better CTR, revenue and ROAS?
3. Is the difference in conversion rates statistically significant?
4. How does performance vary across marketing channels, campaigns, customer segments and devices?
5. What data-quality issues should be monitored before making business decisions?

---

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data ingestion, cleaning, validation and statistical testing |
| Pandas and NumPy | Data manipulation and analysis |
| MySQL | Staging, controlled loading, audit logging and SQL views |
| Power BI | Dashboard development and business reporting |
| DAX | KPI calculations and performance measures |

---

## Dataset Overview

The original marketing A/B testing dataset contains **50,000 records**.

After data profiling and validation in Python, the records were classified into three categories.

| Classification | Records |
|---|---:|
| Accepted | 49,531 |
| Rejected | 330 |
| Review | 139 |
| **Total** | **50,000** |

Only accepted records were loaded into the final SQL table.

Rejected and review records were retained separately for data-quality investigation.

---

## Data Cleaning and Validation — Python

The following activities were performed:

- Data ingestion and initial profiling.
- Validation of dates and numeric fields.
- Identification of invalid records and business-rule exceptions.
- Standardisation of categorical fields.
- Identification of conversions recorded without clicks.
- Classification of records into accepted, rejected and review datasets.
- Export of cleaned records for SQL processing.

**Output:** 49,531 accepted records prepared for MySQL.

---

## ETL Pipeline

The project follows a structured ETL workflow.

```text
Raw Marketing A/B Testing Dataset
              |
              v
    Python Data Profiling
              |
              v
    Cleaning and Validation
              |
              v
    Exception Classification
              |
       +------+------+
       |      |      |
    Accepted Rejected Review
     49,531    330    139
       |
       v
    MySQL Staging Table
       |
       v
    Validation Checks
       |
       v
    Controlled Data Load
       |
       v
    Final Accepted Table
       |
       +------------------+
       |                  |
       v                  v
   Load Audit        Reporting Views
                          |
                          v
                    Power BI Dashboard
```

---

## MySQL — Data Loading and Audit

The accepted records were loaded into the staging table:

`AB_staging_accepted_data`

After validation, records were promoted to:

`AB_final_accepted_data`

The SQL process includes:

- Staging-table validation.
- Duplicate and business-rule checks.
- Controlled promotion into the final table.
- Full-refresh load strategy.
- Transaction handling.
- Audit logging and record-count reconciliation.

### Load Audit

The `AB_load_audit` table records information such as:

- Run ID
- Source filename
- Start and end timestamps
- Input and accepted counts
- Rejected count
- Staged and final counts
- Load type
- Execution status

**Final accepted records: 49,531**

---

## SQL Reporting Views

Four reporting areas were developed.

### View 1 — Experiment Summary and Lift

Calculates experiment-level KPIs including:

- Participants and eligible participants
- Impressions and clicks
- CTR and CVR
- Revenue and campaign cost
- Revenue per eligible participant
- ROAS
- Absolute and relative conversion lift

### View 2 — Funnel and Channel

Analyses marketing performance by:

- Experiment group
- Channel
- Campaign

Includes impressions, clicks, conversions, revenue, CTR, CVR, lift and ROAS.

### View 3 — Segment, Device and Country

Compares experiment performance across:

- Customer segments
- Device types
- Countries

Includes eligible participant counts to identify smaller groups.

### View 4 — Daily Trend and Data Completeness

Supports daily monitoring of:

- Participants
- CTR and CVR
- Revenue
- Data-quality indicators
- Rejected records and review counts where available

---

## A/B Testing Results

### Control vs Treatment

| KPI | Control | Treatment |
|---|---:|---:|
| Eligible Participants | 24,593 | 24,938 |
| Conversions | 1,834 | 2,116 |
| Conversion Rate (CVR) | 7.46% | 8.49% |
| Click-Through Rate (CTR) | 12.90% | 15.81% |
| Revenue per Eligible Participant | £5.31 | £5.89 |
| ROAS | 1.23x | 1.37x |

### Conversion Lift

**Absolute CVR Lift:** +1.03 percentage points

**Relative CVR Lift:** +13.78%

The Treatment group achieved a higher conversion rate than Control.

---

## Statistical Validation

### Conversion Rate Z-Test

**p-value ≈ 0.0000243**

The difference in overall conversion rates is statistically significant at the 5% significance level.

### Sample Ratio Mismatch (SRM) Check

**p-value ≈ 0.1211**

No statistically significant allocation imbalance was detected between Control and Treatment.

These statistical findings apply to the overall experiment. Individual segment and channel results should be treated as exploratory unless separately validated.

---

## Power BI Dashboard

### Page 1 — Experiment Summary (Completed)

The first dashboard page presents:

- Control and Treatment CVR comparison
- CTR comparison
- ROAS comparison
- Revenue per eligible participant
- Absolute and relative CVR lift
- Eligible participants by variant
- Statistical validation results
- Key business takeaway

### Power BI Dashboard — Experiment Summary

The screenshot below presents the completed Experiment Summary dashboard, highlighting Control vs Treatment performance, conversion lift, participant allocation, statistical validation and key business insights.

![Marketing A/B Testing - Experiment Summary Dashboard](images/Screenshot%202026-12-09%20185904.png)

### Remaining Dashboard Pages

**Page 2 — Funnel and Channel**

Marketing funnel and channel-level performance analysis.

**Page 3 — Segment and Device**

Performance breakdown by customer segment, device and country.

**Page 4 — Daily Trend and Data Quality**

Daily performance trends and data-quality monitoring.

---

## Power BI DAX Measures

Explicit DAX measures were created for:

| Measure | Calculation |
|---|---|
| Participants | Count of participant records |
| Eligible Participants | Count of eligible participants |
| Total Impressions | Sum of impressions |
| Total Clicks | Sum of clicks |
| CTR | Total Clicks / Total Impressions |
| Conversions | Total conversions |
| CVR | Conversions / Eligible Participants |
| Revenue GBP | Total revenue |
| Campaign Cost GBP | Total campaign cost |
| Revenue per Eligible Participant | Revenue / Eligible Participants |
| ROAS | Revenue / Campaign Cost |
| Absolute Lift | Treatment CVR - Control CVR |
| Relative Lift | Absolute Lift / Control CVR |

Rates are calculated from aggregated totals using safe division rather than averaging row-level rates.

Revenue and cost values are reported in GBP.

---

## Key Business Findings

Treatment achieved a higher conversion rate (8.49% vs 7.46%), representing a **13.78% relative lift**, with a statistically significant overall result (p ≈ 0.0000243).

Treatment also performed better in CTR (15.81% vs 12.90%) and ROAS (1.37x vs 1.23x), indicating stronger campaign performance and potential for wider rollout, subject to further business checks.

---

## Project Progress

- [x] Python data ingestion and profiling
- [x] Data cleaning and exception classification
- [x] Statistical analysis
- [x] MySQL staging and controlled loading
- [x] Load audit and reconciliation
- [x] SQL reporting views
- [x] Power BI DAX measures
- [x] Power BI Experiment Summary dashboard
- [ ] Funnel and Channel dashboard
- [ ] Segment and Device dashboard
- [ ] Daily Trend and Data Quality dashboard
- [ ] Final dashboard documentation

---

## Conclusion

This project demonstrates an end-to-end marketing analytics workflow, from raw data validation and controlled SQL processing to statistical testing and Power BI reporting.

The analysis provides evidence that Treatment outperformed Control on key overall marketing KPIs while highlighting the importance of data quality, experiment validation and careful interpretation of results.
