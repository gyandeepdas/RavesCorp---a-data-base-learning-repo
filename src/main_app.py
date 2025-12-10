import pymysql
import sys
import os
from getpass import getpass
from datetime import date
from time import sleep
from tabulate import tabulate

# Configuration
DB_HOST = 'localhost'
DB_NAME = 'reveriscorp_db'

# ==========================================
# SYSTEM UTILITIES
# ==========================================

def clear_screen():
    """Clears terminal screen for a clean view."""
    os.system('cls' if os.name == 'nt' else 'clear')

def print_header(title):
    """Prints a standardized, professional header."""
    clear_screen()
    print("=" * 60)
    print(f"REVERISCORP DATABASE MANAGEMENT SYSTEM")
    print(f"MODULE: {title.upper()}")
    print("=" * 60)
    print("")

def pause():
    """Keeps the output visible until user is ready."""
    print("\n" + "-" * 60)
    input("Press [ENTER] to return to the main menu...")

def get_db_connection(username, password):
    try:
        connection = pymysql.connect(
            host=DB_HOST,
            user=username,
            password=password,
            database=DB_NAME,
            cursorclass=pymysql.cursors.DictCursor,
            autocommit=True 
        )
        return connection
    except pymysql.Error as e:
        print(f"[SYSTEM ERROR] Database connection failed: {e}")
        return None

# ==========================================
# CONTEXTUAL HELPERS (The "Smart" Input System)
# ==========================================

def select_from_table(connection, table_name, id_col, display_cols, prompt_msg):
    """
    Generic helper to list options from a table and force the user to pick a valid ID.
    Prevents typos and invalid foreign keys.
    """
    cols_sql = ", ".join(display_cols)
    sql = f"SELECT {id_col}, {cols_sql} FROM {table_name}"
    
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
    
    if not results:
        print(f"[INFO] No records found in {table_name}.")
        return None

    print(f"Available options for {table_name.replace('_', ' ').title()}:")
    # Create a simplified view for selection
    print(tabulate(results, headers="keys", tablefmt="simple"))
    print("-" * 30)
    
    while True:
        try:
            selection = input(f"{prompt_msg} (Enter {id_col}): ").strip()
            # Validate if input exists in the retrieved IDs
            valid_ids = [str(row[id_col]) for row in results]
            
            if selection in valid_ids:
                return selection
            else:
                print(f"[INVALID] Please enter a valid {id_col} from the list above.")
        except ValueError:
            print("[INVALID] Input must be a number.")

# ==========================================
# 3.1 RETRIEVAL OPERATIONS
# ==========================================

def view_small_laundering_ops(connection):
    print_header("Low Value Laundering Audit")
    sql = """
        SELECT fb.business_name, t.amount, t.transaction_date, t.transaction_source
        FROM transaction t
        JOIN front_business fb ON t.bus_id = fb.business_id
        WHERE t.transaction_type = 'Dirty' AND t.amount < 100000
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
        
        if results:
            # Format currency
            for row in results:
                row['amount'] = f"{row['amount']:,.2f}"
            print(tabulate(results, headers="keys", tablefmt="grid"))
        else:
            print("[INFO] No transactions found matching criteria.")
    pause()

def view_crew_roster(connection):
    print_header("Crew Roster Lookup")
    
    # CONTEXTUAL INPUT: Show crews first
    crew_id = select_from_table(
        connection, 
        table_name='crew', 
        id_col='captain_id', 
        display_cols=['crew_name'], 
        prompt_msg="Select Crew ID to view roster"
    )
    
    if not crew_id: 
        pause()
        return

    sql = """
        SELECT m.ssn, m.rank_title, m.nickname, m.f_name, m.l_name, m.mem_status
        FROM member m
        WHERE m.cap_id = %s
    """
    with connection.cursor() as cursor:
        cursor.execute(sql, (crew_id,))
        results = cursor.fetchall()
        if results:
            print(f"\n[ ROSTER DETAILS ]")
            print(tabulate(results, headers="keys", tablefmt="grid"))
        else:
            print("[INFO] No members assigned to this crew.")
    pause()

def calculate_monthly_kickbacks(connection):
    print_header("Financial Aggregate Report")
    # Using the dates from our populate script (Oct-Nov 2025)
    sql = """
        SELECT SUM(kick_up_amount) as total_kickup
        FROM earnings_record
        WHERE date BETWEEN '2025-10-01' AND '2025-11-30'
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        result = cursor.fetchone()
        total = result['total_kickup'] if result['total_kickup'] else 0
        
        print("Aggregated Kick-Up Amounts (Oct 2025 - Nov 2025):")
        print("=" * 40)
        print(f"TOTAL: INR {total:,.2f}")
        print("=" * 40)
    pause()

