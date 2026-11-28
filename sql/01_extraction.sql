-- 1. Membuat tabel silver bersih (data historis sebelum Maret 2023)
CREATE OR REPLACE TABLE `silver_retail.clean_sales` AS
SELECT
  invoice_no,
  customer_id,
  gender,
  CAST(age AS INT64) AS age,
  category,
  CAST(quantity AS INT64) AS quantity,
  CAST(price AS FLOAT64) AS price,
  ROUND(CAST(quantity AS INT64) * CAST(price AS FLOAT64), 2) AS total_revenue,
  payment_method,
  invoice_date,
  shopping_mall
FROM `bronze_retail.raw_sales`
WHERE invoice_date < '2023-03-01';

-- 2. Membuat tabel staging untuk simulasi ETL CDC (transaksi Maret 2023)
CREATE OR REPLACE TABLE `silver_retail.staging_new_sales` AS
SELECT
  invoice_no,
  customer_id,
  gender,
  CAST(age AS INT64) AS age,
  category,
  CAST(quantity AS INT64) AS quantity,
  CAST(price AS FLOAT64) AS price,
  ROUND(CAST(quantity AS INT64) * CAST(price AS FLOAT64), 2) AS total_revenue,
  payment_method,
  invoice_date,
  shopping_mall
FROM `bronze_retail.raw_sales`
WHERE invoice_date >= '2023-03-01';

-- 3. Membuat Layer Gold dengan Partitioning & Clustering
CREATE OR REPLACE TABLE `gold_retail.fact_sales`
PARTITION BY invoice_date
CLUSTER BY shopping_mall, category AS
SELECT * FROM `silver_retail.clean_sales`;

