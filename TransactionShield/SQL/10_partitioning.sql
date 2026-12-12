
CREATE TABLE transactions_partitioned (
    transaction_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    merchant_id BIGINT NOT NULL,
    transaction_time TIMESTAMP NOT NULL,
    amount NUMERIC(12,2) NOT NULL,
    category VARCHAR(100),
    is_fraud SMALLINT NOT NULL,
    PRIMARY KEY (transaction_id, transaction_time)
)
PARTITION BY RANGE (transaction_time);

-- MONTLY PARTITIONS

CREATE TABLE transactions_2019_01
PARTITION OF transactions_partitioned
FOR VALUES FROM ('2019-01-01')
TO ('2019-02-01');

CREATE TABLE transactions_2019_02
PARTITION OF transactions_partitioned
FOR VALUES FROM ('2019-02-01')
TO ('2019-03-01');

CREATE TABLE transactions_2019_03
PARTITION OF transactions_partitioned
FOR VALUES FROM ('2019-03-01')
TO ('2019-04-01');


insert into transactions_partitioned (
	transaction_id,
	user_id,
	merchant_id,
	transaction_time,
	amount,
	category,
	is_fraud
)
select
	transaction_id,
	user_id,
	merchant_id,
	transaction_time,
	amount,
	category,
	is_fraud
from transactions
where transaction_time >= timestamp '2019-01-01'
and transaction_time <timestamp '2019-04-01';


-- verify

select 
tableoid::regclass as partition_name,
count(*) as total_transactions
from transactions_partitioned
group by tableoid
order by partition_name;

explain select * from transactions_partitioned
where transaction_time >= timestamp ' 2019-01-01'
and transaction_time < timestamp '2019-02-01';