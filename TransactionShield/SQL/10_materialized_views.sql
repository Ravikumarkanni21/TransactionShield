CREATE MATERIALIZED VIEW mv_monthly_transaction_summary AS
SELECT
    DATE_TRUNC('month', transaction_time) AS transaction_month,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT user_id) AS unique_customers,
    ROUND(SUM(amount), 2) AS total_amount,
    ROUND(AVG(amount), 2) AS average_amount,
    COUNT(*) FILTER (WHERE is_fraud = 1) AS actual_fraud_count
FROM transactions
GROUP BY DATE_TRUNC('month', transaction_time);

select * from mv_monthly_transaction_summary 
order by transaction_month;

refresh materialized view
mv_monthly_transaction_summary;

select * from mv_monthly_transaction_summary
order by transaction_month;



















