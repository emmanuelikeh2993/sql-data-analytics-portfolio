-- ==========================================
-- ETL PIPELINE: POS ACQUISITION DATA CLEANING
-- ==========================================

-- 1. CREATING A BACKUP TABLE
CREATE TABLE pos_acquisition_raw_backup AS
SELECT *, '2026-08-11'::date AS reviewed_date
FROM pos_acquisitions_raw;

START TRANSACTION;

-- 2. DEDUPLICATION (Industry Standard Method)
DELETE FROM pos_acquisitions_raw
WHERE record_id NOT IN (
    SELECT MIN(record_id)
    FROM pos_acquisitions_raw
    GROUP BY agent_id_raw
);

-- 3. HANDLING NULLS 
UPDATE pos_acquisitions_raw
SET monthly_volume = '0'
WHERE monthly_volume = 'NULL';

-- 4. FORMATTING CATEGORICAL DATA (Status)
UPDATE pos_acquisitions_raw
SET status_raw = CASE
	WHEN status_raw ILIKE '%act%' THEN 'Active'
	WHEN status_raw ILIKE '%sus%' THEN 'Suspended'
	WHEN status_raw ILIKE '%OFF%' THEN 'Offline'
END;

-- 5. TEXT CLEANING (Names)
UPDATE pos_acquisitions_raw
SET agent_name = INITCAP(TRIM(agent_name));

-- 6. MONETARY CLEANING (Removing symbols, commas, and negative signs)
UPDATE pos_acquisitions_raw
SET monthly_volume = REPLACE(monthly_volume, '₦', '');

UPDATE pos_acquisitions_raw
SET monthly_volume = TRIM(REPLACE(monthly_volume, ',', ''));

UPDATE pos_acquisitions_raw
SET monthly_volume = TRIM(REPLACE(monthly_volume, '-', ''));

-- 7. STANDARDIZING AGENT IDs
UPDATE pos_acquisitions_raw
SET agent_id_raw = CASE
	WHEN agent_id_raw LIKE '%-%' THEN UPPER(TRIM(REPLACE(agent_id_raw, '-', '_')))
	WHEN agent_id_raw LIKE '%#%' THEN UPPER(TRIM(REPLACE(agent_id_raw, '#', '_')))
	WHEN agent_id_raw LIKE '%*%' THEN UPPER(TRIM(REPLACE(agent_id_raw, '*', '_')))
	ELSE agent_id_raw
END;

UPDATE pos_acquisitions_raw
SET agent_id_raw = 'AGT_' || agent_id_raw
WHERE agent_id_raw NOT ILIKE 'AGT%';

-- 8. ADDING SEGMENTATION COLUMNS
ALTER TABLE pos_acquisitions_raw 
    ADD COLUMN pos_location varchar(15),
	ADD COLUMN pos_type varchar(20),
	ADD COLUMN kyc varchar(20);

-- 9. EXTRACTING METADATA
UPDATE pos_acquisitions_raw
SET pos_location = SPLIT_PART(SPLIT_PART(metadata_dump, '|', 1), ':', 2),
    pos_type     = SPLIT_PART(SPLIT_PART(metadata_dump, '|', 2), ':', 2),
    kyc          = SPLIT_PART(SPLIT_PART(metadata_dump, '|', 3), ':', 2);

-- 10. DATA TYPE CASTING
ALTER TABLE pos_acquisitions_raw
ALTER COLUMN monthly_volume TYPE numeric(12,2) USING monthly_volume::numeric;

-- 11. LOCK IN THE CHANGES
COMMIT TRANSACTION;


-- ==========================================
-- 12. THE BUSINESS INSIGHT (Final Output)
-- ==========================================

SELECT 
    pos_location AS region,
    COUNT(agent_id_raw) AS number_of_active_agents,
    ROUND(AVG(monthly_volume), 2) AS average_monthly_volume
FROM 
    pos_acquisitions_raw
WHERE 
    status_raw = 'Active' 
GROUP BY 
    pos_location
ORDER BY 
    average_monthly_volume DESC;
