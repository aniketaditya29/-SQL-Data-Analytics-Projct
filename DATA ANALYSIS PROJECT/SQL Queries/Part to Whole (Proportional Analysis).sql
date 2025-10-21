--Part to Whole (Proportional Analysis)--
select * from gold.fact_Sales
select * from gold.dim_products
select * from gold.dim_customers

--Which category contribute the most to overall sales?--
with category_Sales as(
select category,
sum(sales_amount) as total_sales
from gold.fact_sales f
left join gold.dim_products p
on p.product_key = f.product_key
group by category
)

select category,
total_sales,
sum(total_sales) over ()  as overall_sales,
concat(round(((total_sales::numeric/sum(total_sales) over ())*100),2), '%') as percent_total
from category_sales
order by total_Sales desc

--Which category contribute the most to overall orders?--
with category_Sales as(
select category,
sum(quantity) as total_orders
from gold.fact_sales f
left join gold.dim_products p
on p.product_key = f.product_key
group by category
)

select category,
total_orders,
sum(total_orders) over ()  as overall_orders,
concat(round(((total_orders::numeric/sum(total_orders) over ())*100),2), '%') as percent_total
from category_sales
order by total_orders desc


