-- star schema

-- Star Schema is database design commonly used in data warehouse and power bi

-- one fact table
-- multiple dimension tables connected to it

-- DIMENSIONS

-- customer dimension
create table dim_customer as select
	user_id as customer_key,
	cc_num,
	first_name,
	last_name,
	gender,
	city,
	state,
	job
from users;

-- merchant dimension

create table dim_merchant as 
select merchant_id as merchant_key,
merchant_name
from merchants;

-- date dimensions

create table dim_date as 
select distinct
	to_char(transaction_time::Date,'yyyymmdd')::integer as date_key,
	transaction_time::date as full_date,
	extract(year from transaction_time)::integer as year,
	extract(month from transaction_time)::integer as month,
	to_char(transaction_time,'Month') as month_name,
	extract(quarter from transaction_time)::integer as quarter
from transactions;

--  create fact table


CREATE TABLE fact_transactions AS
SELECT
    t.transaction_id,
    t.user_id AS customer_key,
    t.merchant_id AS merchant_key,
    TO_CHAR(t.transaction_time::DATE, 'YYYYMMDD')::INTEGER
        AS date_key,
    t.transaction_id AS transaction_number,
    t.amount,
    t.is_fraud
FROM transactions t;

SELECT 'dim_customer' AS table_name, COUNT(*) AS total
FROM dim_customer
UNION ALL
SELECT 'dim_merchant', COUNT(*)
FROM dim_merchant
UNION ALL
SELECT 'dim_date', COUNT(*)
FROM dim_date
UNION ALL
SELECT 'fact_transactions', COUNT(*)
FROM fact_transactions;


SELECT
    d.year,
    d.month,
    m.merchant_name,
    COUNT(*) AS total_transactions,
    ROUND(SUM(f.amount), 2) AS total_amount,
    COUNT(*) FILTER (WHERE f.is_fraud = 1) AS fraud_transactions
FROM fact_transactions f
JOIN dim_date d
    ON f.date_key = d.date_key
JOIN dim_merchant m
    ON f.merchant_key = m.merchant_key
GROUP BY
    d.year,
    d.month,
    m.merchant_name
ORDER BY
    d.year,
    d.month,
    total_amount DESC
LIMIT 20;


select * from dim_merchant;


