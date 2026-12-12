-- UNDERSTAND LAG()
SELECT
    user_id,
    transaction_id,
    transaction_time,
    amount,
    LAG(transaction_time) OVER (
        PARTITION BY user_id
        ORDER BY transaction_time, transaction_id
    ) AS previous_transaction_time
FROM transactions
ORDER BY user_id, transaction_time, transaction_id
LIMIT 30;

-- CLACULATE TIME GAPS

WITH transaction_gaps AS (
    SELECT
        user_id,
        transaction_id,
        transaction_time,
        amount,
        LAG(transaction_time) OVER (
            PARTITION BY user_id
            ORDER BY transaction_time, transaction_id
        ) AS previous_time
    FROM transactions
)
SELECT
    user_id,
    transaction_id,
    transaction_time,
    previous_time,
    ROUND(
        EXTRACT(EPOCH FROM (transaction_time - previous_time)) / 60,
        2
    ) AS gap_minutes
FROM transaction_gaps
ORDER BY user_id, transaction_time
LIMIT 30;

-- CREATE CUSTOMER SESSIONS

CREATE OR REPLACE VIEW v_transaction_sessions AS
WITH transaction_gaps AS (
    SELECT
        user_id,
        transaction_id,
        transaction_time,
        amount,
        LAG(transaction_time) OVER (
            PARTITION BY user_id
            ORDER BY transaction_time, transaction_id
        ) AS previous_time
    FROM transactions
),
session_starts AS (
    SELECT *,
        CASE
            WHEN previous_time IS NULL THEN 1
            WHEN transaction_time - previous_time >
                 INTERVAL '30 minutes' THEN 1
            ELSE 0
        END AS new_session
    FROM transaction_gaps
),
numbered_sessions AS (
    SELECT *,
        SUM(new_session) OVER (
            PARTITION BY user_id
            ORDER BY transaction_time, transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS session_id
    FROM session_starts
)
SELECT
    user_id,
    transaction_id,
    transaction_time,
    amount,
    previous_time,
    session_id
FROM numbered_sessions;

 -- VERIFY SESSIONS
SELECT * FROM v_transaction_sessions
ORDER BY user_id,transaction_time,transaction_id
LIMIT 30;

-- calculate session statistics

SELECT
    user_id,
    session_id,
    COUNT(*) AS transactions_in_session,
    ROUND(SUM(amount), 2) AS session_amount,
    MIN(transaction_time) AS session_start,
    MAX(transaction_time) AS session_end
FROM v_transaction_sessions
GROUP BY user_id, session_id
ORDER BY transactions_in_session DESC
LIMIT 20;

-- RAPID TRANSACTION(VELOCITY DETECTION)
CREATE OR REPLACE VIEW v_transaction_velocity AS
SELECT
    transaction_id,
    user_id,
    transaction_time,
    amount,
    COUNT(*) OVER (
        PARTITION BY user_id
        ORDER BY transaction_time
        RANGE BETWEEN INTERVAL '10 minutes' PRECEDING
                  AND CURRENT ROW
    ) AS transactions_last_10_minutes
FROM transactions;

--  FIND SUSPICIOUS VELOCITY:
SELECT *
FROM v_transaction_velocity
WHERE transactions_last_10_minutes >= 3
ORDER BY transactions_last_10_minutes DESC,
         transaction_time
LIMIT 50;

-- count velocity alerts
SELECT
    COUNT(*) AS suspicious_transactions,
    COUNT(DISTINCT user_id) AS affected_customers
FROM v_transaction_velocity
WHERE transactions_last_10_minutes >= 3;











