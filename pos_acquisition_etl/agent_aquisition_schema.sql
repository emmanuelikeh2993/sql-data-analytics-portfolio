DROP TABLE IF EXISTS pos_acquisitions_raw;

CREATE TABLE pos_acquisitions_raw (
    record_id serial PRIMARY KEY,
    agent_id_raw varchar(50),
    agent_name varchar(100),
    monthly_volume varchar(50),
    status_raw varchar(50),
    metadata_dump varchar(255)
);

INSERT INTO pos_acquisitions_raw (agent_id_raw, agent_name, monthly_volume, status_raw, metadata_dump) VALUES
(' AGT-001 ', 'Oluwaseun   Adeyemi', '₦4,500,000.50', ' ACTIVE ', 'loc:Lagos|type:Android|kyc:verified'),
('agt_002', 'chidi eze', ' 3200000 ', 'actv', 'loc:Abuja|type:Linux|kyc:verified'),
('AGT-003', 'Amina  bello', '₦-150,000.00', 'Suspended', 'loc:Kano|type:Android|kyc:failed'),
('004', '  musa ibrahim', 'NULL', 'OFFLINE', 'loc:Lagos|type:Linux|kyc:pending'),
(' AGT-001 ', 'Oluwaseun   Adeyemi', '₦4,500,000.50', ' ACTIVE ', 'loc:Lagos|type:Android|kyc:verified'), 
('agt_005', 'Ngozi  Okafor', '₦8,900,200', ' active ', 'loc:Oyo|type:Android|kyc:verified'),
('AGT#006', 'Tunde  Bakare', '1,200,500.00', 'susp.', 'loc:Oyo|type:Linux|kyc:failed');