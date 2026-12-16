SHOW VARIABLES LIKE 'local_infile';
USE superstore_db;

SELECT COUNT(*) FROM superstore;
SELECT * FROM superstore
LIMIT 5;
SELECT order_id, customer_name, sales
FROM superstore
LIMIT 10;
SELECT DISTINCT region
FROM superstore;
SELECT order_id,category,sales FROM superstore WHERE category='Furniture';
SELECT order_id,category,sales FROM superstore WHERE category='Technology'AND sales>1000;
SELECT order_id,category,sales FROM superstore WHERE category='Furniture'OR category='Office Supplies';
Select order_id,category,sales FROM superstore WHERE category IN('Furniture', 'Technology', 'Office Supplies');
Select order_id,category,sales FROM superstore WHERE sales BETWEEN 1000 AND 5000;
SELECT order_id,category,sales FROM superstore WHERE customer_name NOT LIKE 'A%';
SELECT DATABASE();
SELECT SUM(sales) AS total_sales
FROM superstore;
SELECT
    COUNT(*) AS total_orders,
    SUM(sales) AS total_sales,
    AVG(sales) AS average_sales,
    MIN(sales) AS minimum_sales,
    MAX(sales) AS maximum_sales,
    SUM(profit) AS total_profit
FROM superstore;
SELECT
    category,
    SUM(sales) AS total_sales
FROM superstore
GROUP BY category;
SELECT
    region,
    SUM(sales) AS total_sales
FROM superstore
GROUP BY region;
-- Region-wise order count
SELECT region, COUNT(*) AS total_orders
FROM superstore
GROUP BY region;
SELECT
    region,
    SUM(profit) AS total_profit
FROM superstore
GROUP BY region
HAVING SUM(profit) > 50000;
USE superstore_db;
SELECT DATABASE();
SELECT
    category,
    AVG(sales) AS average_sales
FROM superstore
GROUP BY category
HAVING AVG(sales) > 500;
SELECT category,AVG(profit) AS avg_profit FROM superstore GROUP BY category HAVING AVG(profit)>100;
SELECT
    region,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
FROM superstore
GROUP BY region
HAVING SUM(profit) > 20000 AND SUM(sales)>200000;
SELECT region,SUM(sales) AS total_sales FROM superstore  WHERE category='Technology'GROUP BY region HAVING SUM(sales)>100000; 
SELECT region,sum(sales) AS total_sales,AVG(profit) AS avg_sales FROM superstore WHERE category='Furniture' GROUP BY region HAVING AVG(profit)>50;
USE superstore_db;
SELECT
    a.customer_name,
    a.order_id AS order_1,
    b.order_id AS order_2
FROM superstore a
JOIN superstore b
ON a.customer_id = b.customer_id
AND a.row_id < b.row_id
LIMIT 10;
SELECT
    a.category,
    b.region
FROM
    (SELECT DISTINCT category FROM superstore) a
CROSS JOIN
    (SELECT DISTINCT region FROM superstore) b;
SELECT order_id,profit FROM superstore WHERE profit >(SELECT AVG(profit)FROM superstore);
SELECT order_id,customer_name,sales FROM superstore WHERE sales=(SELECT MAX(sales)FROM superstore);
SELECT category,total_sales FROM superstore GROUP BY category HAVING AVG(sales)<(SELECT SUM(sales)FROM superstore);
SELECT DATABASE();
USE superstore_db;
SELECT region,SUM(sales) AS total_sales FROM superstore WHERE category='technology' GROUP BY region HAVING SUM(sales)>100000;
SELECT order_id,customer_name,sales FROM superstore WHERE sales>(SELECT AVG(sales) FROM superstore);
SELECT customer_id,order_id,category FROM superstore WHERE category IN ('Technology');
WITH region_profit AS (
    SELECT
        region,
        SUM(profit) AS total_profit
    FROM superstore
    WHERE category = 'Technology'
    GROUP BY region
)
SELECT *
FROM region_profit
WHERE total_profit > 10000;
SELECT DISTINCT customer_id,customer_name FROM superstore WHERE customer_id NOT IN(SELECT customer_id FROM superstore WHERE category='furniture'); 
SELECT
    order_id,
    category,
    sales
