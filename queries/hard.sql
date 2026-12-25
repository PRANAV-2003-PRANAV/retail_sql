--  Rank employees by salary within each department. Equal salaries must share rank with no gaps
SELECT e.employee_id,e.employee_name,d.department_name,e.salary,
  DENSE_RANK() OVER (
  PARTITION BY d.department_name
  ORDER BY e.salary DESC
) AS salary_rank
FROM employees e 
JOIN departments d
ON e.department_id = d.department_id;
--  For every customer, show each order and a running total of order values ordered by order_date
WITH order_totals AS (
    SELECT o.order_id,o.customer_id,o.order_date,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM orders o
    JOIN order_items oi
	ON o.order_id = oi.order_id
    GROUP BY o.order_id,o.customer_id,o.order_date
)
SELECT c.customer_name,ot.order_id,ot.order_date,ot.order_value,
    SUM(ot.order_value) OVER (
        PARTITION BY ot.customer_id
        ORDER BY ot.order_date, ot.order_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM order_totals ot
JOIN customers c
ON ot.customer_id = c.customer_id
ORDER BY c.customer_name,ot.order_date;
--  For each product, show its price and the average price of its category on the same row
SELECT product_id,product_name,category,selling_price,
      AVG(selling_price) OVER (
      PARTITION BY category 
	  ) AS category_avg_price
FROM products;
-- Find the top 3 highest-revenue products in each category
WITH product_revenue AS (
    SELECT p.product_id,p.product_name,p.category,
        SUM(o.quantity * o.unit_price) AS total_revenue
    FROM products p
    JOIN order_items o
	ON p.product_id = o.product_id
    GROUP BY p.product_id,p.product_name,p.category
),
ranked_products AS (
    SELECT product_id,product_name,category,total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_revenue
)
SELECT * FROM ranked_products
WHERE product_rank <= 3
ORDER BY category, product_rank;
-- For each customer, calculate the number of days between consecutive orders
SELECT customer_id,order_id,order_date,
    LAG(order_date) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS previous_order_date,
    DATEDIFF(
        order_date,
        LAG(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date
        )
    ) AS days_between_orders
FROM orders
ORDER BY customer_id, order_date;
--  For each employee, show the salary difference from the previous employee in salary order within the department
SELECT employee_id,employee_name,department_id,salary,
    LAG(salary) OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
    ) AS previous_employee_salary,
    salary - LAG(salary) OVER (
        PARTITION BY department_id
        ORDER BY salary DESC
    ) AS salary_difference
FROM employees
ORDER BY department_id, salary DESC;
-- Calculate a 3-order moving average of order value for each customer
WITH order_values AS (
    SELECT o.customer_id,o.order_id,o.order_date,
        SUM(o2.quantity * o2.unit_price) AS order_value
    FROM orders o
    JOIN order_items o2
        ON o.order_id = o2.order_id
    GROUP BY o.customer_id,o.order_id,o.order_date
)
SELECT customer_id,order_id,order_date,order_value,
    ROUND(AVG(order_value) OVER (
            PARTITION BY customer_id
            ORDER BY order_date, order_id
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2) AS moving_average
FROM order_values
ORDER BY customer_id, order_date, order_id;
-- Split customers with orders into 4 spending groups and return only the top quartile
WITH customer_spending AS (
    SELECT o.customer_id,SUM(o2.quantity * o2.unit_price) AS total_spending
    FROM orders o
    JOIN order_items o2
	ON o.order_id = o2.order_id
    GROUP BY o.customer_id
),
spending_groups AS (
    SELECT customer_id,total_spending,
	NTILE(4) OVER (
            ORDER BY total_spending DESC
        ) AS spending_group
    FROM customer_spending
)
SELECT customer_id,total_spending,spending_group
FROM spending_groups
WHERE spending_group = 1
ORDER BY total_spending DESC;
-- Using a CTE, identify customers whose total spending is higher than average customer spending
WITH customer_spending AS (
  SELECT o1.customer_id,SUM(o2.quantity*o2.unit_price) AS total_spending
  FROM orders o1
  JOIN order_items o2
  ON o1.order_id = o2.order_id
  GROUP BY o1.customer_id
),
average_spending AS (
  SELECT AVG(total_spending) AS avg_spending 
  FROM customer_spending
)
SELECT c.customer_id,c.total_spending,a.avg_spending
FROM customer_spending c
CROSS JOIN average_spending a 
WHERE c.total_spending > a.avg_spending
ORDER BY c.total_spending DESC;
-- Using multiple CTEs, calculate monthly revenue and month-over-month percentage change
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM orders o
    JOIN order_items oi
	ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),
