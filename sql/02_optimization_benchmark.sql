-- A. Sebelum Optimasi (Full Table Scan pada tabel Bronze tanpa partisi)
SELECT 
  shopping_mall, 
  SUM(CAST(quantity AS INT64) * CAST(price AS FLOAT64)) AS total
FROM `bronze_retail.raw_sales`
WHERE invoice_date BETWEEN '2023-01-01' AND '2023-02-28'
GROUP BY shopping_mall;

-- B. Sesudah Optimasi (Partition Pruning pada tabel Gold berpartisi tanggal)
SELECT 
  shopping_mall, 
  SUM(total_revenue) AS total
FROM `gold_retail.fact_sales`
WHERE invoice_date BETWEEN '2023-01-01' AND '2023-02-28'
GROUP BY shopping_mall;
