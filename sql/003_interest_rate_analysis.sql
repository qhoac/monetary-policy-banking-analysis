#Lending Spread
select m.date, b.district, b.segment, b.rate, m.key_rate, 
(b.rate - m.key_rate) as lending_spread
from macro_indicators as m
join bank_rates b
on m.date = b.date
where b.product = 'loan'
order by lending_spread asc

#Deposit Spread
SELECT
    b.date,
    b.district,
    b.segment,
    b.maturity,
    l.rate AS loan_rate,
    b.rate AS deposit_rate,
    l.rate - b.rate AS deposit_spread
FROM bank_rates AS b
JOIN bank_rates AS l
    ON b.date = l.date
    AND b.district = l.district
    AND b.segment = l.segment
    AND b.maturity = l.maturity
WHERE b.product = 'deposit'
    AND l.product = 'loan'
ORDER BY deposit_spread DESC NULLS LAST;

#Interest Rate Spread
select m.date, b.district, b.segment, b.rate, m.key_rate, 
(b.rate - m.key_rate) as Deposit_Spread
from macro_indicators as m
join bank_rates b
on m.date = b.date
where b.product = 'deposit'
order by Deposit_Spread asc

#Term Spread
select date, district, segment,	product,	
MAX(case when maturity = 'short_term' THEN rate
END) AS short_rate,
MAX(case when maturity = 'long_term' THEN rate
END) as long_rate,	
MAX(case when maturity = 'long_term' THEN rate
END)-MAX(case when maturity = 'short_term' THEN rate
END) as term_spread
from bank_rates
WHERE maturity IN ('short_term', 'long_term')
GROUP BY date, district, segment, product
ORDER BY term_spread DESC NULLS LAST;

#SME Rate Spread
select p.date,
    p.district,
    p.maturity,
    p.rate AS corporate_rate,
    r.rate AS sme_rate,
    r.rate - p.rate AS sme_rate_spread
from bank_rates as p
join bank_rates as r
on p.date = r.date
AND p.district = r.district
    AND p.maturity = r.maturity
    AND p.product = r.product
where p.segment = 'corporate' and r.segment = 'sme' and p.product = 'loan'
