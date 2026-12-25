-- Show customer name, order_id and order_date. Include customers who have never placed an order
SELECT c.customer_name,o.order_id,o.order_date 
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id;
-- For each order item, display customer name, product name, quantity and unit_price
SELECT c.customer_name,p.product_name,o1.quantity,o1.unit_price 
FROM order_items o1
JOIN orders o2 
ON o1.order_id = o2.order_id
JOIN customers c
ON o2.customer_id = c.customer_id
JOIN products p 
ON o1.product_id = p.product_id;
-- Find customers who have placed more than 3 orders
SELECT c.customer_id,c.customer_name,COUNT(o.order_id) AS no_of_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.customer_name
HAVING COUNT(o.order_id) > 3;
-- Find products that have never been ordered
SELECT p.product_id,p.product_name 
FROM products p
LEFT JOIN order_items o
ON p.product_id = o.product_id 
WHERE o.product_id IS NULL;
-- Show total amount spent by each customer, highest spending first
SELECT c.customer_id,c.customer_name,
       SUM(o1.quantity*o1.unit_price) AS total
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items o1
ON o.order_id = o1.order_id
GROUP BY c.customer_id,c.customer_name
ORDER BY total DESC;
-- Find employees who earn more than the average salary of all employees
SELECT employee_name,salary FROM employees 
WHERE salary > (SELECT AVG(salary)
FROM employees);
-- Find the second-highest product price without using LIMIT or OFFSET
SELECT MAX(selling_price) AS second_highest FROM products
WHERE selling_price < (SELECT MAX(selling_price) 
FROM products);
-- List customers who have placed at least one order using EXISTS
SELECT c.customer_id,c.customer_name
FROM customers c 
WHERE EXISTS (
  SELECT 1 FROM orders o
   WHERE o.customer_id = c.customer_id
);
-- Find orders whose total value is greater than the average order value
SELECT order_id, SUM(quantity * unit_price) AS order_total
FROM order_items
GROUP BY order_id
HAVING SUM(quantity * unit_price) > (
    SELECT AVG(order_total)
    FROM (
        SELECT SUM(quantity * unit_price) AS order_total
        FROM order_items
        GROUP BY order_id
    ) AS order_totals
)
ORDER BY order_total DESC;
-- For each category, find the product(s) with the highest price
SELECT p.product_id,p.product_name,p.category,p.selling_price
FROM products p
WHERE p.selling_price = (
      SELECT MAX(p2.selling_price)
	  FROM products p2
      WHERE p.category = p2.category
);
-- Show monthly sales totals in YYYY-MM format
SELECT
    DATE_FORMAT(o1.order_date, '%Y-%m') AS sales_month,
    SUM(o2.quantity * o2.unit_price) AS total_sales
FROM orders o1
JOIN order_items o2
    ON o1.order_id = o2.order_id
GROUP BY DATE_FORMAT(o1.order_date, '%Y-%m')
ORDER BY sales_month;
-- Find customers who ordered products from the Electronics category
SELECT  DISTINCT c.customer_name,p.product_name 
FROM customers c
JOIN orders o 
ON c.customer_id = o.customer_id
JOIN order_items o1
ON o.order_id = o1.order_id
JOIN products p 
ON o1.product_id = p.product_id
WHERE p.category = "Electronics";
-- Display each employee with their manager's name
SELECT e.employee_id,e.employee_name,(m.employee_name) AS manager_name
FROM employees e
LEFT JOIN employees m 
ON e.employee_id = m.employee_id;
-- Find departments whose average employee salary is greater than 50,000
SELECT d.department_name,AVG(e.salary) AS average_salary
FROM departments d
JOIN employees e 
ON d.department_id = e.department_id
GROUP BY d.department_id,d.department_name
HAVING AVG(e.salary) > 50000;
-- Find customers whose total spending is higher than average customer spending
WITH customer_spending AS (
SELECT c.customer_id,c.customer_name,SUM(oi.quantity * oi.unit_price) AS total_spending
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
),
average_spending AS (
  SELECT AVG(total_spending) AS avg_spending FROM customer_spending
)
SELECT
    cs.customer_id,
    cs.customer_name,
    cs.total_spending
FROM customer_spending cs
CROSS JOIN average_spending av
WHERE cs.total_spending > av.avg_spending
ORDER BY cs.total_spending DESC;
-- Calculate each order's total value and return only orders above 10,000
SELECT order_id,SUM(quantity * unit_price) AS order_total
FROM order_items
GROUP BY order_id
HAVING SUM(quantity * unit_price) > 10000
ORDER BY order_total DESC;
-- Find the latest order date for each customer, including customers with no orders
SELECT c.customer_id,c.customer_name,MAX(o.order_date) AS latest_order_date
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.customer_name
ORDER BY latest_order_date DESC;
-- Find products priced above the average price of their own category
SELECT p.product_id,p.product_name,p.category,p.selling_price
FROM products p
WHERE p.selling_price > (
    SELECT AVG(p2.selling_price)
    FROM products p2
    WHERE p2.category = p.category
)
ORDER BY p.category, p.selling_price DESC;
-- Show every department and its employee count, including departments with zero employees
SELECT d.department_id,d.department_name,COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e
ON d.department_id = e.department_id
GROUP BY d.department_id,d.department_name
ORDER BY employee_count DESC;
-- Find customers who have ordered from at least 3 different product categories
SELECT c.customer_id,c.customer_name,COUNT(DISTINCT p.category) AS total_categories
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
JOIN order_items o1
ON o.order_id = o1.order_id
JOIN products p
ON oi.product_id = p.product_id
GROUP BY c.customer_id,c.customer_name
HAVING COUNT(DISTINCT p.category) >= 3
ORDER BY total_categories DESC;