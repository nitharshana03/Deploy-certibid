-- CertiBid AI - All-in-One Cloud MySQL Setup (Aiven / MySQL 8.0)
-- Run this single script in DBeaver, MySQL Workbench, or Aiven Query Editor.
-- Note: auth-service DataInitializer automatically seeds/repairs valid BCrypt
-- passwords ('password123') for admin@certibid.com, officer@certibid.com, vendor@certibid.com.

-- ============================================================
-- 1. AUTH DATABASE
-- ============================================================
CREATE DATABASE IF NOT EXISTS certibid_auth_db;
USE certibid_auth_db;

CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(150) NOT NULL,
    role VARCHAR(30) NOT NULL,
    role_title VARCHAR(100),
    department VARCHAR(150),
    organization VARCHAR(200),
    vendor_id VARCHAR(36),
    avatar VARCHAR(10),
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    last_login_at DATETIME,
    created_at DATETIME NOT NULL,
    updated_at DATETIME
);

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    otp_code VARCHAR(10) NOT NULL,
    reset_token VARCHAR(100),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    expires_at DATETIME NOT NULL,
    created_at DATETIME NOT NULL
);

-- ============================================================
-- 2. PROCUREMENT DATABASE
-- ============================================================
CREATE DATABASE IF NOT EXISTS certibid_procurement_db;
USE certibid_procurement_db;

CREATE TABLE IF NOT EXISTS vendors (
    id VARCHAR(36) PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    registration_no VARCHAR(100),
    contact_email VARCHAR(255) NOT NULL,
    contact_phone VARCHAR(50),
    address TEXT,
    verification_status VARCHAR(50) DEFAULT 'Pending',
    rating DOUBLE DEFAULT 0.0,
    category VARCHAR(100),
    eligibility_score INT DEFAULT 85,
    risk_score INT DEFAULT 20,
    risk_level VARCHAR(30) DEFAULT 'Low',
    financial_health VARCHAR(10) DEFAULT 'A',
    blacklisted BOOLEAN DEFAULT FALSE,
    completed_projects_count INT DEFAULT 0,
    tax_status VARCHAR(50) DEFAULT 'Verified',
    created_at DATETIME NOT NULL,
    updated_at DATETIME
);

CREATE TABLE IF NOT EXISTS tenders (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(100),
    estimated_budget DOUBLE NOT NULL,
    currency VARCHAR(10) DEFAULT 'USD',
    emd_amount DOUBLE,
    status VARCHAR(50) DEFAULT 'Published',
    publishing_date VARCHAR(50),
    submission_deadline VARCHAR(50),
    risk_level VARCHAR(30) DEFAULT 'Low',
    ai_risk_score INT DEFAULT 15,
    eligible_vendors_count INT DEFAULT 10,
    bids_count INT DEFAULT 0,
    created_by VARCHAR(100),
    department VARCHAR(100),
    created_at DATETIME NOT NULL,
    updated_at DATETIME
);

CREATE TABLE IF NOT EXISTS bids (
    id VARCHAR(36) PRIMARY KEY,
    tender_id VARCHAR(36) NOT NULL,
    vendor_id VARCHAR(36) NOT NULL,
    vendor_name VARCHAR(255),
    proposed_amount DOUBLE NOT NULL,
    completion_time_days INT,
    status VARCHAR(50) DEFAULT 'Submitted',
    proposal_summary TEXT,
    submission_date VARCHAR(50),
    bid_score DOUBLE DEFAULT 85.0,
    ai_risk_score INT DEFAULT 15,
    risk_level VARCHAR(30) DEFAULT 'Low',
    price_anomaly_ratio DOUBLE DEFAULT 0.0,
    collusion_probability DOUBLE DEFAULT 0.0,
    compliance_score INT DEFAULT 95,
    emd_payment_status VARCHAR(50) DEFAULT 'Verified & Paid',
    emd_transaction_id VARCHAR(100),
    submitted_at DATETIME NOT NULL,
    FOREIGN KEY (tender_id) REFERENCES tenders(id),
    FOREIGN KEY (vendor_id) REFERENCES vendors(id)
);

