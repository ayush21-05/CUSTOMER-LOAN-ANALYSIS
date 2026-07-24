# Banking Loan Approval & Credit Risk Analysis

An end-to-end data analytics project that cleans, merges, and analyzes internal bank data with external CIBIL credit bureau data to understand loan approval patterns and build a rule-based credit risk scorecard using Python, PostgreSQL, SQL, and Power BI.

---

## Project Overview

Banks assess loan applicants using both internal banking records and external credit bureau information. This project combines both datasets for over **51,000 applicants**, performs data cleaning and feature engineering, analyzes approval patterns, and develops a transparent weighted credit risk scorecard.

---

## Problem Statement

The project aims to:

- Clean and interpret missing values represented by sentinel codes (-99999).
- Merge internal banking and CIBIL datasets.
- Analyze factors affecting loan approval.
- Develop an explainable customer risk scoring model.
- Build an interactive Power BI dashboard for business insights.

---

## Dataset

The project uses two datasets:

| File | Description |
|------|-------------|
| Internal Bank Dataset | Customer demographics, loan portfolio, trade line information |
| External CIBIL Dataset | Credit score, delinquency history, enquiries, utilization and credit behaviour |

Merged using **PROSPECTID** to create a customer-level analytical dataset.

Target Variable:

**Approved_Flag (P1–P4)**

---

## Tech Stack

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- SciPy
- PostgreSQL
- SQLAlchemy
- Power BI
- Jupyter Notebook

---

## Project Structure

```
.
├── banking_analysis.ipynb
├── banking_analysis.sql
├── Banking_Dashboard.pbix
├── README.md
└── data/
```

---

## Methodology

### Data Cleaning

- Removed duplicate records.
- Replaced sentinel values (-99999) with appropriate missing values.
- Created business flags for missing payment history, delinquency and unsecured exposure.
- Standardized column names.

### Feature Engineering

Created:

- Never Delinquent Flag
- No Payment History Flag
- No Unsecured Exposure Flag
- Delinquency Category
- PL Utilization Category

### Exploratory Data Analysis

Performed analysis on:

- Approval Distribution
- Credit Score
- Monthly Income
- Customer Age
- Loan Portfolio
- Delinquency Behaviour
- Credit Enquiries
- Education & Approval
- Correlation Analysis

### PostgreSQL

- Loaded cleaned dataset into PostgreSQL.
- Performed SQL analysis and feature engineering.

### Power BI

Developed interactive dashboards covering:

- Executive Summary
- Customer Demographics
- Loan Portfolio Analysis
- Credit Risk Analysis
- Customer Risk Segmentation

PAGE -1
<img width="597" height="338" alt="page1" src="https://github.com/user-attachments/assets/50e33b43-4a15-41fd-8374-e20550d8ce92" />

PAGE-2
<img width="611" height="344" alt="page 2" src="https://github.com/user-attachments/assets/89fca13a-88ed-4b2f-b4ed-bc3658d6b929" />



---

## SQL Analysis

Implemented SQL queries covering:

- Portfolio Overview
- Customer Segmentation
- Loan Portfolio Analysis
- Credit Risk Analysis
- Window Functions
- Common Table Expressions (CTEs)
- CASE Statements
- Custom Risk Score Engineering

---

## Risk Scorecard Logic

A weighted customer risk score was created using:

| Factor | Weight |
|---------|--------|
| Credit Score | 35% |
| Delinquency History | 25% |
| Credit Enquiries | 10% |
| Loan Utilization | 10% |
| Monthly Income | 10% |
| Credit History Length | 5% |
| Active Loan Count | 5% |

Final customer risk categories:

| Risk Score | Risk Level |
|------------|------------|
| ≥ 85 | Very Low Risk |
| 70–84 | Low Risk |
| 55–69 | Moderate Risk |
| 40–54 | High Risk |
| < 40 | Very High Risk |

---

## Key Insights

- P2 represents the largest approval category.
- Credit Score is the strongest indicator of loan approval.
- Majority of customers have never been delinquent.
- Higher delinquency and enquiries correspond to higher customer risk.
- Education shows a significant association with approval status.

---

## Setup

Install dependencies:

```bash
pip install pandas numpy matplotlib seaborn scipy sqlalchemy psycopg2-binary openpyxl
```

Run:

1. `banking_analysis.ipynb`
2. `banking_analysis.sql`
3. `Banking_Dashboard.pbix`

---

## Future Improvements

- Machine Learning based credit approval model.
- Streamlit deployment.
- Automated data validation.
- Configurable risk score weights.

---

## Author

Personal Data Analytics Portfolio Project demonstrating end-to-end data cleaning, SQL analytics, feature engineering, custom credit risk modelling, and interactive Power BI dashboard development.
