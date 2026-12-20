# Textile Supply Chain Flow & Warehouse Optimization (Project 02)

[![Analytical Stack](https://img.shields.io/badge/Stack-Excel%20%7C%20SQL%20%7C%20Power%20BI-1B365D.svg)](#analytical-architecture)
[![Domain](https://img.shields.io/badge/Industry-Textile%20Manufacturing%20%26%20Logistics-2C5282.svg)](#operational-context)
[![Study Period](https://img.shields.io/badge/Study%20Horizon-90%20Days%20(Q4%202026)-008080.svg)](#dataset-architecture)
[![Data Governance](https://img.shields.io/badge/Data%20Tag-Calibrated%20Simulated%20Data-4A5568.svg)](#data-integrity--governance)

**Author:** Md. Mahamudul Hasan  
**Practitioner Context:** Senior Executive — Textile Warehouse Operations (M.N Dyeing, Printing and Washing Mills Ltd.)  

---

## 1. Executive Summary

High-volume textile dyeing, printing, and washing facilities manage continuous material flows across inbound grey fabric receiving, quality control (QC) inspection, multi-zone storage, batching/production feeding, and outbound finished fabric dispatch. Inefficient rack slotting, inconsistent First-In, First-Out (FIFO) rotation, and reactive material picking create cascading bottlenecks that increase internal handling costs and disrupt dyeing machine schedules.

This repository presents a **90-day quantitative supply chain and warehouse optimization portfolio** combining a normalized 8-table Third Normal Form (3NF) dataset, SQL analytical views and window-function audits, formula-driven Excel optimization models, and a 7-page Power BI executive dashboard.

### Headline Modelled Improvements (Baseline vs. Optimized Scenario)

| Operational KPI | Unit | Baseline (90-Day Sim) | Optimized Target | Projected Gain |
| :--- | :---: | :---: | :---: | :---: |
| **Warehouse Space Utilization (Balanced)** | `%` | `77.79%` | `83.50%` | **+5.71 pts (+7.3%)** |
| **FIFO Rotation Compliance Rate** | `%` | `79.13%` | `96.50%` | **+17.37 pts (+22.0%)** |
| **Slow-Moving & Idle Inventory (>30 Days)** | `% of Rolls` | `18.40%` | `7.50%` | **-10.90 pts (-59.2%)** |
| **Mean Production Feeding Lead Time** | `Hours` | `1.68 hrs` | `0.95 hrs` | **-0.73 hrs (-43.5%)** |
| **On-Time Production Feeding SLA (≤2.0 hrs)** | `%` | `76.03%` | `95.00%` | **+18.97 pts (+24.9%)** |
| **Worker Material-Handling Productivity** | `kg / hr` | `452.40` | `528.00` | **+75.60 (+16.7%)** |
| **Dispatch Vehicle Turnaround Time** | `Hours` | `2.18 hrs` | `1.45 hrs` | **-0.73 hrs (-33.5%)** |
| **Average Warehouse Storage Density** | `kg / m²` | `271.10` | `305.00` | **+33.90 (+12.5%)** |
| **Internal Material Movement Efficiency** | `%` | `84.20%` | `94.80%` | **+10.60 pts (+12.6%)** |
| **Stock Movement Recording Accuracy** | `%` | `95.80%` | `99.40%` | **+3.60 pts (+3.8%)** |

---

## 2. Recommended GitHub Repository Structure

Organize the 15 portfolio deliverables into four logical directories so admissions committees and technical reviewers can navigate datasets, code, BI models, and executive reports effortlessly:

```text
textile-supply-chain-warehouse-optimization/
│
├── README.md
│
├── 01_datasets/
│   ├── 02_Fabric_Receiving_Dataset.xlsx
│   ├── 02_Fabric_Receiving_Dataset.csv
│   ├── 03_Warehouse_Inventory_Dataset.xlsx
│   ├── 04_Material_Issuance_Dataset.xlsx
│   ├── 05_Production_Orders_Dataset.xlsx
│   ├── 06_Warehouse_Location_Capacity_Dataset.xlsx
│   ├── 07_Material_Movement_Dataset.xlsx
│   └── 08_Dispatch_and_Labour_Dataset.xlsx
│
├── 02_excel_models/
│   ├── 09_Warehouse_Optimization_Analysis.xlsx
│   └── 12_KPI_Calculation_and_Validation.xlsx
│
├── 03_sql_and_powerbi/
│   ├── 10_SQL_Database_and_Queries.sql
│   ├── 11_Power_BI_Supply_Chain_Dashboard.pbix
│   └── 11_Power_BI_Supply_Chain_Dashboard_Blueprint.pdf
│
└── 04_reports_and_portfolio/
    ├── 01_Project_Overview_and_Methodology.pdf
    ├── 13_Material_Flow_and_Warehouse_Optimization_Report.pdf
    ├── 14_Baseline_vs_Optimized_Performance_Report.pdf
    └── 15_Professional_Project_Portfolio.pdf
```

---

## 3. Operational Context & Dataset Architecture

The analytical model is anchored in practitioner scale benchmarks from high-volume dyeing, printing, and washing operations (**50,000+ kg daily grey fabric receiving, ~500 MT standing inventory, 40,000–45,000 kg daily finished dispatch, 12 supervisors, and 35 material-handling workers**).

### Normalized 8-Table Schema (3NF)

1. **`fabric_receiving` (File 02):** 1,257 inbound vehicle receipts (`RCV-YYYYMMDD-####`), roll counts, gross/accepted/QC-hold weights, supplier codes, and bay unloading durations.
2. **`warehouse_inventory` (File 03):** 1,800 roll-level records (`ROL-2026-#####`) tracking fabric GSM, batch lots, bay locations, QC hold status, and inventory ageing buckets (`0–15d` to `60+d`).
3. **`material_issuance` (File 04):** 1,260 production issuance events (`ISS-2026-#####`) measuring request-to-issue lead times, 2.0-hour SLA compliance, and FIFO violation root causes.
4. **`production_orders` (File 05):** 540 batch requisitions (`ORD-YYYYMMDD-####`) across Dyeing, Printing, and Washing/Finishing units.
5. **`warehouse_locations` (File 06):** 17 storage bays (`LOC-A01` to `LOC-D01`) across Grey Storage, QC Quarantine, Batching Staging, Finished Store, and Dispatch Lanes.
6. **`material_movement` (File 07):** 2,400 internal transfer logs (`MOV-YYYYMMDD-####`) tracking distances, standard vs. actual transfer minutes, handling equipment, and barcode scan accuracy.
7. **`dispatch_records` (File 08 — Sheet 1):** 722 outbound vehicle dispatches (`DSP-YYYYMMDD-####`) capturing bay waiting queues, loading durations, and gate-to-gate turnaround times.
8. **`labour_records` (File 08 — Sheet 2):** 1,800 shift-level logs (`LAB-YYYYMMDD-####`) benchmarking 35 workers and 12 supervisors across Shift-A (Day) and Shift-B (Night).

---

## 4. Analytical Architecture & Quick-Start Guide

### A. SQL Database & Diagnostic Queries (`03_sql_and_powerbi/10_SQL_Database_and_Queries.sql`)
* **DDL & Constraints:** ANSI-SQL compatible schema (PostgreSQL 14+ / MySQL 8.0+ / SQL Server) with primary keys, foreign keys, `CHECK` constraints, and composite indexes.
* **KPI Summary View:** `vw_executive_kpi_summary` computes all 10 baseline KPIs in a single query.
* **Window-Function FIFO Audit:** Uses `MIN(receipt_date) OVER (...)` to detect sequence skips where newer fabric lots were issued ahead of older available stock.

### B. Excel Optimization & Audit Models (`02_excel_models/`)
* **`09_Warehouse_Optimization_Analysis.xlsx`:** Evaluates four interventions—*ABC Velocity Slotting*, *Batch-Locked FIFO Governance*, *2-Hour Pre-Shift Wave Picking*, and *Staggered Dispatch Dock Appointments*—using dynamic `SUMPRODUCT` travel-distance and scenario variance formulas.
* **`12_KPI_Calculation_and_Validation.xlsx`:** Cross-checks Excel KPI formulas against SQL outputs with zero variance and verifies 8 referential integrity rules.

### C. Power BI Executive Dashboard
* **7-Page Visual Architecture:** Covers *Executive Overview*, *Warehouse Space Utilization*, *FIFO & Inventory Ageing*, *Production Material Feeding*, *Material Movement Analysis*, *Dispatch & Operational Efficiency*, and *Optimization Recommendations*.
* **How to Refresh:** Open `11_Power_BI_Supply_Chain_Dashboard.pbix` in Power BI Desktop, link the Excel tables (`Files 02–08`) via **Get Data -> Excel Workbook**, and apply the DAX measures documented in `11_Power_BI_Supply_Chain_Dashboard_Blueprint.pdf`.

#### Dashboard Visual Previews
![Page 1 — Executive Overview](PowerBI_Page1_Executive_Overview.png)
![Page 3 — FIFO & Inventory Ageing](PowerBI_Page3_FIFO_and_Ageing.png)
![Page 7 — Optimization Recommendations](PowerBI_Page7_Optimization_Recommendations.png)

---

## 5. Competency Alignment (Erasmus Mundus M-FLEET)

1. **Supply Chain & Material Flow Management:** End-to-end multi-stage flow modelling from receiving docks to outbound export dispatch.
2. **Warehouse & Inventory Optimization:** Pareto ABC velocity slotting, storage density balancing, and FIFO batch governance.
3. **Operations Research & Process Improvement:** Wave-picking scheduling, dock appointment slotting, and travel-path minimization.
4. **Data Engineering & Business Intelligence:** 3NF relational database design, SQL window-function diagnostics, and star-schema DAX reporting.
5. **Evidence-Based Decision-Making:** Quantified baseline vs. optimized trade-off analysis grounded in physical bay and shift-labour constraints.

---

## 6. Data Integrity & Governance Disclosure

* **Workplace Context vs. Simulated Data:** Operational scale indicators (50,000+ kg/day receiving, ~500 MT stock, 40,000–45,000 kg/day dispatch, 12 supervisors, and 35 workers) reflect practitioner context from M.N Dyeing, Printing and Washing Mills Ltd.
* **Transparency Standard:** To protect proprietary company records, all 90-day transactional datasets and optimization gains are calibrated simulated data explicitly tagged `'Simulated'` in every table row and never presented as independently audited financial results.
