SELECT user_id,
min(transaction_time) as first_transaction
from transactions
group by user_id
order by first_transaction
limit 20;

-- identify each customer's cohort month

SELECT 
	user_id,
	date_trunc(
		'month',
		min(transaction_time)
	) as cohort_month
from transactions
group by user_id
order by cohort_month
limit 20;

WITH customer_cohort AS (
    SELECT
        user_id,
        DATE_TRUNC(
            'month',
            MIN(transaction_time)
        ) AS cohort_month
    FROM transactions
    GROUP BY user_id
),
monthly_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC(
            'month',
            transaction_time
        ) AS activity_month
    FROM transactions
)
SELECT
    c.user_id,
    c.cohort_month,
    a.activity_month
FROM customer_cohort c
JOIN monthly_activity a
    ON c.user_id = a.user_id
ORDER BY c.cohort_month, a.activity_month
LIMIT 30;

WITH customer_cohort AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(transaction_time))
            AS cohort_month
    FROM transactions
    GROUP BY user_id
),
monthly_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', transaction_time)
            AS activity_month
    FROM transactions
)
SELECT
    c.cohort_month,
    a.activity_month,
    (
        EXTRACT(YEAR FROM a.activity_month)
        - EXTRACT(YEAR FROM c.cohort_month)
    ) * 12
    +
    (
        EXTRACT(MONTH FROM a.activity_month)
        - EXTRACT(MONTH FROM c.cohort_month)
    ) AS cohort_index,
    COUNT(DISTINCT a.user_id) AS active_customers
FROM customer_cohort c
JOIN monthly_activity a
    ON c.user_id = a.user_id
GROUP BY
    c.cohort_month,
    a.activity_month
ORDER BY
    c.cohort_month,
    a.activity_month;


-- CUSTOMER RETENTION PERCENTAGE

WITH customer_cohort AS (
    SELECT
        user_id,
        DATE_TRUNC('month', MIN(transaction_time))
            AS cohort_month
    FROM transactions
    GROUP BY user_id
),
cohort_size AS (
    SELECT
        cohort_month,
        COUNT(*) AS total_customers
    FROM customer_cohort
    GROUP BY cohort_month
),
monthly_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', transaction_time)
            AS activity_month
    FROM transactions
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        a.activity_month,
        COUNT(DISTINCT a.user_id) AS active_customers
    FROM customer_cohort c
    JOIN monthly_activity a
        ON c.user_id = a.user_id
    GROUP BY c.cohort_month, a.activity_month
)
SELECT
    ca.cohort_month,
    ca.activity_month,
    cs.total_customers,
    ca.active_customers,
    ROUND(
        ca.active_customers * 100.0
        / cs.total_customers,
        2
    ) AS retention_percentage
FROM cohort_activity ca
JOIN cohort_size cs
    ON ca.cohort_month = cs.cohort_month
ORDER BY ca.cohort_month, ca.activity_month;




































