-- Create v_supplier_health view that combines suppliers, orders, and harvest data
DROP VIEW IF EXISTS v_supplier_health CASCADE;

CREATE VIEW v_supplier_health AS
WITH SupplierHarvests AS (
    SELECT 
        supplier_id,
        yield_kg,
        harvest_date,
        ROW_NUMBER() OVER(PARTITION BY supplier_id ORDER BY harvest_date DESC) as rn,
        AVG(yield_kg) OVER (
            PARTITION BY supplier_id 
            ORDER BY harvest_date 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_avg_yield
    FROM Harvests
),
LatestHarvests AS (
    SELECT 
        supplier_id,
        yield_kg AS latest_yield,
        rolling_avg_yield
    FROM SupplierHarvests
    WHERE rn = 1
),
SupplierOrders AS (
    SELECT 
        supplier_id,
        COUNT(order_id) AS orders_90d
    FROM Orders
    WHERE order_date >= CURRENT_DATE - INTERVAL '90 days'
    GROUP BY supplier_id
)
SELECT 
    s.supplier_id,
    s.name,
    s.cert_expiry_date,
    s.status,
    s.last_audit,
    CASE 
        WHEN s.cert_expiry_date IS NULL THEN 'Unknown'
        WHEN s.cert_expiry_date < CURRENT_DATE THEN 'Expired'
        WHEN s.cert_expiry_date <= CURRENT_DATE + INTERVAL '30 days' THEN 'Expiring Soon'
        ELSE 'Valid'
    END AS cert_status,
    COALESCE(so.orders_90d, 0) AS orders_90d,
    lh.latest_yield,
    lh.rolling_avg_yield
FROM Suppliers s
LEFT JOIN LatestHarvests lh ON s.supplier_id = lh.supplier_id
LEFT JOIN SupplierOrders so ON s.supplier_id = so.supplier_id;

-- Risk-Flagging Query
-- Identifies suppliers needing review based on:
-- 1. Certification expiry <= 30 days
-- 2. Zero orders in last 90 days
-- 3. Latest yield < 80% of 3-harvest rolling average

-- You can use this query in the python script to get the at_risk_ids
-- SELECT supplier_id, name, cert_status, orders_90d, latest_yield, rolling_avg_yield
-- FROM v_supplier_health
-- WHERE cert_status IN ('Expired', 'Expiring Soon', 'Unknown')
--    OR orders_90d = 0
--    OR latest_yield < (0.8 * rolling_avg_yield);
