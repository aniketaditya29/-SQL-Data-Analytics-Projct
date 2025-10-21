--PERFORMANCE ANALYSIS--
select * from gold.fact_Sales
select * from gold.dim_products

--YEAR-WISE PERFROMANCE COMPARISION OF SALES WITH AVERAGE SALES ADN PREVIOUS YEAR SALES--
with yearly_product_sales as(
SELECT 
date_part('year', f.order_date) as order_year,
p.product_name,
sum(f.sales_amount) as current_sales
from gold.fact_Sales f
left join gold.dim_products p
on f.product_key = p.product_key
where f.order_Date is not null
group by order_year,p.product_name
order by order_year
)

select order_year,
product_name,
current_sales,
round(avg(current_sales) over (partition by product_name)) as avg_sales,
(current_sales - round(avg(current_sales) over (partition by product_name))) as diff_in_avg,
case when (current_sales - round(avg(current_sales) over (partition by product_name)) > 0) then 'Above Average'
	 when (current_sales - round(avg(current_sales) over (partition by product_name)) = 0) then 'At Average'
	 else 'Below Average'
	 end as avg_change,
lag(current_sales) over (partition by product_name order by order_year) as prev_sales,
(current_sales - lag(current_sales) over (partition by product_name order by order_year)) as diff_sales,
case when (current_sales - lag(current_sales) over (partition by product_name order by order_year) > 0) then 'Increase'
	 when (current_sales - lag(current_sales) over (partition by product_name order by order_year) = 0) then 'Decrease'
	 else 'No Change'
	 end as sales_change
from yearly_product_sales
order by product_name, order_year
