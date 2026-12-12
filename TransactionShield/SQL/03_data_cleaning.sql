select count(*) as total_records
from staging_transactions;


SELECT
    COUNT(*) FILTER (
        WHERE trans_num IS NULL
    ) AS missing_transaction_id,

    COUNT(*) FILTER (
        WHERE cc_num IS NULL
    ) AS missing_customer,

    COUNT(*) FILTER (
        WHERE merchant IS NULL
    ) AS missing_merchant,

    COUNT(*) FILTER (
        WHERE amt IS NULL
    ) AS missing_amount,

    COUNT(*) FILTER (
        WHERE trans_date_trans_time IS NULL
    ) AS missing_timestamp,

    COUNT(*) FILTER (
        WHERE is_fraud IS NULL
    ) AS missing_fraud_label

FROM staging_transactions;


select count(*) - count(distinct trans_num) as duplicate_rows
from staging_transactions;

select * from staging_transactions
where amt<0 or amt is null limit 20;

select * from staging_transactions
where amt=0;

select * from staging_transactions
where is_fraud not in (0,1)
or is_fraud is null;


select min(trans_date_trans_time) as first_transaction,
max(trans_date_trans_time) as last_transaction
from staging_transactions;

select count(*) as missing_timestamps
from staging_transactions
where trans_date_trans_time is null;


CREATE TABLE staging_transactions_clean AS
SELECT DISTINCT ON (trans_num)
    *
FROM staging_transactions
WHERE trans_num IS NOT NULL
  AND cc_num IS NOT NULL
  AND merchant IS NOT NULL
  AND trans_date_trans_time IS NOT NULL
  AND amt IS NOT NULL
  AND amt >= 0
  AND is_fraud IN (0, 1)
ORDER BY
    trans_num,
    trans_date_trans_time ASC;

SELECT
    'Raw Data' AS dataset,
    COUNT(*) AS total_records
FROM staging_transactions

UNION ALL

SELECT
    'Cleaned Data',
    COUNT(*)
FROM staging_transactions_clean;

SELECT trans_num, COUNT(*)
FROM staging_transactions_clean
GROUP BY trans_num
HAVING COUNT(*) > 1;












