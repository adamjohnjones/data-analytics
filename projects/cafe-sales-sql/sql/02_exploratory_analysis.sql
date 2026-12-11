/* =====================================================================
   Cafe Sales: exploratory analysis
   ---------------------------------------------------------------------
   Dialect : MySQL 8
   Input   : dirty_cafe_sales_staging (created by 01_data_cleaning.sql)

   Questions
     1. Which items sell the most?
     2. How do item sales change by year?
     3. Which months are busiest, and which earn the most?
     4. Which day of the week is busiest?
     5. Which day is most popular for takeaway?
     6. How does in-store compare with takeaway?
   ===================================================================== */


/* ---------------------------------------------------------------------
   1. Most popular items (all time)
   --------------------------------------------------------------------- */
SELECT
    `Item`,
    SUM(`Quantity`) AS quantity_sold
FROM dirty_cafe_sales_staging
GROUP BY `Item`
ORDER BY quantity_sold DESC;


/* ---------------------------------------------------------------------
   2. Items sold by year
   --------------------------------------------------------------------- */
SELECT
    Transaction_year,
    `Item`,
    SUM(`Quantity`) AS quantity_sold
FROM dirty_cafe_sales_staging
GROUP BY Transaction_year, `Item`
ORDER BY Transaction_year, quantity_sold DESC;


/* ---------------------------------------------------------------------
   3a. Busiest months, by quantity sold
   --------------------------------------------------------------------- */
SELECT
    Transaction_year,
    Transaction_month,
    SUM(`Quantity`) AS quantity_sold
FROM dirty_cafe_sales_staging
GROUP BY Transaction_year, Transaction_month
ORDER BY quantity_sold DESC;


/* ---------------------------------------------------------------------
   3b. Revenue by month and year
   --------------------------------------------------------------------- */
SELECT
    Transaction_year,
    Transaction_month,
    ROUND(SUM(`Total Spent`), 2) AS revenue
FROM dirty_cafe_sales_staging
GROUP BY Transaction_year, Transaction_month
ORDER BY revenue DESC;


/* ---------------------------------------------------------------------
   4. Busiest day of the week (revenue and quantity)
   --------------------------------------------------------------------- */
SELECT
    Transaction_day,
    Transaction_day_name,
    ROUND(SUM(`Total Spent`), 2) AS revenue,
    SUM(`Quantity`)              AS quantity_sold
FROM dirty_cafe_sales_staging
GROUP BY Transaction_day, Transaction_day_name
ORDER BY revenue DESC;


/* ---------------------------------------------------------------------
   5. Most popular day for takeaway
   --------------------------------------------------------------------- */
SELECT
    Transaction_day,
    Transaction_day_name,
    SUM(`Quantity`) AS quantity_sold
FROM dirty_cafe_sales_staging
WHERE `Location` = 'Takeaway'
GROUP BY Transaction_day, Transaction_day_name
ORDER BY quantity_sold DESC;


/* ---------------------------------------------------------------------
   6. In-store vs takeaway
   Rows with an UNKNOWN location are left out of this comparison.
   --------------------------------------------------------------------- */
SELECT
    `Location`,
    ROUND(SUM(`Total Spent`), 2) AS revenue,
    SUM(`Quantity`)              AS quantity_sold,
    COUNT(*)                     AS transactions
FROM dirty_cafe_sales_staging
WHERE `Location` IN ('Takeaway', 'In-store')
GROUP BY `Location`
ORDER BY quantity_sold DESC;
