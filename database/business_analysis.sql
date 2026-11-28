-- /**1. Order & Sales Performance Analysis**/

-- Q1: How are orders distributed across the different order statuses?
WITH order_status_categories AS (
    SELECT order_status,
           COUNT(order_id) AS count
    FROM orders
    GROUP BY order_status
)
SELECT order_status AS "Order Status",
       count AS "Total Orders",
       ROUND((count * 100.0 / SUM(count) OVER ())::NUMERIC, 2) AS "Total Orders(%)"
FROM order_status_categories
ORDER BY "Total Orders" DESC;

-- Q2: How do the annual and monthly trends in the number of orders and sales value change?
-- Yearly Trend
SELECT purchase_year AS "Purchase Year",
COUNT(order_id) as "Total Orders",
ROUND((SUM(payment_value) / 1000000 )::NUMERIC, 2) as "Total Sales(M$)",
ROUND((SUM(payment_value) / COUNT(order_id))::NUMERIC, 2) AS "AVG Saels($)"
FROM orders
GROUP BY "Purchase Year"
ORDER BY "AVG Saels($)" DESC;

-- Monthly Trend
SELECT purchase_month_name AS "Purchase Month",
COUNT(order_id) as "Total Orders",
ROUND((SUM(payment_value) / 1000000)::NUMERIC, 2) as "Total Sales(M$)"
FROM orders
GROUP BY "Purchase Month"
ORDER BY "Total Orders" DESC;

-- Daily Trend
SELECT purchase_day_name AS "Purchase Days",
COUNT(order_id) AS "Total Orders",
ROUND((SUM(payment_value) / 1000000)::NUMERIC, 2) as "Total Sales(M$)"
FROM orders
GROUP BY "Purchase Days"
ORDER BY "Total Sales(M$)" DESC;

-- Q3: How does order volume differ across days of the week and days of the month?
SELECT 
    purchase_day AS "Purchase Days",
    ROUND(
        SUM(payment_value / 1000000)::NUMERIC, 2
        ) as "Total Sales(M$)"
FROM orders
GROUP BY "Purchase Days"
ORDER BY "Total Sales(M$)" DESC
LIMIT 5;

-- Q4: What proportion of orders contain a single item, and what proportion contain multiple items?
SELECT
    CASE
        WHEN unique_products = 1 THEN 'Mono'
        ELSE 'Multi'
    END AS "Product Type",
    COUNT(*) AS "Total Orders",
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) over (),
        2
    ) as "Total Orders(%)"
FROM orders
GROUP BY
    CASE
        WHEN unique_products = 1 THEN 'Mono'
        ELSE 'Multi'
    END;

-- Q5: How are customer orders geographically distributed?

-- States
WITH customer_dist_state AS (
    SELECT 
        customer_state,
        COUNT(order_id) AS count
    FROM orders
    GROUP BY customer_state
)
SELECT customer_state AS "Customer State",
       count AS "Total Orders",
       ROUND(
        count * 100.0 / SUM(count) OVER () ,2
        ) AS "Total Orders(%)"
FROM customer_dist_state
ORDER BY "Total Orders" DESC
LIMIT 5;

-- Cities
WITH customer_dist_city AS (
    SELECT 
        customer_city,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_city
)
SELECT customer_city AS "Custoemr City",
       total_orders AS "Total Orders",
       ROUND(
            total_orders * 100.0 / SUM(total_orders) OVER () ,2
        ) AS "Total Orders(%)"
FROM customer_dist_city
ORDER BY "Total Orders" DESC
LIMIT 5;

-- Q6: What proportion of orders have been delivered to customers, and what are the statuses of the remaining orders?


-- /**2. Customer Behavior Analysis**/
-- Q1: What proportion of customers make repeat purchases?
SELECT 
    customer_type AS "Customer Type",
    COUNT(DISTINCT customer_unique_id) as "Total Customers",
    ROUND(
        (COUNT(DISTINCT customer_unique_id) * 100.0 / SUM(COUNT(DISTINCT customer_unique_id)) OVER ()), 2
        ) AS "Total Customers(%)"
FROM orders
GROUP BY "Customer Type";

-- Q2: Do new and returning customers show different purchasing or payment patterns?
SELECT 
    customer_type AS "Customer Type",
    ROUND(AVG(payment_value)::NUMERIC, 2) AS "AOV($)",
    COUNT(order_id) / COUNT(DISTINCT customer_unique_id) AS "Average Order Per Customer",
    ROUND((COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER ())::NUMERIC, 2) AS "Total Orders(%)",
    ROUND(
        (SUM(payment_value)/1000000)::NUMERIC, 2
    ) AS "Total Sales(M$)",
    ROUND((AVG(item_count))::NUMERIC, 0) AS "Avergae Items Per Order"
