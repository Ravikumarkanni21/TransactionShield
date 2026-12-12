select 
	anomaly_status,
	count(*) as total_transactions
from v_transaction_anomalies
group by anomaly_status
order by total_transactions desc;

INSERT INTO fraud_alerts (
    transaction_id,
    alert_type,
    z_score
)
SELECT
    transaction_id,
    anomaly_status,
    z_score
FROM v_transaction_anomalies
WHERE anomaly_status IN (
    'HIGH ANOMALY',
    'MODERATE ANOMALY'
)
ON CONFLICT (transaction_id, alert_type)
DO NOTHING;

-- VERIFY STORD ALERTS

SELECT
	alert_id,
	transaction_id,
	alert_type,
	z_score,
	detected_at,
	alert_status
from fraud_alerts
order by z_score desc
limit 20;

-- above and below same result
select * from fraud_alerts order by z_score desc limit 20;

-- COUNT ALERTS
select alert_type,
alert_status,
count(*) as total_alerts
from fraud_alerts
group by alert_type,alert_status
order by alert_type;

select * from fraud_alerts limit 5;

-- update one transaction to fraud alert 
UPDATE fraud_alerts
SET alert_status = 'REVIEWED'
where alert_id = 1;

SELECT alert_id, alert_type,alert_status
from fraud_alerts
where alert_status = 'REVIEWED';







