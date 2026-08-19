# Sickle Cell Clinical Data: Advanced SQL Exploratory Data Analysis (EDA)

## 📌 Project Overview
This repository contains the backend database architecture and Exploratory Data Analysis (EDA) for a comprehensive clinical study of Sickle Cell Disease (SCD). Analyzing a cohort of 10,000 patients, this project evaluates mortality rates, pain crisis burdens, geographic healthcare barriers, and severe complication risks. 

The primary focus of this project is advanced database querying and statistical baseline generation. By utilizing complex SQL logic, this project serves as the foundational data engineering step required before extracting features for predictive machine learning models.

## 🗄️ Dataset Architecture
*   **Database Engine:** PostgreSQL
*   **Scale:** 10,000 clinical records
*   **Author:** Emmanuel Ikeh
*   **Core Variables:** Genotype, Crisis Frequency, Stroke Incidence, Avascular Necrosis (AVN) rates, and Malaria survival tracking.

## 🔬 Analytical Methodology
The SQL architecture is structured into five sequential phases, showcasing progression from raw data ingestion to advanced clinical segmentation:

### Phase 1: Schema Engineering
*   Designed the table architecture for robust querying using optimized PostgreSQL data types, including boolean flags for rapid mathematical aggregation.

### Phase 2: Database Views & Baselines
*   **Clinical Views:** Engineered a permanent `VIEW` to automatically isolate high-risk hospital admissions (Hemoglobin < 7.0 and WBC > 13), allowing for rapid downstream querying without repeating complex `WHERE` clauses.

### Phase 3: Core Clinical KPIs
*   **Disease Burden:** Calculated the precise median vaso-occlusive crises per year across genotypes using `percentile_cont(0.5)` alongside standard averages.
*   **Mortality:** Aggregated total mortality and average age at death.

### Phase 4: Advanced Clinical Insights (CTEs)
*   Leveraged Common Table Expressions (`WITH` clauses) to logically break down complex queries.
*   **The Stroke Danger Zone:** Profiled stroke occurrences to map the statistical distribution of age-at-stroke and baseline hemoglobin levels by genotype.
*   **The Malaria Trigger:** Evaluated co-morbidity impacts by comparing average pain crises in patients with and without a severe malaria history.

### Phase 5: Advanced Engineering (Window Functions)
*   **Dynamic Patient Ranking:** Utilized Window Functions (`RANK() OVER (PARTITION BY ...)`) to dynamically rank the top 3 most severe patients by crisis frequency strictly *within* their specific genotype cohorts (SS, SC, AS). 

## 🚀 Technical Next Steps
*   Implement automated Stored Procedures to dynamically update patient severity categories based on rolling crisis frequency.
*   Extract engineered features (e.g., historical crisis velocity, dynamic stroke risk flags) for Python-based statistical modeling.
