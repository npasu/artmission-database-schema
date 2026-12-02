# ArtMission — Relational Database Architecture

This repository contains the relational database schema, entity-relationship model, and PL/pgSQL business logic for **ArtMission**, an artist commission management platform. 

Developed for the Database Systems course (Department of Computer Engineering, Chulalongkorn University).

---

## Entity-Relationship Diagram (ERD)

![ArtMission Entity-Relationship Diagram](./docs/ERD_Arimission.jpg)

---

## Architectural & Technical Highlights

- **Normalized Schema & Entity Inheritance:** Designed a Third Normal Form (3NF) schema across 15+ PostgreSQL tables, implementing multi-level entity inheritance (`Account` / `User` / `Artist`), custom `ENUM` types, composite keys, and sequence-based primary key generation.
- **Data Integrity & Automated Triggers:**
  - `trg_review_validation_and_sync`: Enforces single-review constraints per completed order and dynamically recalculates artist average ratings upon submission.
  - `trg_check_artwork_artist_match`: Validates pre-order artwork ownership integrity to prevent unauthorized commission assignments.
- **Transactional Stored Procedures:**
  - `finish_order`: Executes atomic, multi-step order settlements, updating commission states and logging financial transactions within a single database transaction.
  - `create_artwork`: Atomically registers new artwork records alongside initial asset references.
- **Analytical Functions:**
  - `get_top_aoty(target_year)`: Aggregates artist performance and revenue metrics to determine annual top-performing artists.
  - `get_popular_style()`: Evaluates artwork creation volume to identify trending art styles.
- **Query Optimization:** Implemented hash indexes on high-frequency foreign key columns (`Artwork.Category_id`, `Depicts.Style_id`) to accelerate equality-based join operations.

---

## Repository Structure

```text
.
├── sql/
│   ├── 01_init_tables.sql              # DDL scripts: table definitions, ENUMs, constraints, and sequences
│   └── 02_functions_and_triggers.sql   # Indexing, stored procedures, analytical functions, and triggers
├── docs/
│   ├── ArtMission_DB_Report.pdf        # Comprehensive database design and normalization report
│   └── ERD_Arimission.jpg              # Entity-Relationship Diagram
└── README.md                           # Project documentation
