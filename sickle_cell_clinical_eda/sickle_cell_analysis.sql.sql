/* ==============================================================================
PROJECT: SICKLE CELL DISEASE EPIDEMIOLOGICAL ANALYSIS (EDA)
AUTHOR: Emmanuel Ikeh
DESCRIPTION: Comprehensive Exploratory Data Analysis of a 10,000-patient Sickle 
Cell Disease dataset. Evaluates mortality, pain crisis burden, healthcare access, 
and leverages Window Functions & CTEs for advanced clinical segmentation.
============================================================================== */

-- ==============================================================================
-- PHASE 1: DATABASE SETUP & DATA LOADING
-- ==============================================================================

DROP TABLE IF EXISTS sickle_cell_africa CASCADE;
START TRANSACTION;

-- 1. Create the main table structure
CREATE TABLE sickle_cell_africa(
    patient_id varchar(15) CONSTRAINT patient_id_key PRIMARY KEY,
    age_years numeric(4,2),
    age_months int,
    age_category varchar(20),
    sex varchar(10),
    residence varchar(10),
    parental_education varchar(20),
    distance_to_hospital_km numeric(5,2),
    genotype varchar(25),
    has_scd boolean,
    newborn_screening boolean,
    age_diagnosis_months numeric,
    severity_category varchar(20),
    hemoglobin_g_dl numeric(5,1),
    hbf_percent numeric(5,2), 
    wbc_count_k_ul numeric(4, 1),
    reticulocyte_percent numeric(4,1),
    bilirubin_total_mg_dl numeric(4,1),
    ldh_u_l int,
    platelets_k_ul int,
    creatinine_mg_dl numeric(5,2),
    proteinuria boolean,
    crises_per_year smallint,
    days_since_last_crisis int,
    acs_episodes_per_year smallint,
    stroke_occurred boolean,
    stroke_type varchar(30),
    age_at_stroke_years numeric,
    tcd_screening_done boolean,
    tcd_velocity_cm_s text,
    tcd_abnormal boolean,
    splenic_sequestration_history boolean,
    spleen_status text,
    avascular_necrosis boolean,
    avn_site text,
    pneumococcal_sepsis_history boolean,
    h_influenzae_infection_history boolean,
    salmonella_osteomyelitis_history boolean,
    malaria_episodes_per_year smallint,
    severe_malaria_history boolean,
    pneumococcal_vaccine boolean,
    h_influenzae_vaccine boolean,
    penicillin_prophylaxis boolean,
    on_hydroxyurea boolean,
    chronic_transfusions boolean,
    emergency_transfusions_per_year smallint,
    access_to_comprehensive_care boolean,
    has_regular_pain_medications boolean,
    growth_delay boolean,
    delayed_puberty boolean,
    outcome varchar(15),
    died boolean, 
    age_at_death_years numeric,
    cause_of_death varchar(50)
);

-- 2. Load the dataset
COPY sickle_cell_africa
FROM 'C:\Users\Emmanuel\Desktop\INSIGHT PORTFOLIO\CSV FILES\sickle_cell_africa_extra_large_10000.csv'
WITH (FORMAT CSV, HEADER);

COMMIT;

-- ==============================================================================
-- PHASE 2: DATABASE VIEWS & BASELINES
-- ==============================================================================

-- Creating a View for High-Risk Clinical Admissions
-- This allows analysts to query 'high_risk_patients' without typing the logic every time
CREATE OR REPLACE VIEW high_risk_patients AS
SELECT patient_id, age_years, genotype, hemoglobin_g_dl, wbc_count_k_ul
FROM sickle_cell_africa
WHERE hemoglobin_g_dl < 7.0 AND wbc_count_k_ul > 13;

-- Baseline Genotype Distribution
SELECT genotype, count(*) AS total_patients
FROM sickle_cell_africa
GROUP BY genotype
ORDER BY total_patients DESC;


-- ==============================================================================
-- PHASE 3: CORE CLINICAL KPIs (BURDEN, MORTALITY, ACCESS)
-- ==============================================================================

-- KPI 1: Pain Crises Burden by Genotype
SELECT genotype,
    percentile_cont(0.5) WITHIN GROUP(ORDER BY crises_per_year) AS median_crises_per_year,
    ROUND(AVG(crises_per_year), 2) AS avg_crises_per_year
FROM sickle_cell_africa
GROUP BY genotype
ORDER BY avg_crises_per_year DESC;

-- KPI 2: Mortality Rates and Average Age at Death
SELECT genotype,
    SUM(CAST(died AS integer)) AS total_deaths,
    ROUND(AVG(age_at_death_years), 1) AS avg_age_at_death
FROM sickle_cell_africa
GROUP BY genotype
ORDER BY total_deaths DESC;


-- ==============================================================================
-- PHASE 4: ADVANCED CLINICAL INSIGHTS (USING CTEs)
-- ==============================================================================

-- INSIGHT 1: The Stroke Danger Zone (Using a Common Table Expression)
WITH StrokePatients AS (
    SELECT patient_id, age_at_stroke_years, genotype, hemoglobin_g_dl, crises_per_year
    FROM sickle_cell_africa
    WHERE stroke_occurred IS TRUE
)
SELECT genotype, 
    COUNT(patient_id) AS stroke_count,
    ROUND(AVG(age_at_stroke_years), 2) AS avg_age_at_stroke,
    ROUND(AVG(hemoglobin_g_dl), 2) AS avg_hb_at_stroke
FROM StrokePatients
GROUP BY genotype
ORDER BY stroke_count DESC;

-- INSIGHT 2: The Malaria Trigger
SELECT genotype,
    ROUND(AVG(crises_per_year) FILTER (WHERE severe_malaria_history IS TRUE), 1) AS avg_crises_with_severe_malaria,
    ROUND(AVG(crises_per_year) FILTER (WHERE severe_malaria_history IS FALSE), 1) AS avg_crises_without_severe_malaria
FROM sickle_cell_africa
WHERE has_scd IS TRUE
GROUP BY genotype;


-- ==============================================================================
-- PHASE 5: ADVANCED ENGINEERING (WINDOW FUNCTIONS)
-- ==============================================================================

-- INSIGHT 3: Patient Severity Ranking within Genotype Cohorts
-- Identifies the top 3 most severe patients (by crisis frequency) per genotype
WITH RankedSeverity AS (
    SELECT 
        patient_id, 
        genotype, 
        crises_per_year,
        RANK() OVER (PARTITION BY genotype ORDER BY crises_per_year DESC) as severity_rank
    FROM sickle_cell_africa
    WHERE has_scd = TRUE
)
SELECT patient_id, genotype, crises_per_year, severity_rank
FROM RankedSeverity
WHERE severity_rank <= 3;