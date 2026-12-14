	#MoM Growth
	WITH monthly_growth AS (
	    select  date, district, segment, volume, product
	from loan_volumes
	where product = 'loan'
	)
	
	SELECT
	    *,
	    round(((volume/LAG(volume, 1) OVER (
	    PARTITION BY district, segment, product
	    ORDER BY date
	))-1)*100,2) as mom_growth
	FROM monthly_growth;
	
	#YoY Growth
	with year_growth as(
	     select date, district, segment, volume, product
	from loan_volumes
	where product = 'loan'
	)
SELECT *,
    ROUND(((volume / NULLIF(LAG(volume, 12) OVER (
        PARTITION BY district, segment, product
        ORDER BY date
    ), 0)) - 1) * 100, 2) AS yoy_growth
FROM year_growth;

#Regional Lending Share
select date, district, segment, volume,	
 SUM(volume) OVER (
        PARTITION BY date, segment, product
    ) AS total_volume,
    ROUND(
        volume / NULLIF(SUM(volume) OVER (
            PARTITION BY date, segment, product
        ), 0) * 100, 2
    ) AS regional_share
from loan_volumes
order by regional_share desc

#HHI
with regional_share as 
(select date, segment,
        volume / NULLIF(SUM(volume) OVER (
            PARTITION BY date, segment, product
        ), 0) * 100 AS regional_share
    from loan_volumes
 )
select date, segment, round(SUM(POWER(regional_share, 2)),2) as hhi
from regional_share
 GROUP BY date, segment
 
 #Deposit Growth
WITH year_growth_d AS (
	    SELECT date, segment, balance 
    FROM deposit_balances
	)
	
	SELECT
	    *,
	    round(((balance/LAG(balance, 12) OVER (
	    PARTITION BY segment
	    ORDER BY date
	))-1)*100,2) as yoy_growth
	FROM year_growth_d;
	
	
WITH month_growth_d AS (
	    SELECT date, segment, balance 
    FROM deposit_balances
	)
	
	SELECT
	    *,
	    round(((balance/LAG(balance, 1) OVER (
	    PARTITION BY segment
	    ORDER BY date
	))-1)*100,2) as mom_growth
	FROM month_growth_d;
	
	SELECT
	    *,
	    round(((rate/LAG(rate, 1) OVER (
	    PARTITION BY district, segment, product
	    ORDER BY date
	))-1)*100,2) as mom_growth
	FROM month_growth_d;
	
#Interest Rate Pass-Through
SELECT
    b.date,
    b.district,
    b.segment,
    b.product,
    b.maturity,
    b.rate,
    m.key_rate,

    b.rate - LAG(b.rate, 1) OVER (
        PARTITION BY b.district, b.segment, b.product, b.maturity
        ORDER BY b.date
    ) AS delta_rate,

    m.key_rate - LAG(m.key_rate, 1) OVER (
        PARTITION BY b.district, b.segment, b.product, b.maturity
        ORDER BY b.date
    ) AS delta_key_rate,

    ROUND(
        (b.rate - LAG(b.rate, 1) OVER (
            PARTITION BY b.district, b.segment, b.product, b.maturity
            ORDER BY b.date
        )) /
        NULLIF(m.key_rate - LAG(m.key_rate, 1) OVER (
            PARTITION BY b.district, b.segment, b.product, b.maturity
            ORDER BY b.date
        ), 0), 4
    ) AS pass_through

FROM bank_rates AS b
JOIN macro_indicators AS m
    ON b.date = m.date;

#Analytical_views

