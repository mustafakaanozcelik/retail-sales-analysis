-- Q1. Weekly revenue and week-over-week change.
SELECT w.week_date, w.is_holiday, w.active_stores, w.sales_cents / 100.0 AS sales,
       c.change_sales, c.change_pct
FROM chain_week AS w
LEFT JOIN week_change AS c USING (week_date)
ORDER BY w.week_date;

-- Q1. Monthly revenue attributes a complete week to the month of its Friday.
-- Weekly average controls for the number of observed Fridays in a month.
SELECT substr(week_date, 1, 7) AS month, COUNT(*) AS observed_weeks,
       SUM(sales_cents) / 100.0 AS sales,
       ROUND(AVG(sales_cents) / 100.0, 2) AS avg_weekly_sales
FROM chain_week
GROUP BY month
ORDER BY month;

-- Q2. Rank all stores. Size-normalized revenue uses the source size unit.
SELECT store_id, store_type, size, COUNT(*) AS observed_weeks,
       SUM(sales_cents) / 100.0 AS sales,
       ROUND(AVG(sales_cents) / 100.0, 2) AS avg_weekly_sales,
       ROUND(AVG(sales_cents) / (100.0 * size), 2) AS weekly_sales_per_size
FROM store_week JOIN stores USING (store_id)
GROUP BY store_id, store_type, size
ORDER BY sales DESC, store_id;

-- Q3. Rank departments by share of chain revenue.
WITH department AS (
    SELECT department_id, COUNT(DISTINCT store_id) AS active_stores,
           SUM(sales_cents) AS sales_cents
    FROM sales GROUP BY department_id
)
SELECT department_id, active_stores, sales_cents / 100.0 AS sales,
       ROUND(100.0 * sales_cents / NULLIF(SUM(sales_cents) OVER (), 0), 2) AS share_pct
FROM department ORDER BY sales_cents DESC, department_id;

-- Q4. Compare typical store-week revenue because group sizes differ.
WITH holiday AS (
    SELECT is_holiday, COUNT(*) AS store_weeks, COUNT(DISTINCT week_date) AS weeks,
           AVG(sales_cents) / 100.0 AS avg_store_week_sales
    FROM store_week GROUP BY is_holiday
)
SELECT is_holiday, store_weeks, weeks, ROUND(avg_store_week_sales, 2) AS avg_store_week_sales,
       ROUND(100.0 * (avg_store_week_sales / NULLIF((
           SELECT avg_store_week_sales FROM holiday WHERE is_holiday = 0
       ), 0) - 1), 2) AS lift_vs_non_holiday_pct
FROM holiday ORDER BY is_holiday;

-- Q5. Ten sharpest weekly declines and conditions in those weeks.
SELECT week_date, prior_holiday, is_holiday, change_sales, change_pct,
       ROUND(temperature_change, 2) AS temperature_change,
       ROUND(fuel_change, 3) AS fuel_change, ROUND(cpi_change, 3) AS cpi_change,
       ROUND(unemployment_change, 3) AS unemployment_change,
       ROUND(markdown_coverage * 100, 1) AS markdown_coverage_pct
FROM week_change WHERE change_pct < 0 ORDER BY change_pct, week_date LIMIT 10;

-- Q5. Compare the ten sharpest declines to other observed transitions.
WITH steepest AS (
    SELECT week_date FROM week_change WHERE change_pct < 0 ORDER BY change_pct, week_date LIMIT 10
), comparison AS (
    SELECT *, CASE WHEN week_date IN (SELECT week_date FROM steepest)
                   THEN 'Steepest declines' ELSE 'Other transitions' END AS cohort
    FROM week_change
)
SELECT cohort, COUNT(*) AS weeks,
       ROUND(AVG(prior_holiday) * 100, 1) AS after_holiday_pct,
       ROUND(AVG(temperature_change), 2) AS avg_temperature_change,
       ROUND(AVG(fuel_change), 3) AS avg_fuel_change,
       ROUND(AVG(cpi_change), 3) AS avg_cpi_change,
       ROUND(AVG(unemployment_change), 3) AS avg_unemployment_change
FROM comparison GROUP BY cohort ORDER BY cohort DESC;

-- Reconciliation. The three revenue totals should match exactly.
SELECT COUNT(*) AS sales_rows, COUNT(DISTINCT store_id) AS stores,
       COUNT(DISTINCT department_id) AS departments,
       COUNT(DISTINCT week_date) AS weeks, MIN(week_date) AS first_week,
       MAX(week_date) AS last_week, SUM(sales_cents < 0) AS negative_rows,
       SUM(sales_cents) / 100.0 AS source_sales,
       (SELECT SUM(sales_cents) / 100.0 FROM store_week) AS store_week_sales,
       (SELECT SUM(sales_cents) / 100.0 FROM chain_week) AS chain_week_sales
FROM sales;
