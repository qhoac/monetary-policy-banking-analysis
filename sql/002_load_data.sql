COPY macro_indicators (
    date,
    key_rate,
    inflation,
    inflation_target
)
FROM '/Users/qhoac/Documents/pr/macro_indicators.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ','
);
SELECT COUNT(*)
FROM macro_indicators;

copy bank_rates(
  maturity,
    district,
    date,
    rate,
    segment,
    product
)
from '/Users/qhoac/Documents/pr/bank_rates.csv'
with (
    FORMAT csv,
    header true,
    delimiter ','
);
SELECT COUNT(*)
FROM bank_rates;

copy loan_volumes (
     district,
     date,
     volume,
     segment,
     product
)
from '/Users/qhoac/Documents/pr/loan_volumes.csv'
with (
    FORMAT csv,
    header true,
    delimiter ','
);

select COUNT(*)
from loan_volumes;

copy deposit_balances(
segment,
date,
balance)
from '/Users/qhoac/Documents/pr/deposit_balances.csv'
with (
    FORMAT csv,
    header true,
    delimiter ','
);
select COUNT(*)
from deposit_balances;
