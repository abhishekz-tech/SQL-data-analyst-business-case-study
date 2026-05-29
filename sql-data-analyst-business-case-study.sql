/*=========================================
SQL DATA ANALYST BUSINESS CASE STUDY
=========================================*/
CREATE DATABASE SQL_Data_Analyst_Project;

USE SQL_Data_Analyst_Project;
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(30)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(30),
    price DECIMAL(10,2)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE
);

CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT
);

-- Sample larger dataset
INSERT INTO Customers VALUES
(1,'Rahul','Mumbai'),(2,'Priya','Pune'),(3,'Amit','Delhi'),(4,'Neha','Mumbai'),
(5,'Rohan','Bangalore'),(6,'Sneha','Mumbai'),(7,'Vikas','Delhi'),(8,'Anjali','Ahmedabad'),
(9,'Karan','Pune'),(10,'Pooja','Mumbai');

INSERT INTO Products VALUES
(101,'Laptop','Electronics',55000),(102,'Phone','Electronics',25000),
(103,'Headphones','Accessories',2000),(104,'Keyboard','Accessories',1500),
(105,'Chair','Furniture',7000),(106,'Lamp','Furniture',1200),
(107,'Watch','Electronics',5000),(108,'Mouse','Accessories',800);

INSERT INTO Orders VALUES
(1001,1,'2025-01-10'),(1002,2,'2025-01-15'),(1003,3,'2025-02-01'),
(1004,1,'2025-02-10'),(1005,4,'2025-03-05'),(1006,5,'2025-03-15'),
(1007,6,'2025-04-01'),(1008,7,'2025-04-18'),(1009,2,'2025-05-01'),
(1010,8,'2025-05-12'),(1011,9,'2025-05-18'),(1012,10,'2025-06-01');

INSERT INTO Order_Details VALUES
(1,1001,101,1),(2,1001,103,2),(3,1002,102,1),(4,1002,108,2),
(5,1003,105,1),(6,1004,107,2),(7,1005,104,3),(8,1006,101,1),
(9,1007,106,2),(10,1008,102,1),(11,1009,103,4),(12,1010,105,1),
(13,1010,108,3),(14,1011,107,2),(15,1012,101,1);
select*from Orders;

/*========================================================
BUSINESS PROBLEMS & SQL SOLUTIONS
========================================================*/

/*========================================================
Q1. Find Top 10 Customers By Revenue
========================================================*/
SELECT c.customer_name,SUM(p.price * od.quantity) AS revenue
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
GROUP BY c.customer_name
ORDER BY revenue DESC
LIMIT 10;


/*========================================================
Q2. Calculate Total Revenue Generated
========================================================*/
SELECT SUM(p.price * od.quantity) AS total_revenue
FROM Products p
JOIN Order_Details od
ON p.product_id = od.product_id;


/*========================================================
Q3. Find Monthly Revenue Trend
========================================================*/

SELECT
YEAR(order_date) AS year_no,
MONTH(order_date) AS month_no,
SUM(price * quantity) AS revenue
FROM Orders o
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
GROUP BY YEAR(order_date),
MONTH(order_date)
ORDER BY year_no, month_no;

/*========================================================
Q4. Compare Current Month Revenue With Previous Month
========================================================*/
WITH MonthlySales AS (
SELECT MONTH(order_date) month_no,
SUM(price * quantity) revenue
FROM Orders o
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
GROUP BY MONTH(order_date)
)
SELECT month_no, revenue,
LAG(revenue) OVER(ORDER BY month_no) previous_month
FROM MonthlySales;

/*========================================================
Q5. Calculate Running Revenue Total
========================================================*/
WITH DailySales AS
(
SELECT
order_date,
SUM(price * quantity) revenue
FROM Orders o
JOIN Order_Details od ON o.order_id = od.order_id
JOIN Products p ON od.product_id = p.product_id
GROUP BY order_date
)
SELECT order_date,revenue,
SUM(revenue) OVER(ORDER BY order_date) running_total
FROM DailySales;


/*========================================================
Q6. Find Revenue Contribution Percentage By Category
========================================================*/

SELECT
category,
SUM(price * quantity) revenue,
ROUND(
SUM(price * quantity)*100.0/
SUM(SUM(price * quantity)) OVER(),2
) contribution_percentage
FROM Products p
JOIN Order_Details od
ON p.product_id = od.product_id
GROUP BY category;


