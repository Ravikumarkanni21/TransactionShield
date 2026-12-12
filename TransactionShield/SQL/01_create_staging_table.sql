CREATE TABLE staging_transactions (
    source_row_id BIGINT,
    trans_date_trans_time TIMESTAMP,
    cc_num TEXT,
    merchant TEXT,
    category TEXT,
    amt NUMERIC(12,2),
    first_name TEXT,
    last_name TEXT,
    gender VARCHAR(10),
    street TEXT,
    city TEXT,
    state VARCHAR(50),
    zip VARCHAR(15),
    lat NUMERIC(10,6),
    long NUMERIC(10,6),
    city_pop BIGINT,
    job TEXT,
    dob DATE,
    trans_num TEXT,
    unix_time BIGINT,
    merch_lat NUMERIC(10,6),
    merch_long NUMERIC(10,6),
    is_fraud SMALLINT
);

select count(*) from staging_transactions;

SELECT COUNT(*) AS total_transactions
FROM staging_transactions;

select * from staging_transactions limit 10;

select is_fraud,count(*) as total
from staging_transactions
group by is_fraud
order by is_fraud;

SELECT
    COUNT(*) FILTER (WHERE cc_num IS NULL) AS missing_card,
    COUNT(*) FILTER (WHERE amt IS NULL) AS missing_amount,
    COUNT(*) FILTER (WHERE trans_date_trans_time IS NULL) AS missing_timestamp,
    COUNT(*) FILTER (WHERE trans_num IS NULL) AS missing_transaction_id
FROM staging_transactions;