# Cafe Sales: Data Cleaning and Exploratory Analysis

**Tool:** SQL (MySQL 8)

Takes a deliberately messy cafe sales table, cleans it in a staging copy, and then answers business questions about what sells, when, and where.

## Files

| File | What it does |
|---|---|
| [`sql/01_data_cleaning.sql`](sql/01_data_cleaning.sql) | Builds a clean staging table from the raw data |
| [`sql/02_exploratory_analysis.sql`](sql/02_exploratory_analysis.sql) | Six queries on the cleaned table |

The raw data is not included in this repository.

## Data cleaning
1. **Staging table.** The raw table is copied first and never edited.
2. **Duplicates.** A check returns any Transaction ID that appears more than once.
3. **Text columns.** Whitespace is trimmed, and blank or `ERROR` values in item, payment method and location become `UNKNOWN`.
4. **Total spent.** Blank, `ERROR` and `UNKNOWN` values are replaced with the mean of the valid values. The mean is calculated in the query, then the column is converted to a number.
5. **Dates.** The column is converted to a date type, and missing dates are set to the first date in the data.
6. **New columns.** Month, year, day of week number and day name, used by the analysis.
7. **Checks.** Row counts match the raw table and no missing dates or totals remain.

## Questions answered
1. Which items sell the most?
2. How do item sales change by year?
3. Which months are busiest, and which earn the most revenue?
4. Which day of the week is busiest, by revenue and by quantity?
5. Which day is most popular for takeaway?
6. How do in-store and takeaway compare?

## Notes
- Replacing missing totals with the mean keeps every row but flattens real differences between items. Another option is to price each item from its own average.
- Missing dates are filled with a single default, so they bunch up at the start of the data. Any month or weekday result should be read with that in mind.
