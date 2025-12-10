-- schema.sql
-- Complete Schema for ReverisCorp (Mumbai Syndicate DB)

DROP DATABASE IF EXISTS reveriscorp_db;
CREATE DATABASE reveriscorp_db;
USE reveriscorp_db;

-- ===================================================================================
-- 1. CORE ENTITIES
-- ===================================================================================

CREATE TABLE member (
    ssn INT AUTO_INCREMENT,
    f_name VARCHAR(50) NOT NULL,
    l_name VARCHAR(50) NOT NULL,
    mem_id INT,
    nickname VARCHAR(50),
    rank_title ENUM('CrewMember', 'Agent', 'Captain', 'RightHandMan', 'Boss') NOT NULL,
    date_initiated DATE,
    mem_status ENUM('Active', 'Incarcerated', 'Deceased'),
    cap_id INT,
    PRIMARY KEY (ssn)
);

CREATE TABLE crew (
    captain_id INT AUTO_INCREMENT,
    crew_name VARCHAR(100) NOT NULL UNIQUE,
    primary_racket VARCHAR(100),
    date_formed DATE,
    mssn INT NOT NULL,
    PRIMARY KEY (captain_id),
    FOREIGN KEY (mssn) REFERENCES member(ssn) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Resolve Circular Dependency
ALTER TABLE member
ADD CONSTRAINT fk_member_crew
FOREIGN KEY (cap_id) REFERENCES crew(captain_id) ON DELETE SET NULL ON UPDATE CASCADE;

-- ===================================================================================
-- 2. SUBCLASSES & CONTACTS
-- ===================================================================================

CREATE TABLE family (
    member_ssn INT NOT NULL,
    date_inducted DATE NOT NULL,
    family_relation VARCHAR(50),
    PRIMARY KEY (member_ssn),
    FOREIGN KEY (member_ssn) REFERENCES member(ssn) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE associate (
    member_ssn INT NOT NULL,
    speciality VARCHAR(100),
    sponsor_member_id INT, 
    PRIMARY KEY (member_ssn),
    FOREIGN KEY (member_ssn) REFERENCES member(ssn) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE member_contact_number (
    member_ssn INT NOT NULL,
    m_contact_num VARCHAR(20) NOT NULL,
    PRIMARY KEY (member_ssn, m_contact_num),
    FOREIGN KEY (member_ssn) REFERENCES member(ssn) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE intel_report (
    report_id INT AUTO_INCREMENT,
    subject_report VARCHAR(100) NOT NULL,
    report_content TEXT,
    credibility_rating ENUM('A', 'B', 'C') DEFAULT 'B',
    filing_date DATE NOT NULL,
    mem_ssn INT,
    PRIMARY KEY (report_id),
    FOREIGN KEY (mem_ssn) REFERENCES member(ssn) ON DELETE SET NULL ON UPDATE CASCADE
);

-- ===================================================================================
-- 3. DEPENDENTS (2NF Compliant)
-- ===================================================================================

-- 1. Details (Parent)
CREATE TABLE dependent_details (
    dep_name VARCHAR(100) NOT NULL,
    dob DATE,
    PRIMARY KEY (dep_name)
);

-- 2. Link (Child)
CREATE TABLE employee_dependent_link (
    dep_name VARCHAR(100) NOT NULL,
    dssn INT NOT NULL,
    relationship VARCHAR(50),
    PRIMARY KEY (dep_name, dssn),
    FOREIGN KEY (dssn) REFERENCES member(ssn) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (dep_name) REFERENCES dependent_details(dep_name) ON DELETE CASCADE ON UPDATE CASCADE
);

-- ===================================================================================
-- 4. TERRITORY & OPERATIONS
-- ===================================================================================

CREATE TABLE territory (
    territory_name VARCHAR(100) NOT NULL,
    rival_presence_level ENUM('Low', 'Medium', 'High'),
    estimated_weekly_revenue DECIMAL(15, 2),
    location VARCHAR(255),
    capt_id INT,
    PRIMARY KEY (territory_name),
    FOREIGN KEY (capt_id) REFERENCES crew(captain_id) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE operation (
    operation_id INT AUTO_INCREMENT,
    operation_type ENUM('Extortion', 'Gambling', 'Heist') NOT NULL,
    o_status ENUM('Planned', 'Active', 'Completed', 'Aborted') NOT NULL,
    target_desc TEXT,
    projected_monetary_value DECIMAL(15, 2),
    t_name VARCHAR(100), 
    PRIMARY KEY (operation_id),
    FOREIGN KEY (t_name) REFERENCES territory(territory_name) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE executes (
    operation_id INT NOT NULL,
    captain_id INT NOT NULL,
    PRIMARY KEY (operation_id, captain_id),
    FOREIGN KEY (operation_id) REFERENCES operation(operation_id) ON DELETE CASCADE,
    FOREIGN KEY (captain_id) REFERENCES crew(captain_id) ON DELETE CASCADE
);

-- ===================================================================================
-- 5. BUSINESS & FINANCE
-- ===================================================================================

CREATE TABLE front_business (
    business_id INT AUTO_INCREMENT,
    tax_id VARCHAR(50) UNIQUE,
    business_name VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    fb_type VARCHAR(50),
    PRIMARY KEY (business_id)
);

CREATE TABLE transaction (
    transaction_id INT AUTO_INCREMENT,
    amount DECIMAL(15, 2) NOT NULL,
    transaction_date DATE NOT NULL,
    bus_id INT, -- REMOVED UNIQUE constraint to allow multiple tx per business
    transaction_source VARCHAR(100),
    transaction_type ENUM('Clean', 'Dirty'),
    PRIMARY KEY (transaction_id),
    FOREIGN KEY (bus_id) REFERENCES front_business(business_id) ON DELETE SET NULL
);

-- ===================================================================================
-- 6. CUSTOMERS
-- ===================================================================================

CREATE TABLE customer_details (
    contact_num VARCHAR(50) NOT NULL,
    c_address VARCHAR(255),
    c_fname VARCHAR(100),
    c_lname VARCHAR(100),
    customer_type ENUM('Genuine', 'Illegal'),
    PRIMARY KEY (contact_num)
);

CREATE TABLE business_customer_link (
    business_id INT NOT NULL,
    contact_num VARCHAR(50) NOT NULL,
    tax_id VARCHAR(50) UNIQUE,
    PRIMARY KEY (business_id, contact_num),
    FOREIGN KEY (business_id) REFERENCES front_business(business_id) ON DELETE CASCADE,
    FOREIGN KEY (contact_num) REFERENCES customer_details(contact_num) ON DELETE CASCADE
);

CREATE TABLE serves (
    contact_num VARCHAR(50) NOT NULL,
    business_id INT NOT NULL,
    PRIMARY KEY (contact_num, business_id),
    FOREIGN KEY (contact_num) REFERENCES customer_details(contact_num) ON DELETE CASCADE,
    FOREIGN KEY (business_id) REFERENCES front_business(business_id) ON DELETE CASCADE
);

-- ===================================================================================
-- 7. COMPLEX RELATIONSHIPS
-- ===================================================================================

CREATE TABLE operates_through (
    captain_id INT NOT NULL,
    business_id INT NOT NULL,
    PRIMARY KEY (captain_id, business_id),
    FOREIGN KEY (captain_id) REFERENCES crew(captain_id) ON DELETE CASCADE,
    FOREIGN KEY (business_id) REFERENCES front_business(business_id) ON DELETE CASCADE
);

CREATE TABLE earnings_record (
    record_id INT AUTO_INCREMENT,
    date DATE NOT NULL,
    kick_up_amount DECIMAL(15, 2),
    amount_collected DECIMAL(15, 2),
    mem_id INT,
    op_id INT,
    PRIMARY KEY (record_id),
    FOREIGN KEY (mem_id) REFERENCES member(ssn) ON DELETE SET NULL,
    FOREIGN KEY (op_id) REFERENCES operation(operation_id) ON DELETE SET NULL
);

CREATE TABLE funds_cleaning (
    captain_id INT NOT NULL,
    operation_id INT NOT NULL,
    business_id INT NOT NULL,
    PRIMARY KEY (captain_id, operation_id, business_id),
    FOREIGN KEY (captain_id) REFERENCES crew(captain_id) ON DELETE CASCADE,
    FOREIGN KEY (operation_id) REFERENCES operation(operation_id) ON DELETE CASCADE,
    FOREIGN KEY (business_id) REFERENCES front_business(business_id) ON DELETE CASCADE
);

CREATE TABLE involved_in (
    record_id INT NOT NULL,
    operation_id INT NOT NULL,
    ssn INT NOT NULL,
    PRIMARY KEY (record_id, operation_id, ssn),
    FOREIGN KEY (record_id) REFERENCES earnings_record(record_id) ON DELETE CASCADE,
    FOREIGN KEY (operation_id) REFERENCES operation(operation_id) ON DELETE CASCADE,
    FOREIGN KEY (ssn) REFERENCES member(ssn) ON DELETE CASCADE
);
