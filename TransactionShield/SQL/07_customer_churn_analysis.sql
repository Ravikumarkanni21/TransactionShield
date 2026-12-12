select 
	user_id,
	max(transaction_time) as last_transaction
from transactions
group by user_id
order by last_transaction desc
limit 20;

select 
	max(transaction_time) as dataset_end_date
from transactions;

-- calculate customer inactivity
WITH dataset_date AS (
    SELECT MAX(transaction_time) AS end_date
    FROM transactions
),
customer_last_transaction AS (
    SELECT
        user_id,
        MAX(transaction_time) AS last_transaction
    FROM transactions
    GROUP BY user_id
)
SELECT
    c.user_id,
    c.last_transaction,
    d.end_date,
    d.end_date::DATE - c.last_transaction::DATE
        AS inactive_days
FROM customer_last_transaction c
CROSS JOIN dataset_date d
ORDER BY inactive_days DESC
LIMIT 30;


--Clasify customers

CREATE OR REPLACE VIEW v_customer_churn AS
WITH dataset_date AS (
    SELECT MAX(transaction_time) AS end_date
    FROM transactions
),
customer_last_transaction AS (
    SELECT
        user_id,
        MAX(transaction_time) AS last_transaction
    FROM transactions
    GROUP BY user_id
),
customer_activity AS (
    SELECT
        c.user_id,
        c.last_transaction,
        d.end_date,
        d.end_date::DATE - c.last_transaction::DATE
            AS inactive_days
    FROM customer_last_transaction c
    CROSS JOIN dataset_date d
)
SELECT
    user_id,
    last_transaction,
    end_date,
    inactive_days,
    CASE
        WHEN inactive_days <= 30 THEN 'ACTIVE'
        WHEN inactive_days <= 60 THEN 'AT RISK'
        ELSE 'INACTIVE'
    END AS customer_status
FROM customer_activity;


-- view customer classiffication
select * from v_customer_churn
order by inactive_days desc
limit 30;

-- CALACUALTE CUSTOMER DURATION
select
	customer_status,
	count(*) as total_customers,
	round(
		count(*)*100.0/
		(select count(*) from v_customer_churn),
		2
	)as percentage
from v_customer_churn
group by customer_status
order by total_customers desc;


-- calculate churn rate

SELECT
    COUNT(*) FILTER (
        WHERE customer_status = 'INACTIVE'
    ) AS inactive_customers,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) FILTER (
            WHERE customer_status = 'INACTIVE'
        ) * 100.0 / COUNT(*),
        2
    ) AS churn_rate_percentage
FROM v_customer_churn;














