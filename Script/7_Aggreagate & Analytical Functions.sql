-- ******************************************************************************
-- ******************************************************************************
/* ---------------- 1 :: AGGREGATE FUNTIONS ------------------*/
-- ******************************************************************************
-- ******************************************************************************
-- Q:: Find the total NUmber of Order
select COUNT(*) as TotalNumOrders from salesdb.orders;

-- Q:: Find the total sales of all orders
select SUM(sales) as Total_Sales from salesdb.orders;
 
-- Q:: Find the Avg sales of all orders
select AVG(sales) from salesdb.orders;
 
-- Q:: Find Highest sales of all orders
select MAX(sales) from salesdb.orders;

-- Q:: Find Lowest sales of all orders
select MIN(sales) from salesdb.orders;
  
  
-- ******************************************************************************
-- ******************************************************************************
/* 2 :: WINDOW BASICS :: Perform Calcualtions (eg. Aggregation) on a specific subset of data without losing the level of details of rows------------------*/
-- ******************************************************************************
-- ******************************************************************************

-- GROUP BY :: Returns a single row for each group
-- WINDOW ::  Returns a result for each row

-- WHY WE NEED WINDOW FUNCTIONS

-- WHY GROUP BY IS NOT ENOUGH


-- Q :: Find the total sales across all orders
select sum(sales) as Total_Sales from orders;

-- Q :: Find the total sales for each product
select productid, sum(sales) from orders GROUP BY productid;

-- Q:: Find the total sales for each product
-- Additionally provide details such orderid, orderdate 
select orderid, orderdate, productid, sum(sales) as totalSales from orders group by orderid, orderdate, productid;
-- If you know the date is constant and want to display it without grouping by it, use MIN(orderdate) or MAX(orderdate):
select min(orderdate) as orderdate, productid, sum(sales) as totalSales from orders group by productid;
-- USE WINDOW FUNCTION
select orderid, orderdate, productid, SUM(sales) over(PARTITION BY productid) as TotalSalesByProducts from orders;

-- **********************************************************************************
-- **********************************************************************************
-- Over(Partition by Order by Rows unbounded preceding) :: 
-- Over() :: Tells SQL that the function used is a window function, It defines a window or subset of data

-- Partition BY :: Divides the result set into partitions(windows)

-- Q:: Find the total sales across all orders additionally provide details such orderid & orderdate
select orderid, orderdate, sum(sales) over() as TotalSales from orders;

-- Q:: Find the totalsales for each product, additionally provide details such orderid, orderdate 
select orderid, orderdate, productid, sum(sales) over(partition by productid) as TotalSales from orders;

-- Q:: Find the total sales across all orders, Find the totalsales for each product, additionally provide details such orderid, orderdate
select orderid, orderdate, productid, sales, sum(sales) over() as TotalSales, sum(sales) over(partition by productid) as SalesBYProducts from orders;

-- Q:: Find the total sales across all orders, Find the totalsales for each product, Find the total sales for each combination of product and OrderStatus additionally provide details such orderid, orderdate
select orderid, orderdate, productid, orderstatus, sales, sum(sales) over() as TotalSales, sum(sales) over(partition by productid) as SalesBYProducts, sum(sales) over(partition by productid, orderstatus) as SalesBYProductsAndStatus from orders;


-- Order BY :: Sort the data within a window (Ascending | Descending)

-- Q:: Rank each order based on their sales from highest to lowest, additionally provide details such orderid & orderdate
select orderid, orderdate, sales, RANK() OVER(order by sales DESC) as RankSales from orders;


-- WINDOW FRAME :: Defines a subset of rows within each window that is relevant for a calculation
-- Syntax :: AVG(sales) OVER(PARTITION BY category ORDER BY orderdate ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING)
-- RULES ::
-- 1 : Frame Clause can only be used together with order by clause.
-- 2 : Lower value must be before the highest values
select orderid, orderdate, orderstatus, sales, SUM(sales) OVER(PARTITION BY orderstatus ORDER BY orderdate ROWS BETWEEN CURRENT ROW AND 2 FOLLOWING) TotalSales from orders;


-- LIMITATIONS :: 
-- 1 : Window Functions can be used only with select and order by clauses
select orderid, orderdate, orderstatus, sales, SUM(sales) OVER(PARTITION BY orderstatus) Totalsales from orders;
select orderid, orderdate, orderstatus, sales, SUM(sales) OVER(PARTITION BY orderstatus) Totalsales from orders ORDER BY SUM(sales) OVER(PARTITION BY orderstatus) DESC;

-- 2 : Nesting Window Functions is not allowed

-- 3 : SQL execute Window functions after WHERE clause
-- Q :: Find the total sales for each order status only for two products 101 and 102
select orderid, orderdate, orderstatus, sales, SUM(sales) OVER(PARTITION BY orderstatus) Totalsales from orders where productid in (101, 102);

