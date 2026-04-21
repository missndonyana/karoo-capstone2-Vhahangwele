import psycopg2
from psycopg2 import Error
import os

def audit_suppliers():
    # Retrieve connection parameters from environment variables or use defaults
    db_host = os.environ.get('DB_HOST', 'localhost')
    db_port = os.environ.get('DB_PORT', '5432')
    db_name = os.environ.get('DB_NAME', 'karoo_db') # Defaulting to karoo_db
    db_user = os.environ.get('DB_USER', 'postgres')
    db_password = os.environ.get('DB_PASSWORD', 'postgres')

    conn = None
    try:
        print("Connecting to the PostgreSQL database...")
        conn = psycopg2.connect(
            host=db_host,
            port=db_port,
            database=db_name,
            user=db_user,
            password=db_password
        )
        cur = conn.cursor()

        # Risk-Flagging Query
        print("Running risk-flagging query...")
        risk_query = """
            SELECT supplier_id 
            FROM v_supplier_health
            WHERE cert_status IN ('Expired', 'Expiring Soon', 'Unknown')
               OR orders_90d = 0
               OR latest_yield < (0.8 * rolling_avg_yield);
        """
        cur.execute(risk_query)
        at_risk_records = cur.fetchall()
        
        at_risk_ids = [record[0] for record in at_risk_records]

        if not at_risk_ids:
            print("No suppliers require review at this time.")
            return

        print(f"Found {len(at_risk_ids)} supplier(s) requiring review. Updating status...")

        # Parameterised UPDATE
        update_query = """
            UPDATE Suppliers 
            SET status = %s, last_audit = CURRENT_DATE 
            WHERE supplier_id = %s
        """
        # Create list of tuples for executemany
        update_data = [('Review', sid) for sid in at_risk_ids]
        
        cur.executemany(update_query, update_data)
        
        # Commit changes permanently
        conn.commit()
        print(f"Successfully updated {len(at_risk_ids)} supplier(s) to 'Review' status.")

    except Error as e:
        print(f"Database error occurred: {e}")
        if conn:
            print("Rolling back any partial changes.")
            conn.rollback()
    except Exception as e:
        print(f"An unexpected error occurred: {e}")
        if conn:
            print("Rolling back any partial changes.")
            conn.rollback()
    finally:
        if conn:
            cur.close()
            conn.close()
            print("Database connection closed.")

if __name__ == "__main__":
    audit_suppliers()
