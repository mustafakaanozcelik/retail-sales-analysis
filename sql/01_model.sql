PRAGMA foreign_keys = ON;

CREATE TABLE stores (
    store_id INTEGER PRIMARY KEY,
    store_type TEXT NOT NULL,
    size INTEGER NOT NULL CHECK (size > 0)
);

CREATE TABLE features (
    store_id INTEGER NOT NULL REFERENCES stores,
    week_date TEXT NOT NULL,
    is_holiday INTEGER NOT NULL CHECK (is_holiday IN (0, 1)),
    temperature REAL,
    fuel_price REAL,
    cpi REAL,
    unemployment REAL,
    markdown_1 REAL,
    markdown_2 REAL,
    markdown_3 REAL,
    markdown_4 REAL,
    markdown_5 REAL,
    PRIMARY KEY (store_id, week_date)
);

CREATE TABLE sales (
    store_id INTEGER NOT NULL REFERENCES stores,
    department_id INTEGER NOT NULL,
    week_date TEXT NOT NULL,
    is_holiday INTEGER NOT NULL CHECK (is_holiday IN (0, 1)),
    sales_cents INTEGER NOT NULL,
    PRIMARY KEY (store_id, department_id, week_date),
    FOREIGN KEY (store_id, week_date) REFERENCES features
);

CREATE VIEW store_week AS
WITH totals AS (
    SELECT store_id, week_date, SUM(sales_cents) AS sales_cents
    FROM sales
    GROUP BY store_id, week_date
)
SELECT t.*, f.is_holiday, f.temperature, f.fuel_price, f.cpi, f.unemployment,
       (f.markdown_1 IS NOT NULL OR f.markdown_2 IS NOT NULL OR f.markdown_3 IS NOT NULL
        OR f.markdown_4 IS NOT NULL OR f.markdown_5 IS NOT NULL) AS has_markdown_data
FROM totals AS t
JOIN features AS f USING (store_id, week_date);

CREATE VIEW chain_week AS
SELECT week_date, MAX(is_holiday) AS is_holiday, COUNT(*) AS active_stores,
       SUM(sales_cents) AS sales_cents, AVG(temperature) AS temperature,
       AVG(fuel_price) AS fuel_price, AVG(cpi) AS cpi,
       AVG(unemployment) AS unemployment, AVG(has_markdown_data) AS markdown_coverage
FROM store_week
GROUP BY week_date;

CREATE VIEW week_change AS
SELECT w.*, p.is_holiday AS prior_holiday,
       ROUND((w.sales_cents - p.sales_cents) / 100.0, 2) AS change_sales,
       ROUND(100.0 * (w.sales_cents - p.sales_cents) / NULLIF(p.sales_cents, 0), 2) AS change_pct,
       w.temperature - p.temperature AS temperature_change,
       w.fuel_price - p.fuel_price AS fuel_change,
       w.cpi - p.cpi AS cpi_change,
       w.unemployment - p.unemployment AS unemployment_change
FROM chain_week AS w
JOIN chain_week AS p ON p.week_date = date(w.week_date, '-7 days');
