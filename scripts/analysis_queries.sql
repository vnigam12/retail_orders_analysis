-- Find top 10 highest revenue generating products
select top 10 product_id, sum(sale_price) as sales
from df_orders
group by product_id
order by sales desc;

-- Find top 5 highest selling products in each region
with r_sales as (
select region, product_id, sum(sale_price) as sales
from df_orders
group by region, product_id
), rn_sales as (
select region, product_id, sales, row_number() over(partition by region order by sales desc) as rn
from r_sales
)
select region, product_id, sales
from rn_sales
where rn <= 5;

-- Find month over month growth comparison for 2022 and 2023 sales (Example: Sales in Jan 2022 VS sales in Jan 2023)
with y_m_sales as (
select year(order_date) as order_year, month(order_date) as order_month, sum(sale_price) as sales
from df_orders
group by year(order_date), month(order_date)
)
select order_month, 
sum(case when order_year = 2022 then sales else 0 end) as sales_2022,
sum(case when order_year = 2023 then sales else 0 end) as sales_2023
from y_m_sales
group by order_month
order by order_month;

-- For each category, which month had highest sales
with category_sales as (
select category, format(order_date, 'yyyyMM') as order_year_month, sum(sale_price) as sales
from df_orders
group by category, format(order_date, 'yyyyMM')
), sales_rn as (
select category, order_year_month, sales, row_number() over(partition by category order by sales desc) as rn
from category_sales
)
select category, order_year_month, sales
from sales_rn
where rn = 1

-- Which sub category had highest growth by profit in 2023 compare to 2022
with sc_sales as (
select sub_category, year(order_date) as order_year, sum(sale_price) as sales 
from df_orders
group by sub_category, year(order_date)
), y_sales as (
select sub_category,
sum(case when order_year = 2022 then sales else 0 end) as sales_2022,
sum(case when order_year = 2023 then sales else 0 end) as sales_2023
from sc_sales
group by sub_category
)
select top 1 sub_category, (sales_2023 - sales_2022) as profit_growth
from y_sales
order by (sales_2023 - sales_2022) desc