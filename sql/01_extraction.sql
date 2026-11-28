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

CREATE OR REPLACE TABLE `gold_retail.fact_sales`
PARTITION BY invoice_date
CLUSTER BY shopping_mall, category AS
SELECT * FROM `silver_retail.clean_sales`;

