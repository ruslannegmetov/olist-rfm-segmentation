select 
order_id,
order_status
from olist_orders_dataset ood 
where order_status = 'delivered'

select 
customer_state,
count(ocd.customer_id )
from olist_customers_dataset ocd 
group by 1
order by 2 desc

select
order_status,
count(order_id)
from olist_orders_dataset ood
group by 1
order by 2 desc

select
max(price),
min(price),
avg(price)
from olist_order_items_dataset ooid

select
count(distinct product_id)
from olist_order_items_dataset ooid 

select
count(distinct opd.product_category_name) 
from olist_products_dataset opd 

SELECT
payment_type,
count(*) as payments,
count(DISTINCT order_id) as orders
FROM olist_order_payments_dataset
GROUP BY 1
ORDER BY 2 DESC;

with order_installments as (
select
order_id,
max(payment_installments) as max_installments
from olist_order_payments_dataset
group by order_id
)
select
    case
        when max_installments = 1 then '1 платеж'
        when max_installments = 2 then '2 платежа'
        when max_installments >= 3 then '3 и более'
    end as installment_group,
    count(*) as orders_count
from order_installments
group by 1
order by 1

select
order_id,
customer_unique_id,
customer_city,
customer_state,
order_purchase_timestamp,
order_status
from olist_orders_dataset ood 
join olist_customers_dataset ocd 
on ocd.customer_id = ood.customer_id 

select
customer_state,
sum(payment_value) as revenue
from olist_customers_dataset ocd 
join olist_orders_dataset ood 
on ocd.customer_id = ood.customer_id 
join olist_order_payments_dataset oopd 
on ood.order_id = oopd.order_id 
group by 1
order by 2 desc

select
customer_city,
sum(payment_value) as revenue
from olist_customers_dataset ocd 
join olist_orders_dataset ood 
on ocd.customer_id = ood.customer_id 
join olist_order_payments_dataset oopd 
on ood.order_id = oopd.order_id 
group by 1
order by 2 desc
limit 10

with cte as(select
order_id,
sum(payment_value) as revenue
from olist_order_payments_dataset oopd
group by 1)
select
avg(revenue)
from cte

select
product_category_name,
sum(payment_value) as revenue
from olist_products_dataset opd 
join olist_order_items_dataset ooid 
on opd.product_id = ooid.product_id 
join olist_order_payments_dataset oopd 
on ooid.order_id = oopd.order_id 
group by 1
order by 2 desc

select
product_category_name,
avg(freight_value) as average_freight
from olist_products_dataset opd 
join olist_order_items_dataset ooid 
on opd.product_id = ooid.product_id 
group by 1

select
product_category_name,
count(distinct order_id)
from olist_products_dataset opd 
join olist_order_items_dataset ooid 
on opd.product_id = ooid.product_id 
group by 1
order by 2 desc
limit 17

SELECT
    ooid.product_id,
    opd.product_category_name,
    COUNT(*) AS items_sold,
    SUM(ooid.price) AS revenue
FROM olist_order_items_dataset ooid
JOIN olist_products_dataset opd
    ON ooid.product_id = opd.product_id
GROUP BY
    ooid.product_id,
    opd.product_category_name
ORDER BY revenue DESC
LIMIT 20;

select
date_trunc('month', order_purchase_timestamp) as month_purchase,
count(distinct ood.order_id) as total_orders,
sum(payment_value) as revenue
from olist_orders_dataset ood 
join olist_order_payments_dataset oopd 
on ood.order_id = oopd.order_id 
group by 1
order by 2 desc

select
date_trunc('month', order_purchase_timestamp) as month_purchase,
sum(payment_value) as revenue,
count(distinct ood.order_id) as total_orders,
count(distinct customer_unique_id)
from olist_order_payments_dataset oopd 
join olist_orders_dataset ood 
on oopd.order_id = ood.order_id 
join olist_customers_dataset ocd 
on ood.customer_id = ocd.customer_id 
group by 1
order by 2 desc
limit 1

