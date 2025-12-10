-- populate.sql
-- Complete Data Insertion for ReverisCorp (Bhandarkar Family Syndicate)
-- Context: Mumbai Underworld (B-Company, Kala Naag, Nadaan Parindey)

USE reveriscorp_db;

-- 1. DISABLE FK CHECKS
SET FOREIGN_KEY_CHECKS = 0;

-- ===================================================================================
-- 2. MEMBERS
-- ===================================================================================

-- THE BOSS
INSERT INTO member (ssn, f_name, l_name, mem_id, nickname, rank_title, date_initiated, mem_status, cap_id)
VALUES (1001, 'Bhairav', 'Bhandarkar', 1, 'Bhai', 'Boss', '1995-01-01', 'Active', NULL);

-- CAPTAINS
INSERT INTO member (ssn, f_name, l_name, mem_id, nickname, rank_title, date_initiated, mem_status, cap_id) VALUES 
(1002, 'Rajan', 'Bhandarkar', 101, 'Bada', 'Captain', '2002-03-15', 'Active', NULL), -- Leads Kala Naag
(1003, 'Chhota', 'Kamal', 201, 'Chhota', 'Captain', '2005-07-22', 'Active', NULL);    -- Leads Nadaan Parindey

-- LIEUTENANTS & SOLDIERS
INSERT INTO member (ssn, f_name, l_name, mem_id, nickname, rank_title, date_initiated, mem_status, cap_id) VALUES 
(1004, 'Salim', 'Kazi', 102, 'Shotgun', 'RightHandMan', '1998-11-10', 'Active', NULL), 
(1005, 'Amrita', 'Rao', 202, 'The Viper', 'Agent', '2015-02-01', 'Active', NULL),     
(1006, 'Javed', 'Khan', 203, 'J', 'CrewMember', '2018-08-25', 'Incarcerated', NULL),  -- << TARGET FOR QUERY 4
(1007, 'Priya', 'Verma', 301, 'Oracle', 'Agent', '2020-05-19', 'Active', NULL),         
(1008, 'Vikram', 'Singh', 103, 'Vicky', 'CrewMember', '2000-01-01', 'Deceased', NULL),
(1009, 'Rahul', 'Dubey', 401, 'Knuckles', 'CrewMember', '2024-01-15', 'Active', NULL),
(1010, 'Sameer', 'Siddiqui', 402, 'Driver', 'CrewMember', '2024-02-20', 'Active', NULL);

-- ===================================================================================
-- 3. CREWS
-- ===================================================================================

INSERT INTO crew (captain_id, crew_name, primary_racket, date_formed, mssn) VALUES 
(1, 'B-Company', 'High-Level Extortion', '1995-01-01', 1001), 
(2, 'Kala Naag', 'Land Grabs & Smuggling', '2002-03-15', 1002),
(3, 'Nadaan Parindey', 'Gambling & Hawala', '2005-07-22', 1003);

-- ===================================================================================
-- 4. UPDATE LINKS
-- ===================================================================================

UPDATE member SET cap_id = 1 WHERE ssn IN (1001, 1004, 1008); -- B-Company
UPDATE member SET cap_id = 2 WHERE ssn IN (1002, 1005, 1006, 1009); -- Kala Naag
UPDATE member SET cap_id = 3 WHERE ssn IN (1003, 1007, 1010); -- Nadaan Parindey

-- ===================================================================================
-- 5. SUBCLASSES & CONTACTS
-- ===================================================================================

INSERT INTO family (member_ssn, date_inducted, family_relation) VALUES 
(1001, '1995-01-01', 'Head of Bhandarkar Family'),
(1002, '2002-03-15', 'Cousin of Head');

INSERT INTO associate (member_ssn, speciality, sponsor_member_id) VALUES 
(1005, 'Cyber Security', 1002), 
(1007, 'Forensic Accounting', 1003);        

INSERT INTO member_contact_number (member_ssn, m_contact_num) VALUES 
(1001, '+91-98200-00001'), 
(1002, '+91-98200-00002'),
(1006, '+91-98200-PRISON'); 

-- ===================================================================================
-- 6. DEPENDENTS (2NF)
-- ===================================================================================

INSERT INTO dependent_details (dep_name, dob) VALUES 
('Rima Bhandarkar', '1980-04-12'), 
('Aryan Kazi', '2018-09-01'),
('Sana Bhandarkar', '1998-12-25');

INSERT INTO employee_dependent_link (dep_name, dssn, relationship) VALUES 
('Rima Bhandarkar', 1002, 'Wife'),       
('Aryan Kazi', 1004, 'Son'),         
('Sana Bhandarkar', 1001, 'Daughter');   

-- ===================================================================================
-- 7. TERRITORIES & INTEL
-- ===================================================================================