CREATE TABLE IF NOT EXISTS documents (
    id VARCHAR(36) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    vendor_id VARCHAR(36) NOT NULL,
    tender_id VARCHAR(36),
    bid_id VARCHAR(36),
    document_type VARCHAR(100) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    status VARCHAR(30) DEFAULT 'Under Review',
    uploaded_at DATE NOT NULL,
    ai_confidence INT DEFAULT 90,
    verified_by VARCHAR(150),
    resubmission_reason TEXT,
    FOREIGN KEY (vendor_id) REFERENCES vendors(id)
);

CREATE TABLE IF NOT EXISTS transactions (
    id VARCHAR(36) PRIMARY KEY,
    transaction_ref VARCHAR(100) NOT NULL UNIQUE,
    tender_id VARCHAR(36),
    tender_title VARCHAR(255),
    vendor_id VARCHAR(36),
    vendor_name VARCHAR(255),
    type VARCHAR(50) NOT NULL,
    amount DOUBLE NOT NULL,
    currency VARCHAR(10) DEFAULT 'USD',
    status VARCHAR(50) NOT NULL,
    invoice_no VARCHAR(100),
    receipt_url VARCHAR(255),
    date VARCHAR(50),
    created_at DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS audit_logs (
    id VARCHAR(36) PRIMARY KEY,
    action VARCHAR(100) NOT NULL,
    user VARCHAR(150),
    user_role VARCHAR(50),
    entity VARCHAR(100),
    timestamp VARCHAR(100) NOT NULL,
    ip_address VARCHAR(50),
    severity VARCHAR(30) DEFAULT 'Low'
);

CREATE TABLE IF NOT EXISTS notifications (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) DEFAULT 'INFO',
    timestamp VARCHAR(100),
    is_read BOOLEAN DEFAULT FALSE,
    created_at DATETIME NOT NULL
);

INSERT INTO vendors (id, company_name, registration_no, contact_email, contact_phone, address, verification_status, rating, category, created_at)
VALUES
('VND-10029', 'Acme Construction Services', 'REG-2024-8891', 'vendor@certibid.com', '+1-555-0192', '100 Industrial Parkway, Metro City', 'Verified', 4.8, 'Civil Construction', NOW()),
('VND-10030', 'Apex Engineering Corp', 'REG-2024-9912', 'contact@apexeng.com', '+1-555-0188', '45 Enterprise Way, Innovation Park', 'Verified', 4.6, 'Electrical Systems', NOW()),
('VND-10031', 'Global Tech Solutions', 'REG-2024-3310', 'info@globaltech.io', '+1-555-0144', '800 Cyber Boulevard, Suite 300', 'Verified', 4.9, 'Information Technology', NOW())
ON DUPLICATE KEY UPDATE company_name=company_name;

INSERT INTO tenders (id, title, description, category, estimated_budget, currency, emd_amount, status, created_by, department, bids_count, submission_deadline, created_at)
VALUES
('TND-2026-8901', 'City Smart Highway Expansion Project', 'Construction of 12km 6-lane smart highway incorporating IoT traffic management sensors and LED lighting.', 'Civil Construction', 15000000.0, 'USD', 300000.0, 'Published', 'Sarah Connor', 'Infrastructure & Public Works', 2, '2026-09-15', NOW()),
('TND-2026-8902', 'Enterprise Cloud Migration & AI Analytics Platform', 'Full migration of legacy municipal data centers to hybrid cloud architecture with automated AI data pipelines.', 'Information Technology', 4500000.0, 'USD', 90000.0, 'Published', 'Sarah Connor', 'IT Operations', 1, '2026-09-01', NOW())
ON DUPLICATE KEY UPDATE title=title;

INSERT INTO bids (id, tender_id, vendor_id, vendor_name, proposed_amount, completion_time_days, status, proposal_summary, submitted_at)
VALUES
('BID-9901', 'TND-2026-8901', 'VND-10029', 'Acme Construction Services', 14200000.0, 180, 'Submitted', 'Comprehensive turnkey proposal leveraging pre-fabricated steel structures and IoT sensors.', NOW()),
('BID-9902', 'TND-2026-8901', 'VND-10030', 'Apex Engineering Corp', 14850000.0, 210, 'Submitted', 'State-of-the-art highway expansion with 5-year warranty on digital sensor systems.', NOW())
ON DUPLICATE KEY UPDATE proposed_amount=proposed_amount;

