--CUMULATIVE ANALYSIS--
select * from gold.fact_Sales

--CALCULATE THE RUNNING TOTAL OF SALES OVER TIME--
--OVER MONTH--
select order_dates,
total_sales,
sum(total_sales) over (partition by order_dates order by order_dates) as running_total_sales
from(
select date_trunc('month', order_date) as order_dates,
sum(sales_amount) as total_Sales
from gold.fact_sales
where order_date is not null
group by order_dates
order by order_dates asc
) t

--OVER YEAR--
select order_dates,
total_sales,
sum(total_sales) over (order by order_dates) as running_total_sales,
--MOVING AVERAGE--
round(AVG(avg_price) over (order by order_dates)) as moving_average
from(
select date_trunc('YEAR', order_date) as order_dates,
sum(sales_amount) as total_Sales,
avg(price) as avg_price
from gold.fact_sales
where order_date is not null
group by order_dates
order by order_dates asc
) t