-- 4 : Window function can be used together with group by in same query, only if the same columns are used
-- Q : Rank customers based on their total sales
select customerid, SUM(sales) as Totalsales, RANK() OVER(ORDER BY sum(sales) DESC) RankCustomers from orders GROUP BY customerid;


-- ******************************************************************************
-- ******************************************************************************
/* 3 :: AGGREGATE WINDOW FUNCTION  :: 1:COUNT(), 2:SUM(), 3:AVG(), 4:MIN(), 5:MAX() ------------------*/
-- ******************************************************************************
-- ******************************************************************************

/*   1: COUNT() :: Returns number of rows in a window  */
-- ****************************************************
-- Q:: Find the total number of orders for each product
-- COUNT(*) :: counts the number rows in each window
select productid, count(*) OVER(PARTITION BY productid) from orders;

-- Q:: Find the total number of sales for each product :: 
-- COUNT(COLUMN_NAME) :: counts the number of non-NULL values in the column
select productid, count(sales) OVER(PARTITION BY productid) from orders;

-- Q :: Find the total number of orders
select COUNT(*) as TotalOrders from orders;

-- Q :: Find the total number of orders, additionally provide details such orderid, orderdate
select orderid, orderdate, COUNT(*) Over() as TotalOrders from orders;

-- Q :: Find the total number of orders, Find the total number of orders for each customer, additionally provide details such orderid, orderdate
select customerid, orderid, orderdate, COUNT(*) Over() as TotalOrders, COUNT(*) Over(PARTITION BY customerid) as OrderBYCustomer from orders;

-- Q :: Find the total number of Customers, Additionally provide all customers details
select *, count(*) OVER() as TotalCustomers from customers;

-- Q :: Find the total number of Customers,Find the total number of scores for the customers, Additionally provide all customers details
select *, count(*) OVER() as TotalCustomers, count(score) OVER() as TotalScores from customers;

/* DATA QUALITY ISSUE :: Duplicates leads to inaccuracies in analysis, COUNT() can be used to identify duplicates */
use salesdb;
-- Q:: Check Whether the table 'orders' contains any duplicate rows
select orderid, COUNT(*) OVER(PARTITION BY orderid) as CheckPK from orders;

-- Q:: Check Whether the table 'orders_archive' contains any duplicate rows
-- This is the data :: select orderid, COUNT(*) OVER(PARTITION BY orderid) as CheckPK from orders_archive
select * from (
	select orderid, COUNT(*) OVER(PARTITION BY orderid) as CheckPK from orders_archive
) as t WHERE CheckPK>1;

/* USECASE OF COUNT() */
-- 1: Overall Analysis
-- 2: Category Analysis
-- 3: Quality Checks : Identify NULLS
-- 4: Quality Checks : Identify Duplicates


/*   2: SUM() :: Returns the sum of value within a window  */
-- **********************************************************
-- Q:: Find the total sales across all orders and The total sales for each product , additionally provide details such as orderid and orderdate
select orderid, orderdate, productid, sales, SUM(sales) OVER() as TotalSales, SUM(sales) OVER(PARTITION BY productid) as SumByProduct from orders;

/* USECASE OF SUM(): PART-TO-WHOLE :: Shows the contribution of each data point to the overall dataset */
-- Q:: Find the percentage contribution of each product's sales to the total sales
select orderid, productid, sales, SUM(sales) OVER() TotalSales, ROUND(CAST(sales as FLOAT) / SUM(sales) OVER() * 100, 2) as PercentageOfTotal from orders;


/*   3: AVERAGE() :: Returns the average of values within a window  */
-- *******************************************************************
-- Q:: Find the Average sales for each product
select productid, sales, AVG(COALESCE(sales, 0)) OVER(PARTITION BY productid) FROM orders;

-- Q:: Find the average sales across all orders, and Find the average sales for each product, additionally provide details such orderid, orderdate
select productid, sales,AVG(COALESCE(sales, 0)) OVER() as AvgSales, AVG(COALESCE(sales, 0)) OVER(PARTITION BY productid) as AvgByProduct FROM orders;

-- Q:: Find the average scores of customers, additionally provide details such customerid and lastaname
select customerid, lastname, score, COALESCE(score, 0) as CustomerScore, AVG(score) OVER() as AvgScore, AVG(COALESCE(score, 0)) OVER() as AvgScoreWithoutNULL from customers;

-- Q:: Find all orders where sales are higher than the average sales across all orders
select orderid, productid, sales, AVG(sales) OVER() as AvgSales from orders;
-- WE Cannot use WHERE clause with Window Function So we will use SUBQUERY
select * from(
select orderid, productid, sales, AVG(sales) OVER() as AvgSales from orders
) as t WHERE sales>AvgSales;