INSERT INTO transactions (id, transaction_ref, tender_id, tender_title, vendor_id, vendor_name, type, amount, currency, status, invoice_no, receipt_url, date, created_at)
VALUES
('TX-8801', 'TXN-EMD-2026-001', 'TND-2026-8901', 'City Smart Highway Expansion Project', 'VND-10029', 'Acme Construction Services', 'EMD Deposit', 300000.0, 'USD', 'Completed', 'INV-EMD-8801', '#', '2026-08-13', NOW())
ON DUPLICATE KEY UPDATE transaction_ref=transaction_ref;

INSERT INTO audit_logs (id, user, user_role, action, entity, timestamp, ip_address, severity)
VALUES
('LOG-1001', 'Sarah Connor', 'OFFICER', 'CREATE_TENDER', 'TND-2026-8901', '2026-08-13 10:00:00', '127.0.0.1', 'Low'),
('LOG-1002', 'Acme Construction Services', 'VENDOR', 'SUBMIT_BID', 'BID-9901', '2026-08-13 10:15:00', '127.0.0.1', 'Low')
ON DUPLICATE KEY UPDATE id=id;

-- ============================================================
-- 3. AI RISK DATABASE
-- ============================================================
CREATE DATABASE IF NOT EXISTS certibid_risk_db;
USE certibid_risk_db;

CREATE TABLE IF NOT EXISTS risk_analyses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    bid_id VARCHAR(36) NOT NULL UNIQUE,
    tender_id VARCHAR(36),
    vendor_id VARCHAR(36),
    tender_title VARCHAR(255),
    vendor_name VARCHAR(255),
    overall_risk_score INT,
    risk_level VARCHAR(30),
    confidence_score DOUBLE,
    price_anomaly_score INT,
    collusion_probability DOUBLE,
    financial_risk_score INT,
    compliance_score INT,
    risk_indicators_json TEXT,
    explainable_ai_json TEXT,
    timeline_json TEXT,
    key_factors TEXT,
    recommendations TEXT,
    flagged_items TEXT,
    analysis_summary TEXT,
    status VARCHAR(30) DEFAULT 'COMPLETED',
    is_escalated BOOLEAN DEFAULT FALSE,
    escalated_to VARCHAR(100),
    escalated_by VARCHAR(100),
    escalation_notes TEXT,
    created_at DATETIME,
    updated_at DATETIME,
    analyzed_at DATETIME
);

CREATE TABLE IF NOT EXISTS escalation_logs (
    id VARCHAR(36) PRIMARY KEY,
    bid_id VARCHAR(36) NOT NULL,
    escalated_by VARCHAR(100) NOT NULL,
    escalated_to VARCHAR(100) NOT NULL,
    reason TEXT NOT NULL,
    urgency VARCHAR(30) DEFAULT 'HIGH',
    status VARCHAR(30) DEFAULT 'OPEN',
    created_at DATETIME NOT NULL
);

INSERT INTO risk_analyses (id, bid_id, tender_id, vendor_id, tender_title, vendor_name, overall_risk_score, risk_level, confidence_score, price_anomaly_score, collusion_probability, financial_risk_score, compliance_score, risk_indicators_json, explainable_ai_json, timeline_json, key_factors, recommendations, analysis_summary, status, created_at, analyzed_at)
VALUES
(1, 'BID-9901', 'TND-2026-8901', 'VND-10029', 'City Smart Highway Expansion Project', 'Acme Construction Services', 18, 'Low', 96.5, 12, 3.2, 15, 95,
'{"priceAnomaly":{"score":12,"status":"Normal","details":"Price proposal is 5.3% below estimated budget, within healthy margin."},"collusionDetection":{"score":3,"status":"Clear","details":"No bidding pattern similarities or IP address overlap detected."}}',
'{"keyFactors":["Standard price proposal within benchmark variance.","Verified corporate credentials and active tax status."],"recommendations":["Proceed to standard technical bid evaluation."]}',
'[{"step":"AI Scan & Anomaly Analysis","result":"Completed","date":"2026-08-13 10:00:00"}]',
'["Standard price proposal within benchmark variance.", "Verified corporate credentials."]',
'["Proceed to standard technical evaluation."]',
'Comprehensive AI risk scan completed successfully. Low risk score with high confidence.', 'COMPLETED', NOW(), NOW())
ON DUPLICATE KEY UPDATE bid_id=bid_id;
