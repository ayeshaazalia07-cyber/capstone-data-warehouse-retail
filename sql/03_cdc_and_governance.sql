-- 1. Simulasi ETL CDC Inkremental (Upsert tanpa duplikasi, kompatibel dengan BigQuery Sandbox)
CREATE OR REPLACE TABLE `gold_retail.fact_sales`
PARTITION BY invoice_date
CLUSTER BY shopping_mall, category AS
SELECT
  COALESCE(S.invoice_no, T.invoice_no) AS invoice_no,
  COALESCE(S.customer_id, T.customer_id) AS customer_id,
  COALESCE(S.gender, T.gender) AS gender,
  COALESCE(S.age, T.age) AS age,
  COALESCE(S.category, T.category) AS category,
  COALESCE(S.quantity, T.quantity) AS quantity,
  COALESCE(S.price, T.price) AS price,
  COALESCE(S.total_revenue, T.total_revenue) AS total_revenue,
  COALESCE(S.payment_method, T.payment_method) AS payment_method,
  COALESCE(S.invoice_date, T.invoice_date) AS invoice_date,
  COALESCE(S.shopping_mall, T.shopping_mall) AS shopping_mall
FROM `gold_retail.fact_sales` T
FULL OUTER JOIN `silver_retail.staging_new_sales` S
ON T.invoice_no = S.invoice_no;

-- 2. Data Masking PII (Menyamarkan invoice_no dan customer_id)
CREATE OR REPLACE VIEW `gold_retail.v_sales_masked` AS
SELECT
  CONCAT(LEFT(invoice_no, 2), '*****') AS masked_invoice_no,
  CONCAT(LEFT(customer_id, 2), '*****') AS masked_customer_id,
  gender,
  age,
  category,
  quantity,
  price,
  total_revenue,
  payment_method,
  invoice_date,
  shopping_mall
FROM `gold_retail.fact_sales`;

-- 3. Menampilkan hasil Data Masking
SELECT * FROM `gold_retail.v_sales_masked` LIMIT 10;
