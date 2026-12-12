SELECT 'staging_transactions' AS table_name, COUNT(*) AS total
FROM staging_transactions

UNION ALL

SELECT 'staging_transactions_clean', COUNT(*)
FROM staging_transactions_clean

UNION ALL

SELECT 'users', COUNT(*)
FROM users

UNION ALL

SELECT 'merchants', COUNT(*)
FROM merchants

UNION ALL

SELECT 'transactions', COUNT(*)
FROM transactions

UNION ALL

SELECT 'fraud_alerts', COUNT(*)
FROM fraud_alerts

UNION ALL

SELECT 'fact_transactions', COUNT(*)
FROM fact_transactions

ORDER BY table_name;


-- check duplicate transaction
SELECT
    trans_num,
    COUNT(*) AS duplicate_count
FROM transactions
GROUP BY trans_num
HAVING COUNT(*) > 1;

-- check missing importnant value

SELECT
    COUNT(*) FILTER (WHERE trans_num IS NULL) AS missing_ids,
    COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_users,
    COUNT(*) FILTER (WHERE merchant_id IS NULL) AS missing_merchants,
    COUNT(*) FILTER (WHERE transaction_time IS NULL) AS missing_dates,
    COUNT(*) FILTER (WHERE amount IS NULL) AS missing_amounts,
    COUNT(*) FILTER (WHERE is_fraud IS NULL) AS missing_labels
FROM transactions;


-- Validate fraud label
select is_fraud,
count(*) as total_records
from transactions
group by is_fraud
order by is_fraud;

select count(*) as invalid_fraud_trasnactions
from transactions
where is_fraud  not in(0,1) or is_fraud is null;

--------- Relationship testing -------

--verify forgin key relationship

select count(*) as orphan_invaild_transaction 
from transactions t
left join users u
	 on u.user_id = t.user_id
	 where u.user_id is null;

-- verify merchant replationship

select count(*) as orphan_merchant_transaction
from transactions t
left join merchants m
on m.merchant_id = t.merchant_id
where m.merchant_id is null;

--- verify fraud alerts

select count(*) as orphan_fraud_alert
from transactions t
left join fraud_alerts fa
on t.transaction_id= fa.transaction_id
where t.transaction_id is null;

--duplicate alert combinations

SELECT
    transaction_id,
    alert_type,
    COUNT(*) AS duplicate_count
FROM fraud_alerts
GROUP BY transaction_id, alert_type
HAVING COUNT(*) > 1;

-- Fraud detection testing

SELECT
    anomaly_status,
    COUNT(*) AS total_transactions,
    COUNT(*) FILTER (
        WHERE z_score IS NULL
    ) AS null_z_scores
FROM v_transaction_anomalies
GROUP BY anomaly_status
ORDER BY anomaly_status;

SELECT COUNT(*) AS incorrect_high_anomalies
FROM v_transaction_anomalies
WHERE anomaly_status = 'HIGH ANOMALY'
  AND (z_score IS NULL OR z_score < 3);


SELECT COUNT(*) AS incorrect_moderate_anomalies
FROM v_transaction_anomalies
WHERE anomaly_status = 'MODERATE ANOMALY'
  AND (z_score IS NULL OR z_score < 2 OR z_score >= 3);


SELECT
    t.is_fraud,
    a.anomaly_status,
    COUNT(*) AS total_transactions
FROM transactions t
JOIN v_transaction_anomalies a
    ON t.transaction_id = a.transaction_id
GROUP BY
    t.is_fraud,
    a.anomaly_status
ORDER BY
    t.is_fraud,
    a.anomaly_status;

SELECT *
FROM (
    SELECT
        cohort_month,
        activity_month,
        total_customers,
        active_customers,
        retention_percentage
    FROM (
        
        SELECT
            ca.cohort_month,
            ca.activity_month,
            cs.total_customers,
            ca.active_customers,
            ROUND(
                ca.active_customers * 100.0
                / cs.total_customers, 2
            ) AS retention_percentage
        FROM (
            SELECT
                c.cohort_month,
                a.activity_month,
                COUNT(DISTINCT a.user_id) AS active_customers
            FROM (
                SELECT
                    user_id,
                    DATE_TRUNC('month', MIN(transaction_time))
                        AS cohort_month
                FROM transactions
                GROUP BY user_id
            ) c
            JOIN (
                SELECT DISTINCT
                    user_id,
                    DATE_TRUNC('month', transaction_time)
                        AS activity_month
                FROM transactions
            ) a ON c.user_id = a.user_id
            GROUP BY c.cohort_month, a.activity_month
        ) ca
        JOIN (
            SELECT
                cohort_month,
                COUNT(*) AS total_customers
            FROM (
                SELECT
                    user_id,
                    DATE_TRUNC('month', MIN(transaction_time))
                        AS cohort_month
                FROM transactions
                GROUP BY user_id
            ) x
            GROUP BY cohort_month
        ) cs ON ca.cohort_month = cs.cohort_month
    ) cohort_results
) validated
WHERE retention_percentage < 0
   OR retention_percentage > 100
   OR active_customers > total_customers;

SELECT
    customer_status,
    COUNT(*) AS total_customers,
    MIN(inactive_days) AS minimum_inactive_days,
    MAX(inactive_days) AS maximum_inactive_days
FROM v_customer_churn
GROUP BY customer_status
ORDER BY customer_status;


SELECT COUNT(*) AS invalid_inactivity_records
FROM v_customer_churn
WHERE inactive_days < 0;

SELECT
    COUNT(*) AS total_session_records,
    COUNT(DISTINCT transaction_id) AS unique_transactions,
    COUNT(*) - COUNT(DISTINCT transaction_id)
        AS duplicate_session_records
FROM v_transaction_sessions;

SELECT
    COUNT(*) AS flagged_transactions,
    COUNT(DISTINCT user_id) AS affected_customers,
    MAX(transactions_last_10_minutes) AS maximum_velocity
FROM v_transaction_velocity
WHERE transactions_last_10_minutes >= 3;


SELECT COUNT(*) AS incorrect_velocity_records
FROM v_transaction_velocity
WHERE transactions_last_10_minutes < 1
   OR transactions_last_10_minutes IS NULL;


SELECT
    (SELECT COUNT(*) FROM transactions) AS source_count,
    (SELECT COUNT(*) FROM fact_transactions) AS fact_count;


SELECT COUNT(*) AS missing_customer_dimensions
FROM fact_transactions f
LEFT JOIN dim_customer c
    ON f.customer_key = c.customer_key
WHERE c.customer_key IS NULL;

SELECT COUNT(*) AS missing_date_dimensions
FROM fact_transactions f
LEFT JOIN dim_date d
    ON f.date_key = d.date_key
WHERE d.date_key IS NULL;


SELECT
    SUM(total_transactions) AS monthly_transaction_total,
    SUM(total_amount) AS monthly_amount_total,
    SUM(actual_fraud_count) AS monthly_fraud_total
FROM mv_monthly_transaction_summary;


SELECT
    COUNT(*) AS transaction_total,
    SUM(amount) AS amount_total,
    COUNT(*) FILTER (WHERE is_fraud = 1) AS fraud_total
FROM transactions;







