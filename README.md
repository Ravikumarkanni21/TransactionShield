# TransactionShield – End-to-End Transaction Health & Fraud Detection Engine

## Overview

TransactionShield is a PostgreSQL-based transaction analytics and fraud detection project designed to identify unusual transaction behavior, monitor transaction health, and analyze customer activity.

The project uses SQL-based analytical techniques to process historical transaction data, identify suspicious spending patterns, generate fraud alerts, analyze customer retention, and optimize database queries.

It demonstrates practical applications of PostgreSQL, data cleaning, statistical analysis, customer analytics, and data engineering concepts.

## Objectives

- Identify unusual transaction patterns using statistical techniques.
- Detect potentially suspicious transactions using Z-score analysis.
- Maintain fraud alerts with review statuses.
- Analyze customer purchasing behavior and retention.
- Identify inactive customers and understand churn patterns.
- Analyze transaction sessions and spending velocity.
- Improve database performance through indexing and query optimization.

## Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL | Database management |
| SQL | Data processing and analytics |
| pgAdmin 4 | Database administration |
| Git & GitHub | Version control |
| Markdown | Documentation |

## Key Features

### 1. Data Cleaning and Database Design
- Imported historical transaction data.
- Created structured database tables.
- Organized customer, merchant, transaction, and fraud alert information.
- Performed data cleaning and validation.

### 2. Z-Score-Based Anomaly Detection
- Calculated transaction spending statistics.
- Used Z-score analysis to identify unusual spending behavior.
- Classified transactions into anomaly categories.

### 3. Fraud Alert Management
- Generated alerts for suspicious transactions.
- Categorized alerts based on anomaly severity.
- Maintained alert review statuses such as PENDING and REVIEWED.

### 4. Customer Cohort Analysis
- Grouped customers based on their activity patterns.
- Analyzed customer behavior across different cohorts.
- Studied customer retention.

### 5. Customer Churn Analysis
- Identified inactive customers.
- Analyzed customer inactivity patterns.
- Calculated an inactive customer percentage of 6.41% in the analyzed dataset.

### 6. Transaction Sessionization and Velocity Analysis
- Grouped related customer transactions into sessions.
- Analyzed transaction frequency and activity patterns.
- Explored transaction velocity to identify unusual behavior.

### 7. SQL Performance Optimization
- Created database indexes.
- Analyzed query execution plans.
- Used EXPLAIN ANALYZE to investigate query performance.

## Dataset

The project uses the historical transaction dataset:

- Source: Kaggle
- Dataset: Credit Card Fraud Detection (fraudTrain.csv)

Download the dataset from Kaggle and place the required CSV file in the data/ directory.

Note: This project performs historical/batch analysis. It is not a live real-time banking fraud detection system.

## Project Structure

```text
TransactionShield/
│
├── data/
│   └── fraudTrain.csv
│
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_cleaning.sql
│   ├── 03_anomaly_detection.sql
│   ├── 04_fraud_alerts.sql
│   ├── 05_customer_cohort_analysis.sql
│   ├── 06_churn_analysis.sql
│   ├── 07_transaction_sessionization.sql
│   └── 08_query_optimization.sql
│
├── screenshots/
│
├── docs/
│
└── README.md
```

The filenames above are a suggested organization for your SQL scripts.

## Getting Started

### Prerequisites

- PostgreSQL
- pgAdmin 4
- Git
- Kaggle dataset

### Installation

1. Clone the repository:

```bash
git clone https://github.com/YOUR-USERNAME/TransactionShield.git
```

2. Open PostgreSQL or pgAdmin 4.

3. Create a database:

```sql
CREATE DATABASE transactionshield;
```

4. Connect to the database.

5. Import the historical transaction dataset.

6. Execute the SQL scripts in the recommended order.

7. Review the fraud alerts, customer analytics, and query execution results.

## Skills Demonstrated

- PostgreSQL
- Advanced SQL
- Data Cleaning
- Statistical Analysis
- Z-Score Anomaly Detection
- Fraud Analytics
- Customer Segmentation
- Cohort Analysis
- Churn Analysis
- Window Functions
- Database Indexing
- Query Optimization

## Future Enhancements

- Implement materialized views for analytical workloads.
- Introduce monthly transaction table partitioning.
- Develop a dimensional star schema.
- Build an interactive Power BI fraud analytics dashboard.
- Explore machine learning-based fraud classification.
- Extend the system towards automated transaction monitoring.

## Disclaimer

This project is developed for educational and analytical purposes. Anomaly detection identifies unusual behavior and does not independently establish that a transaction is fraudulent.

## Author

Computer Science Engineering | AI & Machine Learning

GitHub: https://github.com/Ravikumarkanni21
