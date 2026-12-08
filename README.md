# Riverbend Pet Clinic – Database Project

An academic group project for MSBA 230 at the University of the Pacific.

## Overview

This project focuses on designing and implementing a relational database for Riverbend Pet Clinic, a hypothetical veterinary clinic operating across multiple locations.

The database is designed to manage clinic operations, including clients, pets, veterinarians, appointments, invoices, and payments.

## Technologies

- Microsoft SQL Server
- T-SQL
- SQL Server Management Studio (SSMS)

## Project Structure

```text
riverbend-pet-clinic/
├── .gitignore
├── README.md
├── MSBA230_Project_RiverbendPetClinic.pdf
└── src/
    ├── 01_CreateTables.sql
    ├── 02_SampleData.sql
    ├── 03_Queries.sql
    └── 04_ScriptsProceduresFunctions.sql
```

## Contents

- **01_CreateTables.sql** – Creates the database and its 17 tables, with relationships and constraints.
- **02_SampleData.sql** – Inserts sample records into the database.
- **03_Queries.sql** – Contains SQL queries for retrieving and analyzing database information.
- **04_ScriptsProceduresFunctions.sql** – Contains additional SQL scripts, stored procedures, and user-defined functions, with test runs.
- **MSBA230_Project_RiverbendPetClinic.pdf** – Project documentation.

## Getting Started

### Requirements

- SQL Server and SQL Server Management Studio (SSMS)
- Git

### Clone the repository

```bash
git clone <your-repo-url>
cd riverbend-pet-clinic
```

### Run the scripts

1. Open SSMS and connect to your SQL Server instance.
2. Open each file in the `src/` folder and run it with **Execute** (F5), **in this order**:
   1. `01_CreateTables.sql`
   2. `02_SampleData.sql`
   3. `03_Queries.sql`
   4. `04_ScriptsProceduresFunctions.sql`

> `01_CreateTables.sql` drops and recreates the `RiverBend` database, so run it on an empty or throwaway database.

## Notes

Appointment dates in `02_SampleData.sql` are generated relative to the day the script is run, so results will differ depending on when you run it.

## Project Status

Initial database implementation and SQL scripts.

---

*Developed as part of MSBA 230 – University of the Pacific.*