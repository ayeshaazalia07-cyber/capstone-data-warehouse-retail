# Retail Data Warehouse & Machine Learning Analytics (Capstone Project)

Repositori ini mendokumentasikan arsitektur *end-to-end* **Data Warehouse**, pipeline **ETL Medallion (*Bronze–Silver–Gold*)**, 
optimasi biaya kueri, tata kelola data (*Data Governance*), serta pemodelan prediktif menggunakan **Google BigQuery & BigQuery ML** 
yang divisualisasikan secara interaktif melalui **Looker Studio**.

---

## 📊 Tautan Dashboard Interaktif
* **Looker Studio Dashboard (Publik):**
* [Buka Dashboard Looker Studio](https://datastudio.google.com/reporting/16f783f4-8e82-421f-a55b-57c896c28aee)

---

## 🏗️ Arsitektur & Alur Pipeline

Proyek ini mengimplementasikan arsitektur **Medallion** di dalam ekosistem **Google BigQuery** (`praktikum-dwh-ayesha`) dengan pembagian lapisan sebagai berikut:

1. **Bronze Layer (`bronze_retail.raw_sales`)**
   * Menyimpan data transaksi ritel mentah (*raw data*) secara utuh dari sumber awal tanpa modifikasi skema.
2. **Silver Layer (`silver_retail.clean_sales` & `silver_retail.staging_new_sales`)**
   * Melakukan pembersihan data, standarisasi tipe data (`INT64`, `FLOAT64`), serta kalkulasi metrik `total_revenue`.
   * Memisahkan data historis (`< 2023-03-01`) dan data baru (`>= 2023-03-01`) sebagai *staging table* untuk simulasi *Change Data Capture* (CDC).
3. **Gold Layer (`gold_retail.fact_sales`, `v_sales_masked`, `hasil_prediksi_sales`)**
   * **Optimasi Penyimpanan & Biaya:** Tabel fakta `fact_sales` dioptimalkan menggunakan **`PARTITION BY invoice_date`** dan **`CLUSTER BY shopping_mall, category`** untuk memangkas *bytes processed* saat kueri analitik dijalankan.
   * **ETL CDC Inkremental (Kompatibel BigQuery Sandbox):** Menggunakan pendekatan `CREATE OR REPLACE TABLE` dengan `FULL OUTER JOIN` dan `COALESCE` pada kunci `invoice_no` sebagai substitusi DML `MERGE` agar pembaruan dan penambahan data berjalan idempoten tanpa duplikasi.
   * **Data Governance (PII Masking):** View `v_sales_masked` menyamarkan kolom sensitif (`invoice_no` dan `customer_id`) sebelum diakses oleh lapisan analitik umum.
   * **BigQuery Machine Learning (`model_high_value_sales`):** Model klasifikasi `LOGISTIC_REG` untuk memprediksi probabilitas transaksi bernilai tinggi (`is_high_value` untuk `price > 1000`), dievaluasi menggunakan *Accuracy, Precision, Recall, F1-Score,* dan *ROC AUC*.

---

## 📂 Struktur Repositori

```text
├── README.md
└── sql/
    ├── 01_extraction.sql               # Pembentukan layer Silver, Staging CDC, dan tabel Gold berpartisi
    ├── 02_optimization_benchmark.sql   # Uji komparasi performa & efisiensi Bytes Processed (Bronze vs Gold)
    ├── 03_cdc_and_governance.sql       # Simulasi ETL CDC Upsert (Sandbox-safe) & Data Masking PII
    └── 04_ml_prediction.sql            # Pelatihan model BigQuery ML, evaluasi metrik, dan tabel prediksi
```

## 🛠️ Tech Stack
* **Cloud Data Warehouse:** Google BigQuery (Sandbox)
* **Machine Learning:** BigQuery ML (`LOGISTIC_REG`)
* **Business Intelligence & Visualization:** Google Looker Studio (4 Halaman Analitik: *Executive Summary & Sales, Customer Demographics, BigQuery ML Predictions, Mall Performance & Strategy*)
* **Version Control:** GitHub