def find_incarcerated_members(connection):
    print_header("Incarcerated Personnel")
    sql = "SELECT ssn, rank_title, f_name, l_name, nickname FROM member WHERE mem_status = 'Incarcerated'"
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
        if results:
            print(tabulate(results, headers="keys", tablefmt="grid"))
        else:
            print("[INFO] No active members are currently incarcerated.")
    pause()

# ==========================================
# 3.2 ANALYSIS REPORTS
# ==========================================

def report_profitable_rackets(connection):
    print_header("Analysis: Profitability by Crew")
    # FIX: Added aliases (AS 'Name') to SQL so the dictionary keys match the desired output
    sql = """
        SELECT 
            c.crew_name AS 'Crew Name', 
            o.operation_type AS 'Racket Type', 
            SUM(e.amount_collected) as 'Total Earnings'
        FROM earnings_record e
        JOIN operation o ON e.op_id = o.operation_id
        JOIN crew c ON o.t_name IN (
            SELECT territory_name FROM territory WHERE capt_id = c.captain_id
        ) OR e.mem_id IN (
            SELECT ssn FROM member WHERE cap_id = c.captain_id
        )
        GROUP BY c.crew_name, o.operation_type
        ORDER BY 'Total Earnings' DESC
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
        
        if not results:
            print("[INFO] No earnings recorded yet.")
            pause()
            return

        # Format Currency in Python
        for row in results:
            # Note: We access the dict using the NEW aliases we just defined in SQL
            if row['Total Earnings']:
                row['Total Earnings'] = f"{row['Total Earnings']:,.2f}"
            else:
                row['Total Earnings'] = "0.00"

        # FIX: Use headers="keys" now that our SQL columns are named correctly
        print(tabulate(results, headers="keys", tablefmt="grid"))
    pause()

def report_rival_activity(connection):
    print_header("Analysis: Territory Threat Assessment")
    sql = """
        SELECT t.territory_name, c.crew_name, t.rival_presence_level, t.location
        FROM territory t
        JOIN crew c ON t.capt_id = c.captain_id
        WHERE t.rival_presence_level IN ('Medium', 'High')
        ORDER BY t.rival_presence_level DESC
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
        if results:
            print(tabulate(results, headers="keys", tablefmt="grid"))
        else:
            print("[INFO] Security levels nominal. No high-level threats.")
    pause()

def report_captain_leaderboard(connection):
    print_header("Analysis: Captain Performance Leaderboard")
    sql = """
        SELECT m.f_name, m.l_name, c.crew_name, SUM(e.amount_collected) as total_revenue
        FROM earnings_record e
        JOIN member m_soldier ON e.mem_id = m_soldier.ssn
        JOIN crew c ON m_soldier.cap_id = c.captain_id
        JOIN member m ON c.mssn = m.ssn
        GROUP BY c.captain_id, m.f_name, m.l_name, c.crew_name
        ORDER BY total_revenue DESC
    """
    with connection.cursor() as cursor:
        cursor.execute(sql)
        results = cursor.fetchall()
        
        # Add Rank Column dynamically
        ranked_results = []
        for idx, row in enumerate(results, 1):
            row['rank'] = idx
            row['total_revenue'] = f"{row['total_revenue']:,.2f}"
            ranked_results.append(row)

        # Reorder for display
        display_order = [{'rank': r['rank'], 'Name': f"{r['f_name']} {r['l_name']}", 'Crew': r['crew_name'], 'Revenue': r['total_revenue']} for r in ranked_results]
        
        print(tabulate(display_order, headers="keys", tablefmt="grid"))
    pause()

# ==========================================
# 3.3 MODIFICATION OPERATIONS
# ==========================================

def add_new_operation(connection):
    print_header("Launch New Operation")
    
    # CONTEXTUAL INPUT: Territory
    print("Select Target Territory:")
    t_name = select_from_table(
        connection,
        table_name='territory',
        id_col='territory_name',
        display_cols=['rival_presence_level'],
        prompt_msg="Enter Territory Name"
    )
    if not t_name: return

    print("\nOperation Details:")
    op_type = input("Operation Type (Extortion/Gambling/Heist): ").strip()
    desc = input("Target Description: ").strip()
    try:
        val = float(input("Projected Monetary Value: "))
    except ValueError:
        print("[ERROR] Invalid number format.")
        pause()
        return
    
    status = "Planned"
    
    sql = """
        INSERT INTO operation (operation_type, o_status, target_desc, projected_monetary_value, t_name) 
        VALUES (%s, %s, %s, %s, %s)
    """
    try:
        with connection.cursor() as cursor:
            cursor.execute(sql, (op_type, status, desc, val, t_name))
            print("\n[SUCCESS] Operation successfully initiated and logged.")
    except pymysql.Error as e:
        print(f"[ERROR] Operation creation failed: {e}")
    pause()

