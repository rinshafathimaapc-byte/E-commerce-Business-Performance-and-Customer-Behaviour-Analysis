
-- 1)Total number of unique orders
-- select count(distinct order_id) as Total_number_of_unique_orders
-- from orders_mav;


-- 2)Total Revenue granted
--  select sum(price_usd) as Total_revenue
--  from orders_mav;


-- 3)Five products which granted the highest revenue
-- select products.product_name,sum(order_items.price_usd) as Revenue
-- from order_items join products
-- on order_items.product_id=products.product_id
-- group by products.product_name
-- order by sum(order_items.price_usd) desc
-- limit 5;



-- 4)Which product categories or product type perform best,where available?
-- select products.product_name,
-- sum(order_items.price_usd) as Total_revenue,
-- count(distinct order_items.order_id) as Total_count
-- from order_items join products
-- on order_items.product_id=products.product_id
-- group by products.product_name
-- order by sum(order_items.price_usd) desc


-- 5)Which marketing sources generate the most website session?
-- select utm_source,count(website_session_id) as Total_website_sessions
-- from website_sessions
-- group by utm_source
-- order by count(website_session_id)  desc
-- limit 1;

-- 6)Which device type generates the most website traffic?
-- select device_type,count(website_session_id)  as website_traffic 
-- from website_sessions
-- group by device_type
-- order by count(website_session_id) desc;



-- 7)What is the website session-to-order conversion rate?
-- select count(orders_mav.website_session_id) as converted_sessions,
-- count(website_sessions.website_session_id) as Total_sessions,
-- count(orders_mav.website_session_id)*100/count(website_sessions.website_session_id) as Coversion_rate
-- from website_sessions left join orders_mav
-- on website_sessions.website_session_id=orders_mav.website_session_id;



-- 8)What is the total number and value of refunds?
-- select count(order_item_refund_id) as Total_number_of_refunds,
-- sum(refund_amount_usd) as Total_value_of_refunds
-- from order_item_refunds;

-- 9)Which months recorded the highest and lowest revenue?
-- select date_format(created_at,'%m')as Revenue_month,
-- sum(price_usd) as Revenue
-- from orders_mav
-- group by date_format(created_at,'%m')
-- order by Revenue desc;

-- 10)What is the average order value?
select round(avg(price_usd),2) as avg_order_value
from orders_mav;
-- OR--
select sum(price_usd)/count(order_id) as Avg_order_value
from orders_mav;




