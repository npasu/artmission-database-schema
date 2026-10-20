# 🎨 ArtMission — Relational Database Architecture

This repository contains the database schema design, entity-relationship architecture, and PL/pgSQL business logic for **ArtMission**, an artist commission web platform.

Developed as part of the **Database Systems** course at Chulalongkorn University.

---

## 📐 Entity-Relationship Diagram (ERD)

![ArtMission ERD](./docs/ERD_Arimission.jpg)

---

## 📌 Technical Highlights

- **3NF Relational Schema & Entity Inheritance:** Features an account-user-artist hierarchy with multi-level inheritance, dynamic sequences for custom primary keys, and custom ENUM types across 15+ relational tables.
- **Automated PL/pgSQL Triggers:**
  - `trg_review_validation_and_sync`: Automatically updates artist average review scores and prevents duplicate order reviews.
  - `trg_check_artwork_artist_match`: Enforces artwork ownership integrity before assigning orders.
- **Transaction-Safe Stored Procedures:**
  - `finish_order`: Handles multi-step order status updates and automatic financial transaction logging within a single transaction.
  - `create_artwork`: Atomically registers new artwork entries alongside initial image references.
- **Analytical Stored Functions:**
  - `get_top_aoty(target_year)`: Evaluates artist performance and revenue metrics for annual top-artist rankings.
  - `get_popular_style()`: Determines top-trending art styles based on artwork creation counts.
- **Performance Optimization:** Hash indexes on frequently queried foreign key fields (`Artwork.Category_id`, `Depicts.Style_id`).

---

## 📁 Repository Structure

```text
.
├── sql/
│   ├── 01_init_tables.sql              # Table definitions, ENUMs, constraints & sequences
│   └── 02_functions_and_triggers.sql   # Indexes, stored procedures, functions & triggers
├── docs/
│   ├── ArtMission_DB_Report.pdf        # Full database design report
│   └── ERD_Arimission.jpg              # ER diagram
└── README.md                           # Project documentation
