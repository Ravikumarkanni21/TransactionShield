-- Check your transaction data first
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT user_id) AS total_customers,
    MIN(transaction_time) AS first_transaction,
    MAX(transaction_time) AS last_transaction
FROM transactions;

SELECT
    u.first_name,
    t.transaction_id,
    t.transaction_time,
    t.amount
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
ORDER BY
    t.user_id,
    t.transaction_time,
    t.transaction_id
LIMIT 20;

-- Calculate rolloing average
SELECT
    transaction_id,
    user_id,
    transaction_time,
    amount,

    AVG(amount) OVER (
        PARTITION BY user_id
        ORDER BY transaction_time, transaction_id
        ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING
    ) AS rolling_avg

FROM transactions

ORDER BY user_id, transaction_time
LIMIT 30;

-- Calculate rolling standard Devation
SELECT
    transaction_id,
    user_id,
    amount,

    AVG(amount) OVER w AS rolling_avg,

    STDDEV_SAMP(amount) OVER w AS rolling_stddev

FROM transactions

WINDOW w AS (
    PARTITION BY user_id
    ORDER BY transaction_time, transaction_id
    ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING
)

ORDER BY user_id, transaction_time
LIMIT 30;

--- Z Score 

CREATE OR REPLACE VIEW v_transaction_anomalies AS

WITH rolling_stats AS (
    SELECT
        transaction_id,
        user_id,
        transaction_time,
        amount,

        COUNT(amount) OVER w AS previous_count,

        AVG(amount) OVER w AS rolling_avg,

        STDDEV_SAMP(amount) OVER w AS rolling_stddev

    FROM transactions

    WINDOW w AS (
        PARTITION BY user_id
        ORDER BY transaction_time, transaction_id
        ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING
    )
),

zscore_calculation AS (
    SELECT
        *,
        CASE
            WHEN previous_count = 7
             AND rolling_stddev > 0
            THEN
                (amount - rolling_avg) / rolling_stddev
            ELSE NULL
        END AS z_score

    FROM rolling_stats
)

SELECT
    transaction_id,
    user_id,
    transaction_time,
    amount,
    previous_count,
    rolling_avg,
    rolling_stddev,
    ROUND(z_score::NUMERIC, 4) AS z_score,

    CASE
        WHEN z_score >= 3
            THEN 'HIGH ANOMALY'
        WHEN z_score >= 2
            THEN 'MODERATE ANOMALY'
        ELSE 'NORMAL'
    END AS anomaly_status

FROM zscore_calculation;


-- Retrieve suspicious transactions
SELECT *
FROM v_transaction_anomalies
WHERE anomaly_status = 'HIGH ANOMALY'
ORDER BY z_score DESC
LIMIT 20;


-- How many transactions into each category
SELECT
    anomaly_status,
    COUNT(*) AS total_transactions
FROM v_transaction_anomalies
GROUP BY anomaly_status
ORDER BY total_transactions DESC;