/*   4 : MIN() :: Returns the LOWEST value within a window  */
/*   5 : MAX() :: Returns the HIGHEST value within a window  */
-- *******************************************************************
 -- Q:: Find the highest & lowest sales across all orders, Find the highest and lowest sales for each product, additionally provide details such orderid, orderdate
 select orderid, orderdate, productid, sales, MAX(sales) OVER() as HighestSales,MAX(sales) OVER(PARTITION BY productid) as High_Sales_By_Product, MIN(sales) OVER() as LowestSales, MIN(sales) OVER(PARTITION BY productid) as Low_Sales_By_Product from orders;

-- Q :: Show the employees who have the highest salaries 
select * from (
select * , MAX(salary) OVER() HighestSalary from employees) t
where salary = HighestSalary;

use salesdb;
-- Q:: Calculate the deviation of each sale from both the minimum and maximum sales amounts
select orderid, orderdate, sales, MAX(sales) OVER() HighestSales, MIN(sales) OVER() LowestSales, sales-MIN(sales) OVER() as DeviationFromMin, MAX(sales) OVER() -sales as DeviationFromMax from orders; 

-- Usecase Of Window Aggregate Function
-- Running and Rooling Total
-- Running Total :: Aggregate all values from the beginning up to the current point without dropping off older data.
-- Q :: Calculate moving average of sales for each product over time 
select orderid, productid, orderdate, sales, AVG(sales) OVER(PARTITION BY productid ORDER BY orderdate) as RunningAvg from orders;

-- Rollong Total :: Aggregate all values within a fixed time window, As new Data is added the oldest data point will be dropped
-- Q:: Calculate the moving average of sales for each product overtime, including only the next order.
select orderid, productid, orderdate, sales, AVG(sales) OVER(PARTITION BY productid ORDER BY orderdate ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING) as RollingAvg from orders;



-- ******************************************************************************
-- ******************************************************************************
/* ---------------- 4 :: RANKING WINDOW FUNCTIONS   |   SYNTAX :: RANK() OVER(PARTITION BY productid ORDER BY sales) ---------*/
-- ******************************************************************************
-- ******************************************************************************
-- I :: Integer Based Ranking :: A: ROW_NUMBER(), B: RANK(), C: DENSE_RANK(), D: NTILE()
-- II :: Percentage Based Ranking :: A: CUME_DIST(), B: PERCENT_RANK()


-- ******************************************************************************
-- I :: Integer Based Ranking :: A: ROW_NUMBER(), B: RANK(), C: DENSE_RANK(), D: NTILE()
-- ******************************************************************************

-- **********  ROW_NUMER() :: Assign a unique number to each row, it doesn't handle ties. |  -- SYNTAX :: ROW_NUMBER() OVER(ORDER BY sales DESC)
use salesdb;
-- Q:: Rank the orders based on their sales from highest to lowest
select orderid, productid, sales, ROW_NUMBER() OVER(ORDER BY sales DESC) as SalesRank_ROW from orders;


-- **********  RANK() :: Assign a rank to each row, it handle ties , it leaves gaps in ranking.   |  -- SYNTAX :: RANK() OVER(ORDER BY sales DESC)
-- Q:: Rank the orders based on their sales from highest to lowest
select orderid, productid, sales, RANK() OVER(ORDER BY sales DESC) as SalesRank_RANK from orders;


-- **********  DENSE_RANK() :: Assign a rank to each row, it handle ties , it doesn't leaves gaps in ranking.   |  -- SYNTAX :: RANK() OVER(ORDER BY sales DESC)
-- Q:: Rank the orders based on their sales from highest to lowest
select orderid, productid, sales, DENSE_RANK() OVER(ORDER BY sales DESC) as SalesRank_DENSE from orders;


-- ********************** USECASE OF RANK_NUMBER ***********************
-- 1: Top-N Analysis
-- Q:: Find the top highest sales for each product
SELECT *FROM (
SELECT orderid, productid, sales, ROW_NUMBER() OVER(PARTITION BY productid ORDER BY sales DESC) AS RankByProduct FROM orders
) AS t WHERE RankByProduct=1;

-- 2: Bottom-N Analysis
-- Q:: Find the lowest 2 customers based on their on their total sales
SELECT * FROM (
SELECT customerid, SUM(sales) as TotalSales, ROW_NUMBER() OVER(ORDER BY SUM(sales)) as RankCustomer FROM orders GROUP BY customerid
) AS t WHERE RankCustomer<=2;

-- 3: Assign Unique IDs
-- Q:: Assign unique IDs to the rows of the 'orders_archive' table
-- Server:: select ROW_NUMBER() OVER(ORDER BY orderid) as UniqueID, * from orders_archive;
-- In MySQL, placing * before the window-function column
SELECT *, ROW_NUMBER() OVER(ORDER BY orderid) AS UniqueID FROM orders_archive;