with cte as(
select
customer_unique_id,
max(order_purchase_timestamp) as last_order,
count(distinct ood.order_id) as order_amount,
sum(payment_value) as total_revenue_client
from olist_customers_dataset ocd 
join olist_orders_dataset ood 
on ocd.customer_id = ood.customer_id 
join olist_order_payments_dataset oopd 
on ood.order_id = oopd.order_id 
group by 1),
rfm as (
select
customer_unique_id,
max(last_order) over() as analysis_date,
last_order,
max(last_order) over()::date - last_order::date as recency,
order_amount as frequency,
total_revenue_client as monetary
from cte),
ntile as(
select
customer_unique_id,
analysis_date,
last_order,
recency,
frequency,
monetary,
ntile(5) over(order by recency desc) as r_score,
ntile(5) over(order by frequency) as f_score,
ntile(5) over(order by monetary) as m_score
from rfm),
segment as(
select
customer_unique_id,
analysis_date,
last_order,
recency,
frequency,
monetary,
r_score,
f_score,
m_score,
case
	when r_score >= 4 and f_score >= 4 and m_score >= 4 then 'Vip'
	when r_score >= 3 and f_score >= 4 then 'Постоянные клиенты'
	when r_score >= 4 and f_score between 2 and 3 then 'Лояльные клиенты'
	when m_score = 5 and r_score >= 3 then 'Крупные покупатели'
	when r_score <= 2 and f_score >= 3 then 'Под угрозой ухода'
	when r_score <= 2 and f_score <= 2 then 'Потерянные'
	else 'Другие'
end as segment
from ntile)
SELECT
    segment as "Сегмент",
    COUNT(*) AS "Клиенты",
  	SUM(monetary) AS "Общая выручка",
    round(AVG(monetary)) AS "Средняя выручка на клиента",
    round(AVG(frequency),2) AS "Среднее количество заказов",
    round(AVG(recency)) AS "Средняя давность покупки"
FROM segment
GROUP BY segment
ORDER BY "Общая выручка" DESC

select
customer_unique_id,
max(order_purchase_timestamp) as last_order,
count(distinct ood.order_id) as order_amount,
sum(payment_value) as total_revenue_client
from olist_customers_dataset ocd 
join olist_orders_dataset ood 
on ocd.customer_id = ood.customer_id 
join olist_order_payments_dataset oopd 
on ood.order_id = oopd.order_id 
group by 1


with cte as(select 
ocd.customer_unique_id,
ocd.customer_id,
ood.order_purchase_timestamp,
row_number() over(partition by ocd.customer_unique_id  order by ood.order_purchase_timestamp ) as rn
from olist_customers_dataset ocd
join olist_orders_dataset ood 
on ocd.customer_id = ood.customer_id)
select
* from cte 
where rn = 1

select
opd.product_id,
opd.product_category_name ,
ooid.price ,
dense_rank() over(partition by opd.product_category_name order by ooid.price desc )
from olist_products_dataset opd 
join olist_order_items_dataset ooid 
on opd.product_id = ooid.product_id 

select
oopd.order_id ,
oopd.payment_type,
oopd.payment_value,
avg(oopd.payment_value) over(partition by oopd.payment_type ) as average,
round(oopd.payment_value - avg(oopd.payment_value) over(partition by oopd.payment_type )) as diff_from_avg
from olist_order_payments_dataset oopd 

select
ocd.customer_unique_id ,
ocd.customer_id , 
ood.order_id,
ood.order_purchase_timestamp,
lag(ood.order_purchase_timestamp) over(partition by ocd.customer_unique_id order by ood.order_purchase_timestamp) as lag_purchases,
extract(day from ood.order_purchase_timestamp - lag(ood.order_purchase_timestamp) over(partition by ocd.customer_unique_id order by ood.order_purchase_timestamp))
from olist_orders_dataset ood 
join olist_customers_dataset ocd 
on ood.customer_id = ocd.customer_id 

with daily_revenue as (
    select
        ood.order_purchase_timestamp::date as order_date,
        sum(oopd.payment_value) as revenue
    from olist_orders_dataset ood
    join olist_order_payments_dataset oopd
        on ood.order_id = oopd.order_id
    group by ood.order_purchase_timestamp::date
)
select
    order_date,
    revenue,
    sum(revenue) over (
        order by order_date
        rows between unbounded preceding and current row
    ) as cumulative_revenue
from daily_revenue
order by order_date