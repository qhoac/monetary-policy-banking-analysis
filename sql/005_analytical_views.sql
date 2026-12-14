#1. Interest Rate Analysis

CREATE OR REPLACE VIEW v_interest_rate_analysis AS

WITH rate_changes AS (
    SELECT
        b.date,
        b.district,
        b.segment,
        b.product,
        b.maturity,
        b.rate,
        m.key_rate,
        m.inflation,
        m.inflation_target,

        b.rate - m.key_rate AS rate_spread,

        b.rate - LAG(b.rate, 1) OVER (
            PARTITION BY b.district, b.segment, b.product, b.maturity
            ORDER BY b.date
        ) AS delta_rate,

        m.key_rate - LAG(m.key_rate, 1) OVER (
            PARTITION BY b.district, b.segment, b.product, b.maturity
            ORDER BY b.date
        ) AS delta_key_rate

    FROM bank_rates AS b
    JOIN macro_indicators AS m
        ON b.date = m.date
)

SELECT *,
    ROUND(delta_rate / NULLIF(delta_key_rate, 0), 4) AS pass_through
FROM rate_changes;

#2. Lending Analysis

CREATE OR REPLACE VIEW v_lending_analysis AS

WITH lending_growth AS (
    SELECT
        date,
        district,
        segment,
        product,
        volume,

        LAG(volume, 1) OVER (
            PARTITION BY district, segment, product
            ORDER BY date
        ) AS previous_volume,

        LAG(volume, 12) OVER (
            PARTITION BY district, segment, product
            ORDER BY date
        ) AS previous_year_volume,

        SUM(volume) OVER (
            PARTITION BY date, segment, product
        ) AS total_volume

    FROM loan_volumes
    WHERE product = 'loan'
)

SELECT
    l.date,
    l.district,
    l.segment,
    l.product,
    l.volume,
    l.total_volume,
    m.key_rate,
    m.inflation,
    m.inflation_target,

    ROUND(
        (l.volume / NULLIF(l.previous_volume, 0) - 1) * 100, 2
    ) AS mom_growth,

    ROUND(
        (l.volume / NULLIF(l.previous_year_volume, 0) - 1) * 100, 2
    ) AS yoy_growth,

    ROUND(
        l.volume / NULLIF(l.total_volume, 0) * 100, 2
    ) AS regional_share

FROM lending_growth AS l
JOIN macro_indicators AS m
    ON l.date = m.date;

#3. Deposit Analysis

CREATE OR REPLACE VIEW v_deposit_analysis AS

WITH deposit_growth AS (
    SELECT
        date,
        segment,
        balance,

        LAG(balance, 1) OVER (
            PARTITION BY segment
            ORDER BY date
        ) AS previous_balance,

        LAG(balance, 12) OVER (
            PARTITION BY segment
            ORDER BY date
        ) AS previous_year_balance

    FROM deposit_balances
)

SELECT
    d.date,
    d.segment,
    d.balance,
    m.key_rate,
    m.inflation,
    m.inflation_target,

    ROUND(
        (d.balance / NULLIF(d.previous_balance, 0) - 1) * 100, 2
    ) AS mom_growth,

    ROUND(
        (d.balance / NULLIF(d.previous_year_balance, 0) - 1) * 100, 2
    ) AS yoy_growth

FROM deposit_growth AS d
JOIN macro_indicators AS m
    ON d.date = m.date;

SELECT * FROM v_interest_rate_analysis;

SELECT * FROM v_lending_analysis;

SELECT * FROM v_deposit_analysis;