-- 4: Quality Checks : Identify Duplicates
-- Q:: Identify duplicate rows in the table 'orders_archive' and return a clean result without any duplicates
select * from (
SELECT *, ROW_NUMBER() OVER(PARTITION BY orderid ORDER BY creationtime DESC) AS rn FROM orders_archive) as t
where rn=1; 

use salesdb;
-- **********  NTILE() :: Divides the rows into a specified number of approximately eqal groups(buckets).
select orderid, sales, NTILE(4) OVER(ORDER BY sales) as OneBucket from orders;


-- USECASE of NTILE()::

-- 1:: DATA SEGMENTATION
-- Q:: Segment all orders into 3 categories: High, Medium, and Low sales
select orderid, sales, NTILE(3) OVER(ORDER BY sales DESC) Buckets from orders;

-- 2:: EQUALIZING LOAD PROCESSING
-- Q:: In order to export the data, divide the orders into 2 groups
select *, NTILE(3) OVER(ORDER BY orderid) as Buckets from orders;


-- ******************************************************************************
-- II :: Percentage Based Ranking :: A: CUME_DIST(), B: PERCENT_RANK()
-- ******************************************************************************

-- CUME_DIST :: Cumulative Distribution calculates the distribution of data points within a window
select sales, CUME_DIST() OVER(ORDER BY sales DESC) as DIST from orders;

-- PERCENT_RANK() :: Calculates the relative position of each row
select sales, ROUND(PERCENT_RANK() OVER(ORDER BY sales DESC),2) as DIST from orders;

-- Q:: Find the products that fall within the highest 40% of prices
-- Using CUME_DIST
SELECT * FROM (
SELECT productid, price, CUME_DIST() OVER(ORDER BY price DESC) AS cd FROM products) AS t 
WHERE cd <= 0.40;

-- Using PERCENT_RANK
SELECT * FROM (
SELECT productid, price, PERCENT_RANK() OVER(ORDER BY price DESC) AS pr FROM products) AS t 
WHERE pr <= 0.40;


-- ******************************************************************************
-- ******************************************************************************
/* ---------------- 5 :: VALUE WINDOW FUNCTIONS   :   ACCESS A VALUE FROM OTHER ROWS
-- ******************************************************************************
-- ******************************************************************************
/* 1:LEAD() , 2:LAG(),  3:FIRST_VALUE() ,  4:LAST_VALUE()  */

-- 1 :: LEAD() :: Access a value from the next row within a window :: SYNTAX :: LEAD(sales,2,10) OVER(PARTITION BY productid ORDER BY orderdate)
-- SYNTAX :: LEAD(sales, 2, 10) OVER(PARTITION BY productid ORDER BY orderdate)

-- 2 :: LAG() :: Access a value from the previous row within a window
-- SYNTAX :: LAG(sales, 2, 10) OVER(PARTITION BY productid ORDER BY orderdate)

-- Q:: Analyze the month-over-month(MOM) performance by finding the percentage change in sales between the current and previous month
select *, CurrentMonthSales - PreviousMonthSales as MOM_change, (CurrentMonthSales - PreviousMonthSales)/PreviousMonthSales * 100 as MOM_Percent from(
select MONTH(orderdate) as OrderMonth, SUM(sales) as CurrentMonthSales, LAG(SUM(sales)) OVER(ORDER BY MONTH(orderdate)) as PreviousMonthSales from orders GROUP BY Month(orderdate)) as t;

-- Q:: Analyze customer loyalty by ranking cutomers based on the average number of days between orders
select customerid, ROUND(AVG(DaysUntil_NextOrder), 0) as AvgDays, RANK() OVER(ORDER BY COALESCE(AVG(DaysUntil_NextOrder),9999)) as Ranking_Based_on_Loyalty from (
select orderid, customerid, orderdate as CurrentOrder, LEAD(orderdate) OVER(PARTITION BY CUSTOMERID ORDER BY orderdate) as NextOrder, DATEDIFF(LEAD(orderdate) OVER(PARTITION BY CUSTOMERID ORDER BY orderdate), orderdate) as DaysUntil_NextOrder from orders ORDER BY customerid, orderdate ) as t
GROUP BY customerid;


-- 3 :: FIRST_VALUE() :: Access a value from the first row within a window
use salesdb;

-- 4 :: LAST_VALUE() :: Access a value from the last row within a window

-- Q :: Find the lowest and highest sales for each product
select orderid, productid, sales, FIRST_VALUE(sales) OVER(PARTITION BY PRODUCTID ORDER BY sales) as LowerSales,
LAST_VALUE(sales) OVER(PARTITION BY productid ORDER BY sales ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING) as HighestSales 
from orders;









