-- ============================================================
-- Banking Loan Approval & Credit Risk Analysis
-- Table: banking_analysis (loaded via banking_analysis.ipynb)
-- ============================================================


-- ============================================================
-- 1. PORTFOLIO OVERVIEW
-- ============================================================

-- Total customers in the portfolio
SELECT COUNT(*) AS total_customers
FROM banking_analysis;

-- Headline portfolio averages
SELECT
    ROUND(AVG(credit_score), 2)      AS avg_credit_score,
    ROUND(AVG(netmonthlyincome), 2)  AS avg_income,
    ROUND(AVG(age), 1)               AS avg_age,
    ROUND(AVG(total_tl), 2)          AS avg_trade_lines
FROM banking_analysis;

-- Approval distribution with share of total (window function)
SELECT
    approved_flag,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM banking_analysis
GROUP BY approved_flag
ORDER BY customers DESC;


-- ============================================================
-- 2. CUSTOMER SEGMENTATION BY APPROVAL STATUS
-- ============================================================

-- Credit score, income and age by approval category
SELECT
    approved_flag,
    ROUND(AVG(credit_score), 2)     AS avg_credit_score,
    ROUND(AVG(netmonthlyincome), 2) AS avg_income,
    ROUND(AVG(age), 2)              AS avg_age
FROM banking_analysis
GROUP BY approved_flag
ORDER BY avg_credit_score DESC;

-- Approval by gender
SELECT gender, approved_flag, COUNT(*) AS customers
FROM banking_analysis
GROUP BY gender, approved_flag
ORDER BY gender, approved_flag;

-- Approval by education
SELECT education, approved_flag, COUNT(*) AS customers
FROM banking_analysis
GROUP BY education, approved_flag
ORDER BY education, approved_flag;

-- Approval by marital status
SELECT maritalstatus, approved_flag, COUNT(*) AS customers
FROM banking_analysis
GROUP BY maritalstatus, approved_flag
ORDER BY maritalstatus, approved_flag;


-- ============================================================
-- 3. LOAN PORTFOLIO ANALYSIS
-- ============================================================

-- Total loans outstanding by loan type
SELECT
    SUM(cc_tl)       AS credit_cards,
    SUM(pl_tl)       AS personal_loans,
    SUM(home_tl)     AS home_loans,
    SUM(gold_tl)     AS gold_loans,
    SUM(secured_tl)  AS secured_loans,
    SUM(unsecured_tl) AS unsecured_loans
FROM banking_analysis;

-- Home loan holders vs approval outcome
SELECT hl_flag, approved_flag, COUNT(*) AS customers
FROM banking_analysis
GROUP BY hl_flag, approved_flag;

-- Average active vs closed trade lines
SELECT
    ROUND(AVG(tot_active_tl), 2) AS active_loans,
    ROUND(AVG(tot_closed_tl), 2) AS closed_loans
FROM banking_analysis;

-- Customers with more than 10 trade lines
SELECT prospectid, total_tl, credit_score, approved_flag
FROM banking_analysis
WHERE total_tl > 10
ORDER BY total_tl DESC;


-- ============================================================
-- 4. CREDIT RISK & DELINQUENCY ANALYSIS
-- ============================================================

-- Lowest and highest credit scores (top 20 each)
SELECT prospectid, credit_score, approved_flag
FROM banking_analysis
ORDER BY credit_score DESC
LIMIT 20;

SELECT prospectid, credit_score, approved_flag
FROM banking_analysis
ORDER BY credit_score ASC
LIMIT 20;

-- Highest number of delinquencies
SELECT prospectid, num_times_delinquent, approved_flag
FROM banking_analysis
ORDER BY num_times_delinquent DESC
LIMIT 20;

-- Highest credit bureau enquiries
SELECT prospectid, tot_enq, credit_score
FROM banking_analysis
WHERE tot_enq IS NOT NULL
ORDER BY tot_enq DESC
LIMIT 20;

-- Highest personal loan utilization
SELECT prospectid, pl_utilization, approved_flag
FROM banking_analysis
WHERE pl_utilization IS NOT NULL
ORDER BY pl_utilization DESC
LIMIT 20;

-- Average delinquencies and enquiries by approval status
SELECT
    approved_flag,
    ROUND(AVG(num_times_delinquent), 2)      AS avg_delinquency,
    ROUND(CAST(AVG(tot_enq) AS numeric), 2)  AS avg_enquiries
FROM banking_analysis
GROUP BY approved_flag;

-- Never-delinquent customers: profile comparison
SELECT
    never_deliquent_flag,
    COUNT(*)                        AS customers,
    ROUND(AVG(credit_score), 2)     AS avg_credit_score,
    ROUND(AVG(netmonthlyincome), 2) AS avg_income
FROM banking_analysis
GROUP BY never_deliquent_flag;


-- ============================================================
-- 5. WINDOW FUNCTIONS & CTEs
-- ============================================================

-- Rank every customer by credit score
SELECT
    prospectid,
    credit_score,
    RANK() OVER (ORDER BY credit_score DESC) AS credit_rank