FROM orders
GROUP BY "Customer Type";

-- New Customers
SELECT
    payment_plan AS "Payment Plan",
    COUNT(order_id) AS "Total Orders",
    ROUND(
        (COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Orders(%)"
FROM orders
WHERE customer_type = 'One-time'
GROUP BY "Payment Plan";

-- Returning Customers
SELECT
    payment_plan AS "Payment Plan",
    COUNT(order_id) AS "Total Orders",
    ROUND(
        (COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Orders(%)"
FROM orders
WHERE customer_type = 'Repeat'
GROUP BY "Payment Plan";

-- Q3: How does customer purchasing behavior change across different time periods?
SELECT
    purchase_month_name AS "Purchase Month Name",
    purchase_month AS "Purchase Month",
    COUNT(order_id) AS "Total Orders",
    COUNT(DISTINCT customer_unique_id) AS "Total Customers",
    ROUND(
        (SUM(payment_value) / COUNT(DISTINCT customer_unique_id))::NUMERIC ,2
        ) AS "AOV($)",
    COUNT(order_id) / COUNT(DISTINCT customer_unique_id) AS "Total Orders Per Customers",
    ROUND(
        (COUNT(DISTINCT customer_unique_id) - COUNT(DISTINCT CASE WHEN customer_type = 'One-time' THEN customer_unique_id END)) * 100.0 / COUNT(DISTINCT customer_unique_id)::NUMERIC, 2
        ) AS "Old Customers Rate",
    ROUND(
        (SUM(payment_value) / 1000000)::NUMERIC, 2
        ) AS "Total Sales(M$)"
FROM orders
GROUP BY "Purchase Month Name", "Purchase Month"
ORDER BY "Purchase Month" ASC;

-- /**Delivery and Logistics Performance Analysis**/

-- Q1: What percentage of orders were delivered to customers on time?

WITH delivery_performance AS (
    SELECT delivery_status,
           COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY delivery_status
)
SELECT delivery_status AS "Delivery Status",
       total_orders AS "Total Orders",
       ROUND(
        (total_orders * 100.0 / SUM(total_orders) OVER ())::NUMERIC, 2
        ) AS "Total Orders(%)"
FROM delivery_performance
ORDER BY "Total Orders" DESC;

-- Q2: What percentage of orders were handed over to the shipping company on time?

WITH carrier_performance AS (
    SELECT carrier_status,
           COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY carrier_status
)
SELECT 
    carrier_status AS "Carrier Status",
    total_orders AS "Total Orders",
    ROUND(
        (total_orders * 100.0 / SUM(total_orders) OVER ())::NUMERIC, 2
    ) AS "Total Orders(%)"
FROM carrier_performance
ORDER BY "Total Orders" DESC;

-- Q3: How does actual delivery time compare with estimated delivery time?
SELECT
    ROUND((AVG(order_customer_duration))::NUMERIC, 2) AS "AVG Order Customer Duration(days)",
    ROUND((AVG(carrier_delay))::NUMERIC, 2) AS "AVG Carrier Delay(Days)",
    ROUND((AVG(delivery_delay))::NUMERIC, 2) AS "AVG Delivery Delay(Days)"
FROM orders;

-- Q4: How does delivery performance differ across geographical areas?
-- Cusotmer State
SELECT
    customer_state AS "Cusotmer State",
    COUNT(order_id) AS "Total Orders",
    ROUND((AVG(delivery_delay))::NUMERIC, 2) AS "AVG Delivery Delay(Days)"
FROM orders
GROUP BY "Cusotmer State"
ORDER BY "Total Orders" DESC
LIMIT 5;

-- Cusotmer City
SELECT
    customer_city AS "Customer City",
    COUNT(order_id) AS "Total Orders",
    ROUND((AVG(delivery_delay))::NUMERIC, 2) AS "AVG Delivery Delay(Days)"
FROM orders
GROUP BY "Customer City"
ORDER BY "Total Orders" DESC
LIMIT 5;

-- Q5: What is the relationship between shipping costs, product characteristics, and order value?
SELECT
    product_volume_category,
    ROUND((AVG(price))::NUMERIC, 2) AS "AVG Price($)",
    ROUND((AVG(freight_value))::NUMERIC, 2) AS "AVg Freight Value($)"
FROM order_items
GROUP BY product_volume_category;

-- SELECT
--     ROUND(
--         (PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY order_customer_duration))::NUMERIC, 2
--         ) AS "Med Customer Duration(days)",
--     ROUND((AVG(order_customer_duration))::NUMERIC, 2) AS "AVG Customer Duration(days)",
--     ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY carrier_delay))::NUMERIC, 2
--     ) AS "Med Carrier Delay(Days)",
--     ROUND((AVG(carrier_delay))::NUMERIC, 2) AS "AVG Carrier Delay(Days)",
--     ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_delay))::NUMERIC, 2
--     ) AS "Med Delivery Delay(Days)",
--     ROUND((AVG(delivery_delay))::NUMERIC, 2) AS "AVG Delivery Delay(Days)"
-- FROM orders;