INSERT INTO territory (territory_name, rival_presence_level, estimated_weekly_revenue, location, capt_id) VALUES 
('Colaba', 'Low', 750000.00, 'South Mumbai CBD', 1),
('Bandra West', 'Medium', 420000.00, 'High-End Residential', 2), -- << TARGET FOR QUERY 6
('Dharavi', 'High', 150000.00, 'Industrial Slum', 3);           -- << TARGET FOR QUERY 6

INSERT INTO intel_report (subject_report, report_content, credibility_rating, filing_date, mem_ssn) VALUES 
('Rival Scouting', 'Unknown actors seen asking about protection rates in Bandra West.', 'B', '2025-10-15', 1005),
('Hawala Interception', 'Tip off about cash movement in Dharavi sector 5.', 'C', '2025-11-01', 1007);

-- ===================================================================================
-- 8. OPERATIONS
-- ===================================================================================

INSERT INTO operation (operation_id, operation_type, o_status, target_desc, projected_monetary_value, t_name) VALUES 
(1, 'Extortion', 'Active', 'Colaba Hotels Protection', 2000000.00, 'Colaba'),
(2, 'Gambling', 'Active', 'IPL Cricket Betting', 5000000.00, 'Bandra West'),
(3, 'Heist', 'Planned', 'Zaveri Bazaar Transport', 15000000.00, 'Colaba'),
(4, 'Extortion', 'Aborted', 'Politician Shakedown', 50000.00, 'Dharavi');

INSERT INTO executes (operation_id, captain_id) VALUES 
(1, 1), (2, 2), (3, 1), (4, 3); 

-- ===================================================================================
-- 9. BUSINESSES & TRANSACTIONS
-- ===================================================================================

INSERT INTO front_business (business_id, tax_id, business_name, address, fb_type) VALUES 
(1, 'TX-70150', 'Spice Route Hospitality', 'Colaba', 'Restaurant'),
(2, 'TX-98201', 'Bhandarkar Real Estate', 'Bandra', 'Construction'), 
(3, 'TX-30330', 'Global Imports', 'Port Trust', 'Logistics'),
(4, 'TX-55441', 'Gully Gaming Cafe', 'Dharavi', 'Gaming Center');

-- TRANSACTIONS
INSERT INTO transaction (amount, transaction_date, bus_id, transaction_source, transaction_type) VALUES 
(1500000.00, '2025-10-01', 1, 'Catering Contract', 'Dirty'),      
(50000.00, '2025-10-02', 1, 'Cash Deposit', 'Clean'),              
-- TARGETS FOR QUERY 1 (Small Laundering)
(15000.00, '2025-11-10', 4, 'Street Corner Collection', 'Dirty'),
(45500.00, '2025-11-12', 1, 'Backroom Poker Night', 'Dirty'),    
(92000.00, '2025-11-15', 2, 'Bribe: Local Inspector', 'Dirty');  

-- ===================================================================================
-- 10. CUSTOMERS
-- ===================================================================================

INSERT INTO customer_details (contact_num, c_address, c_fname, c_lname, customer_type) VALUES 
('9101010101', 'Parel', 'Ajay', 'Mehta', 'Genuine'),
('9202020202', 'Unknown', 'Rocky', 'Bhau', 'Illegal');

INSERT INTO business_customer_link (business_id, contact_num, tax_id) VALUES 
(1, '9101010101', 'CUST-77881'),
(4, '9202020202', 'CUST-99002');

INSERT INTO serves (contact_num, business_id) VALUES ('9101010101', 1), ('9202020202', 4);

-- ===================================================================================
-- 11. COMPLEX RELATIONSHIPS
-- ===================================================================================

INSERT INTO operates_through (captain_id, business_id) VALUES (1, 1), (2, 2), (3, 4);

-- EARNINGS RECORDS (Ensures Leaderboard is Populated)
INSERT INTO earnings_record (record_id, date, kick_up_amount, amount_collected, mem_id, op_id) VALUES 
(1, '2025-10-15', 200000.00, 1000000.00, 1004, 1), -- Boss's Crew
(2, '2025-10-20', 50000.00, 250000.00, 1005, 2),  -- Kala Naag
(3, '2025-11-01', 10000.00, 50000.00, 1009, 2),   -- Kala Naag
(4, '2025-11-12', 9000.00, 45500.00, 1002, 2),    -- Kala Naag
(5, '2025-11-05', 0.00, 5000.00, 1007, 4);        -- Nadaan Parindey

INSERT INTO involved_in (record_id, operation_id, ssn) VALUES 
(1, 1, 1004), (2, 2, 1005), (3, 2, 1009), (4, 2, 1002);

INSERT INTO funds_cleaning (captain_id, operation_id, business_id) VALUES 
(1, 1, 1), (2, 2, 2), (3, 4, 4);

-- 12. RE-ENABLE FK CHECKS
SET FOREIGN_KEY_CHECKS = 1;
