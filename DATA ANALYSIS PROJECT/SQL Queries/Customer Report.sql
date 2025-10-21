/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/
/*
=====================================================================
Customer Report
=====================================================================
*/ 
select * from gold.report_customers
--drop view gold.report_customers

create view gold.report_customers as
with base_query as (
select f.order_number,
f.product_key,
f.order_date,
f.sales_amount,
f.quantity,
c.customer_key,
c.customer_number,
concat(c.first_name,' ',c.last_name) as customer_name,
extract(year from age(current_date,c.birthdate)) as age
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
where order_date is not null
group by f.order_number,f.product_key,f.order_date,f.sales_amount,f.quantity,c.customer_key,c.customer_number,c.first_name,c.last_name,c.birthdate
)
,customer_aggregation as (
select customer_key,
customer_number,
customer_name,
age,
sum(sales_amount) as total_spent,
count(order_number) as total_orders,
sum(sales_amount) as total_Sales,
sum(quantity) as total_quantity,
count(product_key) as total_products,
max(order_date) as last_order_date,
(extract(year from age(max(order_date), min(order_date)))*12 + extract(month from age(max(order_date), min(order_date))) )as lifespan
from base_query
group by customer_key,customer_number,customer_name,age
)
select customer_key,
customer_number,
customer_name,
age,
case when age < 20 then 'Under 20'
	 when age between 20 and 29 then '20-29'
	 when age between 30 and 39 then '30-39'
	 when age between 40 and 49 then '40-49'
	 else '50 and above'
	 end as age_group,
case when lifespan >= 12 and total_spent > 5000 then 'VIP'
     when lifespan >= 12 and total_spent <=5000 then 'Regular'
	 else'New'
	 end as customer_segment,
last_order_date,
extract(month from age(current_date,last_order_date)) as recency,
total_orders,
total_sales,
total_quantity,
total_products,
lifespan,
case when total_sales = 0 then 0
	 else total_sales/total_orders
	 end as avg_order_value,
case when lifespan = 0 then total_sales
	 else total_sales/lifespan
	 end as avg_monthly_spend
from customer_aggregation