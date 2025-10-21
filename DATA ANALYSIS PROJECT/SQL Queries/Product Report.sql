/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
select * from gold.fact_sales
select * from gold.dim_products

--===============================================================================
select * from report_products
--===============================================================================

--===============================================================================
drop view report_products
--===============================================================================


create view report_products as
with essential as (
select f.order_number,
f.customer_key,
f.sales_amount,
f.quantity,
f.order_date,
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost
from gold.fact_sales f
left join gold.dim_products p
on f.product_key = p.product_key
where order_date is not null
),
segment as (
select product_name,
category,
subcategory,
cost,
sum(sales_amount) as total_sales,
sum(quantity) as total_quantity,
count(order_number) as total_orders,
count(customer_key) as total_customers,
(extract(year from age(max(order_date),min(order_date)))*12 + extract(month from age(max(order_date),min(order_date)))*12) as lifespan,
extract(year from age(current_date,max(order_date)))*12 + extract(month from age(current_date,max(order_date))) as recency_in_years
from essential 
group by product_name,category,subcategory,cost
)
select product_name,
category,
subcategory,
cost,
total_sales,
total_orders,
total_quantity,
total_customers,
lifespan,
recency_in_years,
case when total_sales > 50000 then 'High Performer'
	 when total_Sales < 10000 then 'Low Performer'
	 else 'Mid Range'
	 end as Performance_review,
case when total_sales = 0 then 0
  	 else total_sales/ total_orders
	 end as Avg_order_revenue,
case when total_sales = 0 then 0 
	 else round((total_sales/lifespan),2)
	 end as avg_month_revnue
from segment
group by product_name,category,subcategory,cost,total_sales,total_orders,total_quantity,total_customers,lifespan,recency_in_years