previous_month_revenue AS (
    SELECT sales_month,total_revenue,
	  LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT sales_month,total_revenue,previous_month_revenue,
    ROUND(((total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0)) * 100,
        2) AS mom_percentage_change
FROM previous_month_revenue
ORDER BY sales_month;
-- Find the most recent order for each customer and return only that order
WITH ranked_orders AS (
  SELECT customer_id,order_id,order_date, 
  ROW_NUMBER() OVER (
   PARTITION BY customer_id
   ORDER BY order_date DESC, order_id DESC
  ) AS rn
  FROM orders
)
SELECT order_id,customer_id,order_date 
FROM ranked_orders 
WHERE rn = 1
ORDER BY customer_id; 
-- Find employees who earn more than their department's average salary using a CTE
WITH dept_salary AS (
   SELECT e.employee_name,e.salary,d.department_id,d.department_name,
    AVG(e.salary) OVER (
       PARTITION BY d.department_name
	) AS average_dept
   FROM employees e
   JOIN departments d 
   ON e.department_id = d.department_id
)
SELECT employee_name,salary,department_name,average_dept
FROM dept_salary
WHERE salary > average_dept;
-- Find customers who placed orders in two consecutive calendar months
WITH customer_months AS (
    SELECT DISTINCT customer_id,DATE_FORMAT(order_date, '%Y-%m') AS order_month
    FROM orders
),
previous_month AS (
    SELECT customer_id,order_month,
        LAG(order_month) OVER (
            PARTITION BY customer_id
            ORDER BY order_month
        ) AS prev_month
    FROM customer_months
)
SELECT DISTINCT customer_id
FROM previous_month
WHERE PERIOD_DIFF(
    REPLACE(order_month, '-', ''),
    REPLACE(prev_month, '-', '')
) = 1;
--  Find products whose sales quantity this quarter is more than twice their average monthly sales quantity
WITH monthly_sales AS (
    SELECT oi.product_id,
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity) AS monthly_quantity
    FROM orders o
    JOIN order_items oi
	ON o.order_id = oi.order_id
    WHERE QUARTER(o.order_date) = QUARTER(CURDATE())
      AND YEAR(o.order_date) = YEAR(CURDATE())
    GROUP BY oi.product_id,DATE_FORMAT(o.order_date, '%Y-%m')
),
product_average AS (
    SELECT product_id,AVG(monthly_quantity) AS avg_monthly_quantity
    FROM monthly_sales
    GROUP BY product_id
),
quarterly_sales AS (
    SELECT product_id,SUM(monthly_quantity) AS quarterly_quantity
    FROM monthly_sales
    GROUP BY product_id
)
SELECT p.product_id,p.product_name,qs.quarterly_quantity,
    ROUND(pa.avg_monthly_quantity, 2) AS avg_monthly_quantity
FROM quarterly_sales qs
JOIN product_average pa
ON qs.product_id = pa.product_id
JOIN products p
ON qs.product_id = p.product_id
WHERE qs.quarterly_quantity > 2 * pa.avg_monthly_quantity
ORDER BY qs.quarterly_quantity DESC;
-- Create a department salary leaderboard with employee count, average salary, highest salary and rank by average salary
WITH department_salary AS (
  SELECT d.department_id,d.department_name,
        COUNT(e.employee_id) AS employee_count,
        ROUND(AVG(e.salary),2) AS average_salary,
        MAX(e.salary) AS highest_salary
  FROM departments d
  JOIN employees e
  ON d.department_id = e.department_id
  GROUP BY d.department_id,d.department_name
)
SELECT department_id,department_name,employee_count,
       average_salary,highest_salary,
       DENSE_RANK() OVER (
          ORDER BY average_salary DESC
		) AS salary_rank
FROM department_salary
ORDER BY salary_rank;