def update_member_status(connection):
    print_header("Update Member Status")
    
    # CONTEXTUAL INPUT: Member
    target_ssn = select_from_table(
        connection,
        table_name='member',
        id_col='ssn',
        display_cols=['f_name', 'nickname', 'mem_status'],
        prompt_msg="Select Member SSN to update"
    )
    if not target_ssn: return

    print("\nSelect New Status:")
    print("1. Active")
    print("2. Incarcerated")
    print("3. Deceased")
    
    choice = input("Enter choice (1-3): ").strip()
    status_map = {'1': 'Active', '2': 'Incarcerated', '3': 'Deceased'}
    new_status = status_map.get(choice)
    
    if not new_status:
        print("[ERROR] Invalid selection.")
        pause()
        return
    
    sql = "UPDATE member SET mem_status = %s WHERE ssn = %s"
    try:
        with connection.cursor() as cursor:
            cursor.execute(sql, (new_status, target_ssn))
            print(f"\n[SUCCESS] Member {target_ssn} status changed to {new_status}.")
    except pymysql.Error as e:
        print(f"[ERROR] Update failed: {e}")
    pause()

def delete_member(connection):
    print_header("Remove Personnel (Delete Record)")
    
    # CONTEXTUAL INPUT: Member
    target_ssn = select_from_table(
        connection,
        table_name='member',
        id_col='ssn',
        display_cols=['f_name', 'nickname', 'rank_title'],
        prompt_msg="Select Member SSN to remove"
    )
    if not target_ssn: return

    confirm = input(f"\n[WARNING] Are you sure you want to DELETE Member {target_ssn}? (YES/NO): ")
    
    if confirm.strip().upper() == 'YES':
        sql = "DELETE FROM member WHERE ssn = %s"
        try:
            with connection.cursor() as cursor:
                cursor.execute(sql, (target_ssn,))
                print(f"\n[SUCCESS] Member {target_ssn} has been permanently removed.")
        except pymysql.Error as e:
            print(f"[ERROR] Deletion failed: {e}")
    else:
        print("\n[INFO] Action cancelled.")
    pause()

# ==========================================
# MAIN INTERFACE LOOP
# ==========================================

def main_menu(connection):
    while True:
        print_header("Main Menu")
        print("Retrieval Operations (Read)")
        print("1 - View Small Laundering Ops (< 100k)")
        print("2 - View Crew Roster")
        print("3 - View Monthly Kick-Up Report")
        print("4 - View Incarcerated Members")
        
        print("\nAnalysis Reports (Join/Aggregate)")
        print("5 - Profitable Rackets by Crew")
        print("6 - Rival Threat Assessment")
        print("7 - Captain Performance Leaderboard")
        
        print("\nData Modification (Write)")
        print("8 - Launch New Operation (Insert)")
        print("9 - Update Member Status (Update)")
        print("10 - Remove Personnel (Delete)")
        
        print("\nSystem")
        print("Q - Exit System")
        print("-" * 60)
        
        choice = input("Select Option: ").strip().lower()
        
        if choice == '1': view_small_laundering_ops(connection)
        elif choice == '2': view_crew_roster(connection)
        elif choice == '3': calculate_monthly_kickbacks(connection)
        elif choice == '4': find_incarcerated_members(connection)
        elif choice == '5': report_profitable_rackets(connection)
        elif choice == '6': report_rival_activity(connection)
        elif choice == '7': report_captain_leaderboard(connection)
        elif choice == '8': add_new_operation(connection)
        elif choice == '9': update_member_status(connection)
        elif choice == '10': delete_member(connection)
        elif choice == 'q':
            print("\nTerminating connection...")
            connection.close()
            break
        else:
            print("\n[INVALID] Unknown command.")
            sleep(1)

if __name__ == "__main__":
    clear_screen()
    print("="*60)
    print("REVERISCORP LOGIN")
    print("="*60)
    user = input("Username: ").strip() or 'root'
    pwd = getpass("Password: ")
    
    conn = get_db_connection(user, pwd)
    if conn:
        main_menu(conn)