FROM banking_analysis;

-- Top 5 highest-credit-score customers within each approval category
WITH ranked AS (
    SELECT
        prospectid,
        approved_flag,
        credit_score,
        ROW_NUMBER() OVER (
            PARTITION BY approved_flag
            ORDER BY credit_score DESC
        ) AS rn
    FROM banking_analysis
)
SELECT prospectid, approved_flag, credit_score
FROM ranked
WHERE rn <= 5;


-- ============================================================
-- 6. CASE-BASED SEGMENTATION
-- ============================================================

-- Credit score bands
SELECT
    CASE
        WHEN credit_score >= 750 THEN 'Excellent'
        WHEN credit_score >= 700 THEN 'Good'
        WHEN credit_score >= 650 THEN 'Fair'
        ELSE 'Poor'
    END AS credit_segment,
    COUNT(*) AS customers,
    ROUND(AVG(netmonthlyincome), 2) AS avg_income
FROM banking_analysis
GROUP BY credit_segment
ORDER BY customers DESC;

-- Simple risk classification
SELECT
    prospectid,
    credit_score,
    num_times_delinquent,
    CASE
        WHEN credit_score >= 700 AND num_times_delinquent = 0 THEN 'Low Risk'
        WHEN credit_score >= 650 THEN 'Medium Risk'
        ELSE 'High Risk'
    END AS risk_level
FROM banking_analysis;


-- ============================================================
-- 7. WEIGHTED RISK SCORECARD (DDL + DML)
-- Builds a composite risk score from six weighted sub-scores.
-- ============================================================

ALTER TABLE banking_analysis
    ADD COLUMN credit_score_points INT,
    ADD COLUMN delinquency_points  INT,
    ADD COLUMN enquiry_points      INT,
    ADD COLUMN utilization_points  INT,
    ADD COLUMN income_points       INT,
    ADD COLUMN history_points      INT,
    ADD COLUMN loan_points         INT,
    ADD COLUMN risk_score          NUMERIC(5,2),
    ADD COLUMN risk_level          VARCHAR(20);

UPDATE banking_analysis
SET
    credit_score_points = CASE
        WHEN credit_score >= 750 THEN 100
        WHEN credit_score >= 700 THEN 80
        WHEN credit_score >= 650 THEN 60
        WHEN credit_score >= 600 THEN 40
        ELSE 20
    END,
    delinquency_points = CASE
        WHEN num_times_delinquent = 0 THEN 100
        WHEN num_times_delinquent = 1 THEN 80
        WHEN num_times_delinquent <= 3 THEN 60
        WHEN num_times_delinquent <= 5 THEN 40
        ELSE 20
    END,
    enquiry_points = CASE
        WHEN tot_enq <= 2 THEN 100
        WHEN tot_enq <= 5 THEN 80
        WHEN tot_enq <= 8 THEN 60
        WHEN tot_enq <= 10 THEN 40
        ELSE 20
    END,
    utilization_points = CASE
        WHEN pl_utilization < 30 THEN 100
        WHEN pl_utilization < 50 THEN 80
        WHEN pl_utilization < 70 THEN 60
        WHEN pl_utilization < 90 THEN 40
        ELSE 20
    END,
    income_points = CASE
        WHEN netmonthlyincome >= 100000 THEN 100
        WHEN netmonthlyincome >= 50000 THEN 80
        WHEN netmonthlyincome >= 25000 THEN 60
        WHEN netmonthlyincome >= 15000 THEN 40
        ELSE 20
    END,
    history_points = CASE
        WHEN age_oldest_tl >= 180 THEN 100
        WHEN age_oldest_tl >= 120 THEN 80
        WHEN age_oldest_tl >= 60 THEN 60
        WHEN age_oldest_tl >= 24 THEN 40
        ELSE 20
    END,
    loan_points = CASE
        WHEN tot_active_tl <= 2 THEN 100
        WHEN tot_active_tl <= 5 THEN 80
        WHEN tot_active_tl <= 8 THEN 60
        WHEN tot_active_tl <= 10 THEN 40
        ELSE 20
    END;

UPDATE banking_analysis
SET risk_score =
    credit_score_points * 0.35 +
    delinquency_points  * 0.25 +
    enquiry_points       * 0.10 +
    utilization_points   * 0.10 +
    income_points         * 0.10 +
    history_points        * 0.05 +
    loan_points            * 0.05;

UPDATE banking_analysis
SET risk_level = CASE
    WHEN risk_score >= 85 THEN 'Very Low Risk'
    WHEN risk_score >= 70 THEN 'Low Risk'
    WHEN risk_score >= 55 THEN 'Moderate Risk'
    WHEN risk_score >= 40 THEN 'High Risk'
    ELSE 'Very High Risk'
END;

-- Final scorecard output
SELECT
    prospectid,
    credit_score,
    risk_score,
    risk_level
FROM banking_analysis
ORDER BY risk_score DESC
LIMIT 20;