-- Q6: Identify states with different combinations of order volume and delivery delays.
-- Cusotmer City With Largest Delivery Delay
SELECT
    customer_state,
    COUNT(order_id) AS "Toal Orders",
    ROUND((COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Pct",
    ROUND(
        (AVG(delivery_delay))::NUMERIC, 2
        ) AS "AVG Delivery Delay(Days)"
FROM orders
GROUP BY customer_state
ORDER BY "AVG Delivery Delay(Days)" DESC
LIMIT 1;

-- Cusotmer City With Smallest Delivery Delay
SELECT
    customer_state,
    COUNT(order_id) AS "Toal Orders",
    ROUND((COUNT(order_id) * 100.0 / SUM(COUNT(order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Pct",
    ROUND(
        (AVG(delivery_delay))::NUMERIC, 2
        ) AS "AVG Delivery Delay(Days)"
FROM orders
GROUP BY customer_state
ORDER BY "AVG Delivery Delay(Days)" ASC
LIMIT 1;

-- /** 5. Product and Seller Performance Analysis**/
-- Q1: Which product category generates the highest sales?
SELECT
    product_category_name AS "Product Category Name",
    ROUND((SUM(price) / 1000000)::NUMERIC, 2) AS "Total Sales(M$)"
FROM order_items
GROUP BY "Product Category Name"
ORDER BY "Total Sales(M$)" DESC;

-- Q2: Which product category has the highest number of orders?
SELECT
    product_category_name AS "Product Category Name",
    COUNT(DISTINCT order_id) AS "Total Orders",
    ROUND(
        (COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Orders(%)"
FROM order_items
GROUP BY "Product Category Name"
ORDER BY "Total Orders" DESC
LIMIT 5;

-- Q3: Which sellers account for the largest share of sales?
SELECT
    seller_id,
    ROUND(
        (SUM(price) / 1000000)::NUMERIC, 2
        ) AS "Total Sales(M$)",
    ROUND(
        (SUM(price) * 100.0 / SUM(SUM(price)) OVER ())::NUMERIC, 2
        ) AS "Total Sales(%)"
FROM order_items
GROUP BY seller_id
ORDER BY "Total Sales(M$)" DESC
LIMIT 10;
--
SELECT
       SUM(total_sales) FILTER(WHERE seller_rank <= 5) AS "Top 5 Total Sales(M$)",
       SUM(total_sales_pct) FILTER(WHERE seller_rank <= 5) AS "Top 5 Total Sales(%)",
       SUM(total_sales) FILTER(WHERE seller_rank <= 10) AS "Top 10 Total Sales(M$)",
       SUM(total_sales_pct) FILTER(WHERE seller_rank <= 10) AS "Top 10 Total Sales(%)",
       SUM(total_sales) FILTER(WHERE seller_rank <= 20) AS "Top 20 Total Sales(M$)",
       SUM(total_sales_pct) FILTER(WHERE seller_rank <= 20) AS "Top 20Total Sales(%)",
       SUM(total_sales) FILTER(WHERE seller_rank <= 300) AS "Top 300 Total Sales(M$)",
       SUM(total_sales_pct) FILTER(WHERE seller_rank <= 300) AS "Top 300 Total Sales(%)"
FROM
(SELECT seller_id,
       COUNT(*) AS item_volume,
       ROUND((SUM(price) / 1000000)::NUMERIC, 2) AS total_sales,
       ROUND((SUM(price) * 100.0 / SUM(SUM(price)) OVER ())::NUMERIC, 2) AS total_sales_pct,
       ROW_NUMBER() OVER (ORDER BY SUM(price) DESC) AS seller_rank
FROM order_items
GROUP BY seller_id
) ranked_sellers;

-- Q4: How does shipping cost compare with product price across different categories?
SELECT 
    product_category_name AS "Product Category Name",
    ROUND((SUM(freight_value) * 100.0 / SUM(price))::NUMERIC, 2
    ) AS "Freight Ratio(%)"
FROM order_items
GROUP BY "Product Category Name"
ORDER BY "Freight Ratio(%)" DESC;

-- Q5: Are product dimensions related to shipping costs or sales performance?
SELECT
    product_volume_category AS "Product Volume Categpry",
    ROUND(
        (AVG(freight_value))::NUMERIC, 2
        ) AS "Freight Value($)",
    ROUND(
        (SUM(price) / 1000000)::NUMERIC, 2
    ) AS "Total Sales(M$)"
FROM order_items
GROUP BY "Product Volume Categpry";

-- Q6: Do categories with more active sellers also generate higher sales?
SELECT
    product_category_name AS "Product Volume Categpry",
    COUNT(DISTINCT seller_id) AS "Total Sellers",
    ROUND(
        (SUM(price) / 1000000)::NUMERIC, 2
    ) AS "Total Sales(M$)",
    ROUND(
        ((SUM(price) / COUNT(DISTINCT seller_id))/1000)::NUMERIC, 2
    ) AS "Total Sales Per Seller(K$)"
FROM order_items
GROUP BY "Product Volume Categpry"
ORDER BY "Total Sales Per Seller(K$)" DESC
LIMIT 10;

-- /** 6. Payment Behavior Analysis **/
-- Q1: Which payment method accounts for the highest monetary value of payments?
SELECT
    payment_type AS "Payment Type",
    COUNT(DISTINCT order_id) AS "Total Orders",
    ROUND(
        (COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Orders(%)",
    ROUND((SUM(payment_value) / 1000000)::NUMERIC, 2
    ) AS "Total Sales(M$)",
    ROUND(
        (SUM(payment_value) * 100.0 / SUM(SUM(payment_value)) OVER ())::NUMERIC, 2
    ) AS "Total sales(%)"
FROM order_payments
GROUP BY "Payment Type"
ORDER BY "Total Sales(M$)" DESC;

-- Q2: What proportion of orders are paid for in installments?
SELECT
    payment_plan AS "Pamyent Plan",
    COUNT(DISTINCT order_id) AS "Total Orders",
    ROUND(
        (COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER ())::NUMERIC, 2 
    ) AS "Total Orders(%)"
FROM orders
GROUP BY "Pamyent Plan";

-- Q3: Which installment plan or number of installments is most common?
SELECT payment_installments,
    COUNT(DISTINCT order_id) AS "Total Orders",
    ROUND(
        (
            COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER ()
        )::NUMERIC,
        2
    ) AS "Total Orders(%)"
FROM order_payments
WHERE payment_plan = 'Installment'
GROUP BY payment_installments
ORDER BY "Total Orders" DESC;

-- Q4: Are higher-value orders associated with a greater number of installments?
SELECT
    payment_installments AS "Payment Installments",
    ROUND((AVG(payment_value))::NUMERIC, 2) AS "AVG Price($)"
FROM order_payments
GROUP BY "Payment Installments"
ORDER BY "AVG Price($)" DESC;



-- Q5: Do orders with multiple payment records show a different pattern in terms of order value?
SELECT payment_sequence_type AS "Payment Sequence Type",
    ROUND(
        (AVG(payment_value))::NUMERIC, 2
        ) AS "AVG Price($)"
FROM order_payments
GROUP BY "Payment Sequence Type"
ORDER BY "AVG Price($)" DESC;

SELECT
    payment_sequential AS "Payment Sequential",
    ROUND(
        (AVG(payment_value))::NUMERIC, 2
        ) AS "AVG Price($)"
FROM order_payments
GROUP BY "Payment Sequential"
ORDER BY "AVG Price($)" DESC;
-- Q6: Do new and returning customers have different payment patterns?
WITH customer_type_payment_method AS (
    SELECT customer_type,
        COUNT(payment_plan) AS total_record,
        ROUND(
            (SUM(payment_value) / COUNT(payment_value))::NUMERIC, 2
            ) AS aov,
        ROUND(
            (SUM(payment_value) / 1000000)::NUMERIC, 2
           ) AS total_revenue,
        COUNT(CASE WHEN payment_plan = 'Cash' Then 1 END) AS cash,
        COUNT(CASE WHEN payment_plan = 'Installment' Then 1 END) AS Installment
    FROM orders
    GROUP BY customer_type
)
SELECT
    customer_type AS "Customer Type",
    aov AS "AOV($)",
    total_revenue AS "Total Revenue(M$)",
    ROUND(cash * 100.0 / total_record::NUMERIC, 2) AS "Cash",
    ROUND(installment * 100.0 / total_record::NUMERIC, 2) AS "Installment"
FROM customer_type_payment_method

-- /** 7. Customer Satisfaction and Review Analysis **/
-- Q1: Distribution of ratings recorded in customer reviews
SELECT
    review_score AS "Review Score",
    COUNT(review_id) AS "Total Reviews",
    ROUND(
        (COUNT(review_id) * 100.0 / SUM(COUNT(review_id)) OVER ())::NUMERIC, 2
    ) AS "Total Reviews(%)"
FROM order_reviews
GROUP BY "Review Score"
ORDER BY "Total Reviews(%)" DESC;

-- Q2: Proportion of negative reviews
WITH reviews_dist AS (
    SELECT
        order_id,
        CASE
            WHEN review_score >= 3 THEN 'Possitive Reviews'
            ELSE 'Negative Reviews'
        END AS reviews_type
    FROM order_reviews
)
SELECT
    reviews_type AS "Review Type",
    COUNT(DISTINCT order_id) AS "Total Reviews",
    ROUND(
        (COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER ())::NUMERIC, 2
    ) AS "Total Reviews(%)"
FROM reviews_dist
GROUP BY "Review Type";

-- Q3: Proportion of reviews without text or a title
WITH reviews_context AS (
    SELECT
        review_id,
        CASE
            WHEN review_comment_message = 'No Comment' THEN 'Without Comment'
            ELSE 'With Comment'
        END AS reviews_text_type
    FROM order_reviews
)   
SELECT
    reviews_text_type AS "Review Type",
    COUNT(DISTINCT review_id) AS "Total Reviews",
    ROUND(
        (COUNT(DISTINCT review_id) * 100.0 / SUM(COUNT(DISTINCT review_id)) OVER ())::NUMERIC, 2
    ) AS "Total Reviews(%)"
FROM reviews_context
GROUP BY "Review Type";

-- Q4: Average response time to customer reviews
SELECT
    ROUND(
        (AVG(comment_response_time))::NUMERIC, 2
        ) AS "AVG Response Time(Days)"
FROM order_reviews

-- Q5: Differences in response times to positive and negative reviews
WITH reviews_dist AS (
    SELECT
        comment_response_time,
        CASE
            WHEN review_score >= 3 THEN 'Possitive Reviews'
            ELSE 'Negative Reviews'
        END AS reviews_type
    FROM order_reviews
)
SELECT
    reviews_type AS "Review Type",
    ROUND((AVG(comment_response_time))::NUMERIC, 2)
     AS "AVG Response Time(Days)"
FROM reviews_dist
GROUP BY "Review Type";

-- Q6: Changes in the number of reviews and satisfaction over time
-- Year = 2016
WITH reviews_period AS (
    SELECT
        review_id,
        review_score,
        EXTRACT(MONTH FROM review_creation_date::DATE) AS reviews_month,
        EXTRACT(YEAR FROM review_creation_date::DATE) AS reviews_year
    FROM order_reviews
)
SELECT
    reviews_month,
    COUNT(review_id) AS "Total Reviews",
    ROUND(
        (AVG(review_score))::NUMERIC, 2
    ) AS "AVG Reviews Score"
FROM reviews_period
WHERE reviews_year = 2016
GROUP BY reviews_month
ORDER BY reviews_month;

-- Year = 2017
WITH reviews_period AS (
    SELECT
        review_id,
        review_score,
        EXTRACT(MONTH FROM review_creation_date::DATE) AS reviews_month,
        EXTRACT(YEAR FROM review_creation_date::DATE) AS reviews_year
    FROM order_reviews
)
SELECT
    reviews_month,
    COUNT(review_id) AS "Total Reviews",
    ROUND(
        (AVG(review_score))::NUMERIC, 2
    ) AS "AVG Reviews Score"
FROM reviews_period
WHERE reviews_year = 2017
GROUP BY reviews_month
ORDER BY reviews_month;

-- Year = 2018
WITH reviews_period AS (
    SELECT
        review_id,
        review_score,
        EXTRACT(MONTH FROM review_creation_date::DATE) AS reviews_month,
        EXTRACT(YEAR FROM review_creation_date::DATE) AS reviews_year
    FROM order_reviews
)
SELECT
    reviews_month,
    COUNT(review_id) AS "Total Reviews",
    ROUND(
        (AVG(review_score))::NUMERIC, 2
    ) AS "AVG Reviews Score"
FROM reviews_period
WHERE reviews_year = 2018
GROUP BY reviews_month``
ORDER BY reviews_month;

