



select * from products p 

select * from orders

select * from sellers

select * from order_payments op 

select * from order_items

select * from order_reviews t 

select * from customers

select * from category_translation ct 


-- Q1. NULL audit: count NULLs in product_category_name and product_weight_g.
SELECT 
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS null_category_count,
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS null_weight_count
FROM products;


-- Q2. For each month of purchase, what is the average delivery time, and 
--     how many orders (and what percentage) were delivered within 30 days of purchase?
select 
	DATE_TRUNC('month', order_purchase_timestamp) as purchase_month,
	ROUND(AVG(order_delivered_customer_date::date - order_purchase_timestamp::date), 2) as avg_delivery_days,
	SUM(case when (order_delivered_customer_date - order_purchase_timestamp) <= interval '30 days' then 1 else 0 end) as orders_within_30_days,
	ROUND(sum(case when (order_delivered_customer_date - order_purchase_timestamp) <= interval '30 days' then 1 else 0 end) * 100 / count(*), 2) as pct_within_30_days
	from orders
where order_delivered_customer_date is not null
group by purchase_month 
order by purchase_month



-- Q.3 On which day of the week do customers place the most orders? Show each weekday’s name and number, 
--     and the total orders for that day, sorted from busiest to quietest.
SELECT 
    EXTRACT(ISODOW FROM order_purchase_timestamp) AS weekday_num,
    TO_CHAR(order_purchase_timestamp, 'Day') AS weekday_name,
    COUNT(*) AS total_orders
FROM orders
GROUP BY weekday_num, weekday_name
ORDER BY total_orders DESC;



-- Q.4 What is the total revenue for each product category, shown with its English name? 
-- If a category has no English translation, show the original Portuguese name instead. 
SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_name,
    ROUND(SUM(oi.price)::numeric, 2) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
GROUP BY category_name
ORDER BY total_revenue DESC;


-- Q.5 Group delivered orders by delivery speed:
--         Fast: 7 days or less from purchase to delivery.
--         Normal: 8 to 14 days.
--         Slow: 15 to 30 days.
--         Very slow: more than 30 days.
-- How many orders fall into each group, and what percentage of the total is each?
SELECT 
    CASE 
        WHEN (order_delivered_customer_date::date - order_purchase_timestamp::date) <= 7 THEN 'Fast'
        WHEN (order_delivered_customer_date::date - order_purchase_timestamp::date) BETWEEN 8 AND 14 THEN 'Normal'
        WHEN (order_delivered_customer_date::date - order_purchase_timestamp::date) BETWEEN 15 AND 30 THEN 'Slow'
        ELSE 'Very slow'
    END AS delivery_speed,
    COUNT(*) AS total_orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM orders
GROUP BY delivery_speed
ORDER BY MIN(order_delivered_customer_date::date - order_purchase_timestamp::date);
