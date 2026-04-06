#1.	Import the dataset and do usual exploratory analysis steps like checking the structure & characteristics of the dataset:
#1.	Data type of all columns in the "customers" table. 
#2.	Get the time range between which the orders were placed. 
#3.	Count the Cities & States of customers who ordered during the given period. 

select *
from `TargetSql.customers`;


#2.	Get the time range between which the orders were placed. 
SELECT 
min(order_purchase_timestamp)AS first_order ,
max(order_purchase_timestamp)AS last_order
from`TargetSql.orders`;

#3.	Count the Cities & States of customers who ordered during the given period.
SELECT 
  COUNT(DISTINCT customer_city) AS total_cities,
  COUNT(DISTINCT customer_state) AS total_states
FROM `TargetSql.customers`;

#2.	In-depth Exploration: 
 #1.	Is there a growing trend in the no. of orders placed over the past years? 
SELECT 
  EXTRACT(YEAR FROM order_purchase_timestamp) AS year,
  COUNT(*) AS total_orders
FROM `TargetSql.orders`
GROUP BY year
ORDER BY year;

#2.	Can we see some kind of monthly seasonality in terms of the no. of orders being placed? 
SELECT 
  EXTRACT(YEAR FROM order_purchase_timestamp) AS year,
  EXTRACT(MONTH FROM order_purchase_timestamp) AS month,
  COUNT(*) AS total_orders
FROM `TargetSql.orders`
GROUP BY year, month
ORDER BY year, month;

#3.	During what time of the day, do the Brazilian customers mostly place their orders? (Dawn, Morning, Afternoon or Night) ■ 0-6 hrs : Dawn ■ 7-12 hrs : Mornings ■ 13-18 hrs : Afternoon ■ 19-23 hrs : Night 
SELECT 
  CASE 
    WHEN EXTRACT(HOUR FROM order_purchase_timestamp) BETWEEN 0 AND 6 THEN 'Dawn'
    WHEN EXTRACT(HOUR FROM order_purchase_timestamp) BETWEEN 7 AND 12 THEN 'Morning'
    WHEN EXTRACT(HOUR FROM order_purchase_timestamp) BETWEEN 13 AND 18 THEN 'Afternoon'
    ELSE 'Night'
  END AS time_of_day,
  COUNT(*) AS total_orders
FROM `TargetSql.orders`
GROUP BY time_of_day
ORDER BY total_orders DESC;

#3.	Evolution of E-commerce orders in the Brazil region: 
#1.	Get the month on month no. of orders placed in each state. 
SELECT 
  c.customer_state,
  EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
  EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
  COUNT(*) AS total_orders
FROM `TargetSql.orders` o
JOIN `TargetSql.customers` c
ON o.customer_id = c.customer_id
GROUP BY c.customer_state, year, month
ORDER BY c.customer_state, year, month;

#2.	How are the customers distributed across all the states? 
SELECT 
  customer_state,
  COUNT(*) AS total_customers
FROM `TargetSql.customers`
GROUP BY customer_state
ORDER BY total_customers DESC;

#4.	Impact on Economy: Analyze the money movement by e-commerce by looking at order prices, freight and others. 
#1.	Get the % increase in the cost of orders from year 2017 to 2018 (include months between Jan to Aug only). 

SELECT 
  (
    SUM(CASE 
      WHEN EXTRACT(YEAR FROM o.order_purchase_timestamp)=2018
       AND EXTRACT(MONTH FROM o.order_purchase_timestamp) BETWEEN 1 AND 8
      THEN p.payment_value END)
    -
    SUM(CASE 
      WHEN EXTRACT(YEAR FROM o.order_purchase_timestamp)=2017
       AND EXTRACT(MONTH FROM o.order_purchase_timestamp) BETWEEN 1 AND 8
      THEN p.payment_value END)
  )
  /
  SUM(CASE 
      WHEN EXTRACT(YEAR FROM o.order_purchase_timestamp)=2017
       AND EXTRACT(MONTH FROM o.order_purchase_timestamp) BETWEEN 1 AND 8
      THEN p.payment_value END)
  * 100 AS percent_increase
FROM `TargetSql.orders` o
JOIN `TargetSql.payments` p
ON o.order_id = p.order_id;

#2.	Calculate the Total & Average value of order price for each state. 
SELECT 
  c.customer_state,
  SUM(oi.price) AS total_price,
  AVG(oi.price) AS avg_price
FROM `TargetSql.Order_items` oi
JOIN `TargetSql.orders` o 
  ON oi.order_id = o.order_id
JOIN `TargetSql.customers` c 
  ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_price DESC;

#3.	Calculate the Total & Average value of order freight for each state. 
SELECT 
  c.customer_state,
  SUM(oi.freight_value) AS total_freight,
  AVG(oi.freight_value) AS avg_freight
FROM `TargetSql.Order_items` oi
JOIN `TargetSql.orders` o 
  ON oi.order_id = o.order_id
JOIN `TargetSql.customers` c 
  ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY avg_freight DESC;


#5.	Analysis based on sales, freight and delivery time. 
#1.	Find the no. of days taken to deliver each order from the order’s purchase date as delivery time. Also, calculate the difference (in days) between the estimated & actual delivery date of an order. Do this in a single query. 


SELECT 
  order_id,
  DATE_DIFF(DATE(order_delivered_customer_date),
            DATE(order_purchase_timestamp), DAY) AS delivery_days,
  DATE_DIFF(DATE(order_delivered_customer_date),
            DATE(order_estimated_delivery_date), DAY) AS delay_days
FROM `TargetSql.orders`
WHERE order_delivered_customer_date IS NOT NULL;


#2.	Find out the top 5 states with the highest & lowest average freight value. 
SELECT 
  c.customer_state,
  AVG(oi.freight_value) AS avg_freight
FROM `TargetSql.Order_items` oi
JOIN `TargetSql.orders` o 
  ON oi.order_id = o.order_id
JOIN `TargetSql.customers` c 
  ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY avg_freight DESC
LIMIT 5;

#3	Find out the top 5 states with the highest & lowest average delivery time
SELECT 
  c.customer_state,
  AVG(
    DATE_DIFF(DATE(o.order_delivered_customer_date),
              DATE(o.order_purchase_timestamp), DAY)
  ) AS avg_delivery_days
FROM `TargetSql.orders` o
JOIN `TargetSql.customers` c 
  ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC
LIMIT 5;

#4.	Find out the top 5 states where the order delivery is really fast as compared to the estimated date of delivery. 
SELECT 
  c.customer_state,
  AVG(
    DATE_DIFF(DATE(o.order_estimated_delivery_date),
              DATE(o.order_delivered_customer_date), DAY)
  ) AS avg_early_days
FROM `TargetSql.orders` o
JOIN `TargetSql.customers` c 
  ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_early_days DESC
LIMIT 5;


#6.	Analysis based on the payments: 
#1.	Find the month on month no. of orders placed using different payment types. 

SELECT 
  EXTRACT(YEAR FROM o.order_purchase_timestamp) AS year,
  EXTRACT(MONTH FROM o.order_purchase_timestamp) AS month,
  p.payment_type,
  COUNT(DISTINCT o.order_id) AS total_orders
FROM `TargetSql.orders` o
JOIN `TargetSql.payments` p
ON o.order_id = p.order_id
GROUP BY year, month, p.payment_type
ORDER BY year, month;

#2.	Find the no. of orders placed on the basis of the payment installments that have been paid. 
SELECT 
  payment_installments,
  COUNT(DISTINCT order_id) AS total_orders
FROM `TargetSql.payments`
GROUP BY payment_installments
ORDER BY payment_installments;