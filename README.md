# Phase 2 Supplier Risk Compliance Auditor

## Project Overview
This project provides an automated auditing system for Karoo Organics to ensure all suppliers meet certification and engagement standards. It identifies at-risk suppliers based on specific criteria and updates their status in the database to trigger a review process, mitigating reputational and regulatory risks.

## Deliverables
- `auditor_views.sql`: Contains the `v_supplier_health` view, combining data from Suppliers, Orders, and Harvests to calculate key metrics, as well as the risk-flagging query.
- `audit_suppliers.py`: A Python script that connects to the database, executes the risk query, and updates the status of flagged suppliers to 'Review'.
- `test_data.sql`: A SQL script to create the necessary tables and populate them with sample data covering various risk scenarios for testing purposes.

## Risk Logic
The auditing system flags a supplier for review if they meet any of the following conditions:

1. **Certification Expiry**: The supplier's certification has expired or is expiring within the next 30 days. This is calculated using `cert_expiry_date` compared to `CURRENT_DATE`.
2. **Order Volume**: The supplier has had zero orders in the last 90 days. This indicates low engagement or potential operational issues.
3. **Yield Decline**: The supplier's latest harvest yield has dropped below 80% of their 3-harvest rolling average yield. This suggests a significant drop in production capacity or quality.

## Compliance Considerations
- **Data Integrity**: The Python script uses parameterized SQL queries to prevent SQL injection vulnerabilities.
- **Transactional Safety**: The update process is wrapped in a `try-except` block. If any error occurs during the update of multiple suppliers, a `conn.rollback()` is executed to ensure no partial updates are committed to the database, maintaining data consistency.
- **Auditing Trail**: The `last_audit` column is updated to `CURRENT_DATE` whenever a supplier's status is changed to 'Review', providing a basic audit trail.

## Setup and Testing
1. Execute `test_data.sql` in your PostgreSQL database to create tables and insert sample data.
2. Execute `auditor_views.sql` to create the required views.
3. Run the Python script (ensure `psycopg2` is installed):
   ```bash
   pip install psycopg2-binary
   export DB_HOST=localhost
   export DB_PORT=5432
   export DB_NAME=karoo_db
   export DB_USER=postgres
   export DB_PASSWORD=postgres
   python audit_suppliers.py
   ```
