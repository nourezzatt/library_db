# University Library Management System (SQL)

## Project Overview
This project implements a comprehensive relational database for a University Library Management System. It handles core library operations including book inventory, member registrations, staff management, loan tracking, and fine processing.

## Key Features
- **Relational Schema**: Normalized database design with 8 tables (Author, Book, BookAuthor, Copy, Member, Staff, Loan, Fine).
- **Data Integrity**: Implementation of Primary Keys, Foreign Keys with `ON DELETE CASCADE`, and `CHECK` constraints for data validation.
- **Complex Queries**: Demonstrates proficiency in:
    - Multi-table Joins (up to 4 tables).
    - Set Operations (`UNION`, `NOT IN`).
    - Aggregations and Grouping (`GROUP BY`, `HAVING`, `SUM`, `AVG`).
    - Data Filtering and Sorting.

## Database Schema
The system uses a normalized structure to avoid redundancy:
- **Books & Authors**: Handles many-to-many relationships between books and authors.
- **Inventory Tracking**: Tracks individual physical copies of books and their status (Available, Loaned, etc.).
- **Transactions**: Manages the borrowing process, including due dates and return tracking.
- **Financials**: Automates fine calculation and payment status tracking.

## How to Use
1. Run the `library_db_setup.sql` script in your SQL environment (MySQL/MariaDB recommended).
2. The script will create the database, define the schema, and populate it with sample data.
3. You can then execute the included sample queries to see the system in action.

## Author
**Nour Ezzat**
*BSc in Business and Computing Student*
