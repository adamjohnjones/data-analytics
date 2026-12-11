/* =====================================================================
   Cafe Sales: data cleaning
   ---------------------------------------------------------------------
   Dialect : MySQL 8
   Input   : dirty_cafe_sales (raw table, never modified)
   Output  : dirty_cafe_sales_staging (cleaned copy used for analysis)

   Steps
     1. Create a staging copy so the raw data stays untouched
     2. Check for duplicate transactions
     3. Trim whitespace and standardise unknown categories
     4. Replace bad "Total Spent" values with the mean
     5. Convert and fill the transaction date
     6. Add month, year and weekday columns for analysis
     7. Run final checks
   ===================================================================== */


/* ---------------------------------------------------------------------
   1. Staging table
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS dirty_cafe_sales_staging;

CREATE TABLE dirty_cafe_sales_staging LIKE dirty_cafe_sales;

INSERT INTO dirty_cafe_sales_staging
SELECT *
FROM dirty_cafe_sales;


/* ---------------------------------------------------------------------
   2. Duplicate check
   Any row returned here is a Transaction ID that appears more than once.
   --------------------------------------------------------------------- */
SELECT
    `Transaction ID`,
    COUNT(*) AS times_seen
FROM dirty_cafe_sales_staging
GROUP BY `Transaction ID`
HAVING COUNT(*) > 1;


/* ---------------------------------------------------------------------
   3. Text columns: trim whitespace, then standardise blanks and errors
   --------------------------------------------------------------------- */
UPDATE dirty_cafe_sales_staging
SET
    `Item`           = TRIM(`Item`),
    `Payment Method` = TRIM(`Payment Method`),
    `Location`       = TRIM(`Location`),
    `Total Spent`    = TRIM(`Total Spent`);

UPDATE dirty_cafe_sales_staging
SET `Item` = 'UNKNOWN'
WHERE `Item` IN ('', 'ERROR');

UPDATE dirty_cafe_sales_staging
SET `Payment Method` = 'UNKNOWN'
WHERE `Payment Method` IN ('', 'ERROR');

UPDATE dirty_cafe_sales_staging
SET `Location` = 'UNKNOWN'
WHERE `Location` IN ('', 'ERROR');


/* ---------------------------------------------------------------------
   4. Total Spent: replace ERROR / UNKNOWN / blank with the mean
   The mean is calculated from the valid values only and stored in a
   variable, so it is not typed in by hand.
   --------------------------------------------------------------------- */

-- Rows that will be changed
SELECT `Transaction ID`, `Item`, `Total Spent`
FROM dirty_cafe_sales_staging
WHERE `Total Spent` IN ('', 'ERROR', 'UNKNOWN');

-- Mean of the valid values
SET @mean_total_spent := (
    SELECT ROUND(AVG(CAST(`Total Spent` AS DECIMAL(10, 2))), 2)
    FROM dirty_cafe_sales_staging
    WHERE `Total Spent` NOT IN ('', 'ERROR', 'UNKNOWN')
);

SELECT @mean_total_spent AS mean_total_spent;

UPDATE dirty_cafe_sales_staging
SET `Total Spent` = @mean_total_spent
WHERE `Total Spent` IN ('', 'ERROR', 'UNKNOWN');

-- Now that every value is numeric, store the column as a number
ALTER TABLE dirty_cafe_sales_staging
MODIFY COLUMN `Total Spent` DECIMAL(10, 2);


/* ---------------------------------------------------------------------
   5. Transaction date
   --------------------------------------------------------------------- */
ALTER TABLE dirty_cafe_sales_staging
MODIFY COLUMN `Transaction Date` DATE;

-- A missing date cannot be worked out from neighbouring rows, so these
-- transactions are given the first date in the data set.
UPDATE dirty_cafe_sales_staging
SET `Transaction Date` = '2023-01-01'
WHERE `Transaction Date` IS NULL;


/* ---------------------------------------------------------------------
   6. Date features used by the analysis
   Transaction_day follows MySQL DAYOFWEEK: 1 = Sunday ... 7 = Saturday.
   --------------------------------------------------------------------- */
ALTER TABLE dirty_cafe_sales_staging
    ADD COLUMN Transaction_month    INT,
    ADD COLUMN Transaction_year     INT,
    ADD COLUMN Transaction_day      INT,
    ADD COLUMN Transaction_day_name VARCHAR(10);

UPDATE dirty_cafe_sales_staging
SET
    Transaction_month    = MONTH(`Transaction Date`),
    Transaction_year     = YEAR(`Transaction Date`),
    Transaction_day      = DAYOFWEEK(`Transaction Date`),
    Transaction_day_name = DAYNAME(`Transaction Date`);


/* ---------------------------------------------------------------------
   7. Final checks
   --------------------------------------------------------------------- */

-- Row count should match the raw table
SELECT
    (SELECT COUNT(*) FROM dirty_cafe_sales)         AS raw_rows,
    (SELECT COUNT(*) FROM dirty_cafe_sales_staging) AS staging_rows;

-- No missing dates or totals should remain
SELECT
    SUM(`Transaction Date` IS NULL) AS missing_dates,
    SUM(`Total Spent` IS NULL)      AS missing_totals
FROM dirty_cafe_sales_staging;

-- Preview
SELECT *
FROM dirty_cafe_sales_staging
LIMIT 20;
