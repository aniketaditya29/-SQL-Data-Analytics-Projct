--Data Segmentation--
select * from gold.dim_products
select * from gold.dim_customers

/* Segment products into cost ranges and count how many products 
fall into each segment */
with product_segment as
(select product_key,
product_name,
cost,
case when cost < 100 then 'Below 100'
	 when cost between 100 and 500 then '100-500'
	 when cost between 500 and 1000 then'500-1000'
	 else 'Above 1000'
end as cost_range
from gold.dim_products)

select cost_range,
count(product_key) as total_products
from product_segment
group by cost_range
order by total_products desc

/*Group customers into three segments based on their spending behaviour:
	- VIP: Customers with at least 12 months of history and spending more than $5000.
	- Regular: Customers with at least 12 months of history but spending $5000 or less.
	- New: Customers with a lifespan less than 12 months.
and find the total numer of customers by each group */
with customer_spending as(
select c.customer_key,
sum(f.sales_amount) as total_spent,
min(order_Date) as first_order,
max(order_date) as last_order,
(extract(year from age(max(order_date), min(order_date)))*12 + extract(month from age(max(order_date), min(order_date))) )as lifespan
from gold.fact_Sales f
left join gold.dim_customers c
on f.customer_key = c.customer_key
group by c.customer_key
)
select customer_segment,
count(customer_key) as total_customers
from(
	select customer_key,
	total_spent,
	lifespan,
	case when lifespan >= 12 and total_spent > 5000 then 'VIP'
		 when lifespan >= 12 and total_spent <=5000 then 'Regular'
		 else'New'
	end as customer_segment
	from customer_spending) t
group by customer_segment
order by total_customers desc