/*========================================================
Q7. Find Top Product In Each Category
========================================================*/
WITH ProductSales AS
(
SELECT
category,
product_name,
SUM(price * quantity) revenue
FROM Products p
JOIN Order_Details od
ON p.product_id = od.product_id
GROUP BY category,product_name
)
SELECT * FROM
(
SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY category
ORDER BY revenue DESC
) rn
FROM ProductSales
)x
WHERE rn = 1;


/*========================================================
Q8. Find Top 3 Customers In Each City
========================================================*/
WITH CustomerSales AS
(
SELECT
city,
customer_name,
SUM(price * quantity) revenue
FROM Customers c
JOIN Orders o ON c.customer_id=o.customer_id
JOIN Order_Details od ON o.order_id=od.order_id
JOIN Products p ON od.product_id=p.product_id
GROUP BY city,customer_name
)
SELECT *
FROM
(
SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY city
ORDER BY revenue DESC
) rn
FROM CustomerSales
)x
WHERE rn <= 3;

/*========================================================
Q9. Find Customers Spending Above Average
========================================================*/
WITH CustomerRevenue AS
(
SELECT
customer_id,
SUM(price * quantity) revenue
FROM Orders o
JOIN Order_Details od ON o.order_id=od.order_id
JOIN Products p ON od.product_id=p.product_id
GROUP BY customer_id
)
SELECT *
FROM CustomerRevenue
WHERE revenue >
(
SELECT AVG(revenue)
FROM CustomerRevenue
);
/*========================================================
Q10. Find Total Orders Placed By Each Customer
Business Problem:
Identify customers who place the most orders.
========================================================*/

SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM Orders
GROUP BY customer_id
ORDER BY total_orders DESC;


/*========================================================
Q11. Find Top 5 Customers By Number Of Orders
Business Problem:
Identify loyal customers.
========================================================*/
SELECT
customer_id,
COUNT(order_id) AS total_orders
FROM Orders
GROUP BY customer_id
ORDER BY total_orders DESC
LIMIT 5;


/*========================================================
Q12. Find Highest Priced Product
Business Problem:
Identify premium products.
========================================================*/

SELECT *
FROM Products
ORDER BY price DESC
LIMIT 1;


/*========================================================
Q13. Find Lowest Priced Product
Business Problem:
Identify budget products.
========================================================*/

SELECT *
FROM Products
ORDER BY price
LIMIT 1;


/*========================================================
Q14. Find Revenue Generated By Each Product
Business Problem:
Measure product performance.
========================================================*/
SELECT p.product_name,
SUM(p.price * od.quantity) AS revenue
FROM Products p
JOIN Order_Details od
ON p.product_id = od.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;


/*========================================================
Q15. Find Average Product Price By Category
Business Problem:
Compare category pricing.
========================================================*/

SELECT
category,
AVG(price) AS avg_price
FROM Products
GROUP BY category;

/*========================================================
Q16. Find Customers From Mumbai
Business Problem:
Analyze customers by city.
========================================================*/

SELECT *
FROM Customers
WHERE city = 'Mumbai';

/*========================================================
Q17. Find Products Costing More Than 5000
Business Problem:
Identify premium products.
========================================================*/

SELECT *
FROM Products
WHERE price > 5000;


/*========================================================
Q18. Rank Products By Revenue
Business Problem:
Identify best performing products.
(Window Function)
========================================================*/

SELECT
p.product_name,
SUM(p.price * od.quantity) AS revenue,
RANK() OVER
(
ORDER BY SUM(p.price * od.quantity) DESC
) AS product_rank
FROM Products p
JOIN Order_Details od
ON p.product_id = od.product_id
GROUP BY p.product_name;


/*========================================================
Q19. Find Revenue Generated By Each City
Business Problem:
Identify top performing cities.
========================================================*/
SELECT
c.city,
SUM(p.price * od.quantity) AS revenue
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY c.city
ORDER BY revenue DESC;


/*========================================================
Q20. Find Running Total Revenue
Business Problem:
Track cumulative business growth.
(Window Function)
========================================================*/
WITH DailyRevenue AS
(
SELECT
o.order_date,
SUM(p.price * od.quantity) AS revenue
FROM Orders o
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY o.order_date
)
SELECT
order_date,revenue,
SUM(revenue) OVER
(
ORDER BY order_date
)
    AS running_total
FROM DailyRevenue;