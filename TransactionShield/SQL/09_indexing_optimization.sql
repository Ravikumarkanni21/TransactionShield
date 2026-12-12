SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT user_id) AS total_customers
FROM transactions;


SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;



EXPLAIN ANALYZE
SELECT *
FROM transactions
WHERE user_id = 1;


CREATE INDEX idx_transactions_user_id
ON transactions(user_id);


ANALYZE transactions;


EXPLAIN ANALYZE
SELECT *
FROM transactions
WHERE user_id = 1;




CREATE INDEX idx_transactions_user_time
ON transactions(user_id, transaction_time);


EXPLAIN ANALYZE
SELECT
    transaction_id,
    user_id,
    transaction_time,
    amount
FROM transactions
WHERE user_id = 1
ORDER BY transaction_time;

CREATE INDEX idx_transactions_time
ON transactions(transaction_time);


EXPLAIN ANALYZE
SELECT
    transaction_id,
    user_id,
    transaction_time,
    amount
FROM transactions
WHERE transaction_time >= TIMESTAMP '2019-01-01'
  AND transaction_time < TIMESTAMP '2019-02-01';


CREATE INDEX idx_fraud_alerts_transaction_id
ON fraud_alerts(transaction_id);


EXPLAIN ANALYZE
SELECT *
FROM fraud_alerts
WHERE transaction_id = 100;



SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('transactions', 'fraud_alerts')
ORDER BY tablename, indexname;














