-- 1. Melatih Model Klasifikasi BigQuery ML langsung dari data Bronze yang utuh
CREATE OR REPLACE MODEL `gold_retail.model_high_value_sales`
OPTIONS(
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['is_high_value']
) AS
SELECT
  gender,
  age,
  category,
  payment_method,
  shopping_mall,
  IF(CAST(price AS FLOAT64) > 1000, 1, 0) AS is_high_value
FROM `bronze_retail.raw_sales`;

-- 2. Mengevaluasi Performa Model (Accuracy, ROC AUC, F1-Score)
SELECT 
  precision, 
  recall, 
  accuracy, 
  f1_score, 
  roc_auc 
FROM ML.EVALUATE(MODEL `gold_retail.model_high_value_sales`);

-- 3. Menyimpan Tabel Hasil Prediksi Permanen untuk Looker Studio
CREATE OR REPLACE TABLE `gold_retail.hasil_prediksi_sales` AS
SELECT
  * EXCEPT(predicted_is_high_value),
  predicted_is_high_value,
  ROUND(predicted_is_high_value_probs[OFFSET(0)].prob, 4) AS probabilitas_high_value
FROM ML.PREDICT(
  MODEL `gold_retail.model_high_value_sales`,
  (
    SELECT
      invoice_no,
      gender,
      CAST(age AS INT64) AS age,
      category,
      payment_method,
      shopping_mall,
      CAST(price AS FLOAT64) AS price,
      invoice_date
    FROM `bronze_retail.raw_sales`
  )
);
