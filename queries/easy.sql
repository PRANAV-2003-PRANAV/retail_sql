-- List all customers from Chennai
SELECT customer_name FROM customers WHERE city = "Chennai";
-- Display active products with product name, category and price, sorted by price descending
SELECT product_name,category,selling_price FROM products
ORDER BY selling_price DESC;
-- Count the total number of orders
SELECT COUNT(*) AS total FROM orders;
-- Find all orders whose status is 'Cancelled'
SELECT * FROM orders WHERE order_status = "Cancelled";
-- Display the distinct cities of customers
SELECT DISTINCT city FROM customers;
-- Find products priced between 500 and 5,000 inclusive
SELECT product_name,category,selling_price,stock_quantity FROM products 
WHERE selling_price BETWEEN 500 AND 5000;
-- List customers who have not provided an email address
SELECT customer_name FROM customers WHERE email IS NULL;
-- Find customers whose names start with 'A'
SELECT customer_name FROM customers WHERE customer_name LIKE "A%";
-- Display the 10 most recent orders
SELECT order_date,order_status FROM orders ORDER BY order_date DESC LIMIT 10;
-- Show each order_id and its calculated line value (quantity × unit_price) for every order item
SELECT o1.order_id,
       (o2.quantity * o2.unit_price) AS order_items_cost 
FROM orders o1
JOIN order_items o2
ON o1.order_id = o2.order_id;
-- Count customers in each city
SELECT city,COUNT(*) AS city_count 
FROM customers GROUP BY city;
-- Show the average product price for each category, rounded to 2 decimals
SELECT category,ROUND(AVG(selling_price),2) AS average_product_price
FROM products GROUP BY category;
-- List employees whose manager_id is NULL
SELECT employee_name FROM employees WHERE manager_id IS NULL;
-- Find orders placed during 2025
SELECT * FROM orders WHERE YEAR(order_date) = 2025;
-- Display each order with the customer's name and order date
SELECT o.order_id,c.customer_name,o.order_date
FROM orders o
INNER JOIN customers c 
ON o.customer_id = c.customer_id;
-- 