FROM superstore
WHERE sales > ALL (
    SELECT AVG(sales)
    FROM superstore
    GROUP BY category
);
SELECT  customer_id, customer_name
FROM superstore
WHERE EXISTS(
    SELECT customer_id
    FROM superstore
    WHERE category = 'Technology'
);
SELECT
    order_id,
    category,
    sales,
    ROW_NUMBER() OVER (
        ORDER BY sales DESC
    ) AS row_num
FROM superstore
LIMIT 10;
SELECT
    category,
    order_id,
    sales,
    ROW_NUMBER() OVER (
        PARTITION BY category
        ORDER BY sales DESC
    ) AS category_row
FROM superstore
LIMIT 10;
SELECT
    order_id,
    sales,
    LAG(sales) OVER (
        ORDER BY order_date
    ) AS previous_sales
FROM superstore
LIMIT 10;
SELECT
    order_id,
    sales,
    LEAD(sales) OVER (
        ORDER BY order_date
    ) AS next_sales
FROM superstore
LIMIT 10;
SELECT
    order_id,
    order_date,
    sales,
    LAG(sales) OVER (
        ORDER BY order_date, row_id
    ) AS previous_sales,
    LEAD(sales) OVER (
        ORDER BY order_date, row_id
    ) AS next_sales
FROM superstore
LIMIT 10;
SELECT
    order_id,
    order_date,
    sales,
    LAG(sales) OVER (
        ORDER BY order_date, row_id
    ) AS previous_sales,
    sales - LAG(sales) OVER (
        ORDER BY order_date, row_id
    ) AS sales_difference
FROM superstore
LIMIT 10;
SELECT region,SUM(sales) AS total_sales,SUM(profit) AS total_profit FROM superstore GROUP BY region ORDER BY total_sales DESC;
SELECT category,SUM(sales) AS total_sales,AVG(profit) AS avg_profit FROM superstore GROUP BY category HAVING AVG(profit)>50 ORDER BY avg_profit DESC;
SELECT customer_id,customer_name,SUM(sales) AS total_sales FROM superstore GROUP BY customer_id,customer_name HAVING SUM(sales)>5000 ORDER BY total_sales DESC;
SELECT
    MONTH(order_date) AS sales_month,
    SUM(sales) AS total_sales
FROM superstore
WHERE YEAR(order_date) = 2017
GROUP BY MONTH(order_date)
ORDER BY total_sales DESC;
SELECT customer_id,customer_name,SUM(sales) AS total_sales FROM superstore GROUP BY customer_id,customer_name ORDER BY total_sales DESC LIMIT 5;
SELECT category,AVG(discount) AS avg_discount,SUM(profit) AS total_profit FROM superstore GROUP BY category ORDER BY avg_discount DESC;
SELECT
    ship_mode,
    AVG(DATEDIFF(ship_date, order_date)) AS avg_delivery_days
FROM superstore
GROUP BY ship_mode
ORDER BY avg_delivery_days ASC;
SELECT COUNT(DISTINCT order_id) AS total_orders,customer_id,customer_name FROM superstore GROUP BY customer_id,customer_name HAVING COUNT(DISTINCT order_id)>1 ORDER BY total_orders DESC;
WITH product_sales AS (
    SELECT
        category,
        product_name,
        SUM(sales) AS total_sales
    FROM superstore
    GROUP BY category, product_name
),
ranked_products AS (
    SELECT
        category,
        product_name,
        total_sales,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_sales DESC
        ) AS product_rank
    FROM product_sales
)
SELECT
    category,
    product_name,
    total_sales,
    product_rank
FROM ranked_products
WHERE product_rank = 1
ORDER BY category;