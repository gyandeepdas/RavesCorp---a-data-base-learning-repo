# ReverisCorp Database Management System

A **Relational Database Management System (RDBMS)** for **ReverisCorp**, a fictional front for a Mumbai-based crime syndicate known as *The Bhandarkar Family*. The system enables management of members, crews, illegal operations, and financial laundering through a Python-based Command Line Interface (CLI).

---

## Table of Contents

- [Prerequisites](#prerequisites)
- [Installation & Setup](#installation--setup)
- [Running the Application](#running-the-application)
- [Application Features](#application-features)
  - [Retrieval Operations](#retrieval-operations)
  - [Analysis Reports](#analysis-reports)
  - [Data Modification](#data-modification)
  - [System Commands](#system-commands)

---

## Prerequisites

Ensure the following software is installed before running the application:

- **MySQL Server** (running locally on port 3306)
- **Python 3.x**

### Required Python Libraries

```bash
pip install pymysql tabulate
```

**Libraries used:**
- `pymysql` — MySQL database connectivity
- `tabulate` — Formatted table display in CLI

---

## Installation & Setup

### Step 1: Database Initialization

Initialize the MySQL database before starting the Python application.

1. Open **MySQL Workbench** or any SQL client
2. **Execute `schema.sql`**
   - Creates the `reveriscorp_db` database
   - Sets up all required tables (Members, Crews, Operations, etc.) with appropriate constraints
3. **Execute `populate.sql`**
   - Clears any existing data
   - Inserts realistic sample data (e.g., B-Company, Kala Naag) for testing all queries

---

## Running the Application

1. Navigate to the project folder:
   ```bash
   cd /path/to/project
   ```

2. Run the application:
   ```bash
   python main_app.py
   ```

3. Enter your **MySQL credentials** when prompted:
   - Username (default: `root`)
   - Password

---

## Application Features

The application provides **10 main operations** grouped into three modules:

### Retrieval Operations

#### 1. View Small Laundering Ops (< ₹100k)

Retrieves all *Dirty Money* transactions under **₹1,00,000**.

**Displays:**
- Front business used
- Transaction date
- Laundering source

---

#### 2. View Crew Roster

Interactive crew member lookup.

**Features:**
- Prompts user to select a crew
- Displays all members with:
  - Name
  - Rank
  - Alias
  - Status

---

#### 3. View Monthly Kick-Up Report

Calculates total "kick-up" (money paid to the boss) from all operations.

**Time Period:** October 1, 2025 → November 30, 2025

---

#### 4. View Incarcerated Members

Lists all members with status: **Incarcerated**

---

### Analysis Reports

#### 5. Profitable Rackets by Crew

Performs join across **Earnings**, **Operations**, and **Crews** tables.

**Output:**
- Aggregated revenue by racket type
- Highest earning racket per crew

---

#### 6. Rival Threat Assessment

Joins **Territory** and **Crew** tables.

**Identifies:**
- Territories with **Medium** or **High** rival presence
- The crew responsible for defending each location

---

#### 7. Captain Performance Leaderboard

Ranks Captains by total revenue collected from subordinates.

**Displays:**
- Captain Name
- Crew Name
- Total Revenue (descending order)

---

### Data Modification

#### 8. Launch New Operation (Insert)

Interactive operation creation workflow.

**Steps:**
1. Select target **Territory**
2. Enter:
   - Operation Type
   - Description
   - Projected Value
3. Inserts new record into `OPERATION` table

---

#### 9. Update Member Status (Update)

Update member status using **SSN**.

**Available statuses:**
- Active
- Incarcerated
- Deceased

---

#### 10. Remove Personnel (Delete)

Permanently delete a member's record.

**Note:** Triggers cascading actions based on schema constraints

---

### System Commands

#### Q. Exit System

Safely closes the database connection and exits the application.

---

## Note

This is a fictional database system created for educational purposes. All names, organizations, and scenarios are entirely fictitious.

---


**Last Updated:** November 22, 2025
