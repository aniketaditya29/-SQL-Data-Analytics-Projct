--TREND ANALYSIS OVER TIME--
select * from gold.fact_sales

--BASED ON YEAR TREND--
select date_part('year',order_date) as order_year,
sum(sales_amount) as total_sales,
count(distinct customer_key) as total_customers,
sum(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by order_year
order by order_year asc

--BASED ON MONTH & YEAR TREND--
select to_char(order_date,'mon-yyyy') as order_dates,
sum(sales_amount) as total_sales,
count(distinct customer_key) as total_customers,
sum(quantity) as total_quantity
from gold.fact_sales
where order_date is not null
group by order_dates
order by order_dates asc

