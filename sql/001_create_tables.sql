-- 1. macro_indicators
CREATE TABLE IF NOT EXISTS macro_indicators (
    date DATE PRIMARY KEY,
    key_rate NUMERIC(5,2) NOT null,
    inflation NUMERIC(5,2) NOT null,
    inflation_target NUMERIC(5,2) NOT null
);

-- 2. bank_rates
CREATE TABLE IF NOT EXISTS bank_rates (
    date DATE NOT NULL,
    district TEXT NOT NULL,
    maturity TEXT NOT NULL,
    segment TEXT NOT NULL,
    product TEXT NOT NULL,
    rate NUMERIC(5,2),

    PRIMARY KEY (date, district, maturity, segment, product),

    FOREIGN KEY (date) REFERENCES macro_indicators(date)
);

-- 3. loan_volumes
CREATE TABLE IF NOT EXISTS loan_volumes (
    date DATE NOT NULL,
    district TEXT NOT NULL,
    segment TEXT NOT NULL,
    product TEXT NOT NULL,
    sum NUMERIC(18,2) NOT null,

    PRIMARY KEY (date, district, segment, product),
    
    FOREIGN KEY (date) REFERENCES macro_indicators(date)
);
-- 4. deposit_balances
CREATE TABLE IF NOT EXISTS deposit_balances (
    date DATE NOT NULL,
    segment TEXT NOT NULL,
    balance NUMERIC(18,2) NOT null,
    
    PRIMARY KEY (date, segment),
    FOREIGN KEY (date) REFERENCES macro_indicators(date)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;