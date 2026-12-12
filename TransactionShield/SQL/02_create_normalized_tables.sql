CREATE TABLE users (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cc_num TEXT UNIQUE NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    gender VARCHAR(10),
    dob DATE,
    street TEXT,
    city VARCHAR(100),
    state VARCHAR(50),
    zip VARCHAR(15),
    latitude NUMERIC(10,6),
    longitude NUMERIC(10,6),
    city_population BIGINT,
    job TEXT
);

CREATE TABLE merchants (
    merchant_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    merchant_name TEXT UNIQUE NOT NULL
);


CREATE TABLE transactions (
    transaction_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    trans_num TEXT UNIQUE NOT NULL,

    user_id BIGINT NOT NULL,
    merchant_id BIGINT NOT NULL,

    transaction_time TIMESTAMP NOT NULL,
    amount NUMERIC(12,2) NOT NULL CHECK (amount >= 0),

    category VARCHAR(100),

    transaction_latitude NUMERIC(10,6),
    transaction_longitude NUMERIC(10,6),

    merchant_latitude NUMERIC(10,6),
    merchant_longitude NUMERIC(10,6),

    unix_time BIGINT,

    is_fraud SMALLINT NOT NULL CHECK (is_fraud IN (0,1)),

    CONSTRAINT fk_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    CONSTRAINT fk_merchant
        FOREIGN KEY (merchant_id)
        REFERENCES merchants(merchant_id)
);

CREATE TABLE fraud_alerts (
    alert_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    transaction_id BIGINT NOT NULL,

    alert_type VARCHAR(100) NOT NULL,

    z_score NUMERIC(12,4),

    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    alert_status VARCHAR(30) DEFAULT 'PENDING',

    CONSTRAINT fk_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(transaction_id),

    CONSTRAINT unique_transaction_alert
        UNIQUE (transaction_id, alert_type),

    CONSTRAINT valid_alert_status
        CHECK (alert_status IN ('PENDING', 'REVIEWED', 'CONFIRMED', 'DISMISSED'))
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;

INSERT INTO users (
    cc_num,
    first_name,
    last_name,
    gender,
    dob,
    street,
    city,
    state,
    zip,
    latitude,
    longitude,
    city_population,
    job
)
SELECT DISTINCT ON (cc_num)
    cc_num,
    first_name,
    last_name,
    gender,
    dob,
    street,
    city,
    state,
    zip,
    lat,
    long,
    city_pop,
    job
FROM staging_transactions
WHERE cc_num IS NOT NULL
ORDER BY cc_num, trans_date_trans_time;

INSERT INTO merchants (merchant_name)
SELECT DISTINCT merchant
FROM staging_transactions
WHERE merchant IS NOT NULL
ORDER BY merchant;

select * from users;

INSERT INTO transactions (
    trans_num,
    user_id,
    merchant_id,
    transaction_time,
    amount,
    category,
    transaction_latitude,
    transaction_longitude,
    merchant_latitude,
    merchant_longitude,
    unix_time,
    is_fraud
)
SELECT
    s.trans_num,
    u.user_id,
    m.merchant_id,
    s.trans_date_trans_time,
    s.amt,
    s.category,
    s.lat,
    s.long,
    s.merch_lat,
    s.merch_long,
    s.unix_time,
    s.is_fraud
FROM staging_transactions s
JOIN users u
    ON s.cc_num = u.cc_num
JOIN merchants m
    ON s.merchant = m.merchant_name
WHERE s.trans_num IS NOT NULL
  AND s.trans_date_trans_time IS NOT NULL
  AND s.amt IS NOT NULL
  AND s.is_fraud IN (0,1);

SELECT COUNT(*) AS total_users
FROM fraud_alerts ;

select t.transaction_id,
u.first_name,
u.last_name,
m.merchant_name,
t.amount,
t.transaction_time,
t.is_fraud
from transactions t
join users u
on t.user_id = u.user_id
join merchants m 
on t.merchant_id = m.merchant_id
limit 10;

show data_directory;
















































