DROP TABLE IF EXISTS Harvests CASCADE;
DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS Suppliers CASCADE;

CREATE TABLE Suppliers (
    supplier_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    cert_expiry_date DATE,
    status VARCHAR(50) DEFAULT 'Active',
    last_audit DATE
);

CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    supplier_id INT REFERENCES Suppliers(supplier_id),
    order_date DATE,
    amount DECIMAL(10, 2)
);

CREATE TABLE Harvests (
    harvest_id SERIAL PRIMARY KEY,
    supplier_id INT REFERENCES Suppliers(supplier_id),
    harvest_date DATE,
    yield_kg DECIMAL(10, 2)
);

-- Seed Data

-- Supplier 1: Healthy supplier, no risk
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date, status) VALUES 
(1, 'Green Valley Organics', CURRENT_DATE + INTERVAL '100 days', 'Active');
-- Recent orders
INSERT INTO Orders (supplier_id, order_date) VALUES 
(1, CURRENT_DATE - INTERVAL '10 days'),
(1, CURRENT_DATE - INTERVAL '45 days');
-- Good yields
INSERT INTO Harvests (supplier_id, harvest_date, yield_kg) VALUES 
(1, CURRENT_DATE - INTERVAL '180 days', 1000),
(1, CURRENT_DATE - INTERVAL '90 days', 1050),
(1, CURRENT_DATE - INTERVAL '10 days', 1100);

-- Supplier 2: Risk - Certification expiring soon (<= 30 days)
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date, status) VALUES 
(2, 'Sunny Farms', CURRENT_DATE + INTERVAL '15 days', 'Active');
INSERT INTO Orders (supplier_id, order_date) VALUES 
(2, CURRENT_DATE - INTERVAL '20 days');
INSERT INTO Harvests (supplier_id, harvest_date, yield_kg) VALUES 
(2, CURRENT_DATE - INTERVAL '30 days', 800);

-- Supplier 3: Risk - Zero orders in last 90 days
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date, status) VALUES 
(3, 'Old Roots', CURRENT_DATE + INTERVAL '200 days', 'Active');
INSERT INTO Orders (supplier_id, order_date) VALUES 
(3, CURRENT_DATE - INTERVAL '100 days'); -- Over 90 days ago
INSERT INTO Harvests (supplier_id, harvest_date, yield_kg) VALUES 
(3, CURRENT_DATE - INTERVAL '30 days', 900);

-- Supplier 4: Risk - Latest yield < 80% of 3-harvest rolling average
-- Yields: 1000, 1000, 700 (avg is 900, 80% of avg is 720, 700 < 720)
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date, status) VALUES 
(4, 'Falling Leaves', CURRENT_DATE + INTERVAL '300 days', 'Active');
INSERT INTO Orders (supplier_id, order_date) VALUES 
(4, CURRENT_DATE - INTERVAL '10 days');
INSERT INTO Harvests (supplier_id, harvest_date, yield_kg) VALUES 
(4, CURRENT_DATE - INTERVAL '200 days', 1000),
(4, CURRENT_DATE - INTERVAL '100 days', 1000),
(4, CURRENT_DATE - INTERVAL '10 days', 700);

-- Supplier 5: Risk - Expired certification
INSERT INTO Suppliers (supplier_id, name, cert_expiry_date, status) VALUES 
(5, 'Winter Frost', CURRENT_DATE - INTERVAL '5 days', 'Active');
INSERT INTO Orders (supplier_id, order_date) VALUES 
(5, CURRENT_DATE - INTERVAL '10 days');
INSERT INTO Harvests (supplier_id, harvest_date, yield_kg) VALUES 
(5, CURRENT_DATE - INTERVAL '30 days', 1200);

-- Adjust sequence
SELECT setval('suppliers_supplier_id_seq', (SELECT MAX(supplier_id) FROM Suppliers));
