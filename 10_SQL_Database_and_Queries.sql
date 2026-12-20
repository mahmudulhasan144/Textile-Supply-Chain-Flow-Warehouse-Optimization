-- ============================================================================
-- PROJECT 02: TEXTILE SUPPLY CHAIN FLOW & WAREHOUSE OPTIMIZATION
-- File 10: Relational SQL Schema, Integrity Constraints, KPI Views & Queries
-- Document ID: P2-F10 | Author: Md. Mahamudul Hasan | December 2026
-- Compatibility: PostgreSQL 14+ / MySQL 8.0+ / MS SQL Server (ANSI SQL)
-- Data Integrity Note: All transactional records tagged 'Simulated' per Section 8.1
-- ============================================================================

-- ----------------------------------------------------------------------------
-- SECTION 1: NORMALIZED 3NF RELATIONAL SCHEMA (DDL)
-- ----------------------------------------------------------------------------

CREATE TABLE warehouse_locations (
    location_id               VARCHAR(20) PRIMARY KEY,
    zone                      VARCHAR(60) NOT NULL,
    rack_type                 VARCHAR(50) NOT NULL,
    usable_area_sqm           DECIMAL(10,2) NOT NULL CHECK (usable_area_sqm > 0),
    max_capacity_kg           DECIMAL(12,2) NOT NULL CHECK (max_capacity_kg > 0),
    occupied_kg               DECIMAL(12,2) NOT NULL CHECK (occupied_kg >= 0),
    primary_fabric_assignment VARCHAR(100),
    utilization_pct           DECIMAL(5,2),
    storage_density_kg_sqm    DECIMAL(8,2),
    congestion_flag           VARCHAR(40),
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated'
);

CREATE TABLE fabric_receiving (
    receipt_id                VARCHAR(25) PRIMARY KEY,
    receipt_date              DATE NOT NULL,
    receipt_timestamp         TIMESTAMP NOT NULL,
    day_number                INT NOT NULL CHECK (day_number BETWEEN 1 AND 90),
    supplier_id               VARCHAR(15) NOT NULL,
    supplier_name             VARCHAR(100) NOT NULL,
    challan_no                VARCHAR(30) NOT NULL,
    vehicle_no                VARCHAR(30) NOT NULL,
    receiving_bay             VARCHAR(15) NOT NULL,
    fabric_category           VARCHAR(40) NOT NULL,
    fabric_type               VARCHAR(80) NOT NULL,
    roll_count                INT NOT NULL CHECK (roll_count > 0),
    received_qty_kg           DECIMAL(12,2) NOT NULL CHECK (received_qty_kg > 0),
    accepted_qty_kg           DECIMAL(12,2) NOT NULL CHECK (accepted_qty_kg >= 0),
    hold_rejected_qty_kg      DECIMAL(12,2) NOT NULL CHECK (hold_rejected_qty_kg >= 0),
    qc_inspection_status      VARCHAR(30) NOT NULL,
    unloading_duration_min    INT NOT NULL,
    verified_by               VARCHAR(15) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated'
);

CREATE TABLE warehouse_inventory (
    roll_id                   VARCHAR(25) PRIMARY KEY,
    receipt_id                VARCHAR(25) NOT NULL,
    receipt_date              DATE NOT NULL,
    fabric_type               VARCHAR(80) NOT NULL,
    batch_lot_no              VARCHAR(30) NOT NULL,
    weight_kg                 DECIMAL(10,2) NOT NULL CHECK (weight_kg > 0),
    location_id               VARCHAR(20) NOT NULL,
    qc_status                 VARCHAR(25) NOT NULL,
    inventory_status          VARCHAR(30) NOT NULL,
    ageing_days               INT NOT NULL CHECK (ageing_days >= 0),
    ageing_category           VARCHAR(35) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated',
    CONSTRAINT fk_inv_receipt  FOREIGN KEY (receipt_id)  REFERENCES fabric_receiving(receipt_id),
    CONSTRAINT fk_inv_location FOREIGN KEY (location_id) REFERENCES warehouse_locations(location_id)
);

CREATE TABLE production_orders (
    order_id                  VARCHAR(25) PRIMARY KEY,
    order_date                DATE NOT NULL,
    day_number                INT NOT NULL CHECK (day_number BETWEEN 1 AND 90),
    production_unit           VARCHAR(60) NOT NULL,
    fabric_type               VARCHAR(80) NOT NULL,
    shade_batch               VARCHAR(40) NOT NULL,
    required_qty_kg           DECIMAL(12,2) NOT NULL CHECK (required_qty_kg > 0),
    requisition_timestamp     TIMESTAMP NOT NULL,
    deadline_timestamp        TIMESTAMP NOT NULL,
    priority_level            VARCHAR(25) NOT NULL,
    order_status              VARCHAR(25) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated'
);

CREATE TABLE material_issuance (
    issue_id                  VARCHAR(25) PRIMARY KEY,
    roll_id                   VARCHAR(25) NOT NULL,
    order_id                  VARCHAR(25) NOT NULL,
    production_unit           VARCHAR(60) NOT NULL,
    fabric_type               VARCHAR(80) NOT NULL,
    issued_qty_kg             DECIMAL(10,2) NOT NULL CHECK (issued_qty_kg > 0),
    receipt_date              DATE NOT NULL,
    request_timestamp         TIMESTAMP NOT NULL,
    issue_timestamp           TIMESTAMP NOT NULL,
    lead_time_min             INT NOT NULL,
    lead_time_hours           DECIMAL(6,2) NOT NULL,
    on_time_sla_met           VARCHAR(5) NOT NULL CHECK (on_time_sla_met IN ('Yes', 'No')),
    fifo_compliant            VARCHAR(5) NOT NULL CHECK (fifo_compliant IN ('Yes', 'No')),
    fifo_exception_reason     VARCHAR(80),
    approved_by               VARCHAR(15) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated',
    CONSTRAINT fk_iss_roll     FOREIGN KEY (roll_id)  REFERENCES warehouse_inventory(roll_id),
    CONSTRAINT fk_iss_order    FOREIGN KEY (order_id) REFERENCES production_orders(order_id)
);

CREATE TABLE material_movement (
    movement_id               VARCHAR(25) PRIMARY KEY,
    movement_date             DATE NOT NULL,
    day_number                INT NOT NULL CHECK (day_number BETWEEN 1 AND 90),
    roll_id                   VARCHAR(25) NOT NULL,
    movement_type             VARCHAR(60) NOT NULL,
    source_location           VARCHAR(40) NOT NULL,
    destination_location      VARCHAR(40) NOT NULL,
    travel_distance_m         DECIMAL(8,2) NOT NULL,
    equipment_used            VARCHAR(45) NOT NULL,
    start_timestamp           TIMESTAMP NOT NULL,
    end_timestamp             TIMESTAMP NOT NULL,
    standard_time_min         DECIMAL(6,2) NOT NULL,
    actual_time_min           DECIMAL(6,2) NOT NULL,
    movement_efficiency_pct   DECIMAL(6,2) NOT NULL,
    recording_accuracy_status VARCHAR(45) NOT NULL,
    handled_by_worker         VARCHAR(15) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated',
    CONSTRAINT fk_mov_roll     FOREIGN KEY (roll_id) REFERENCES warehouse_inventory(roll_id)
);

CREATE TABLE dispatch_records (
    dispatch_id               VARCHAR(25) PRIMARY KEY,
    dispatch_date             DATE NOT NULL,
    day_number                INT NOT NULL CHECK (day_number BETWEEN 1 AND 90),
    vehicle_no                VARCHAR(30) NOT NULL,
    dispatch_bay              VARCHAR(15) NOT NULL,
    customer_buyer            VARCHAR(80) NOT NULL,
    finished_fabric_type      VARCHAR(80) NOT NULL,
    dispatched_rolls          INT NOT NULL CHECK (dispatched_rolls > 0),
    dispatched_qty_kg         DECIMAL(12,2) NOT NULL CHECK (dispatched_qty_kg > 0),
    vehicle_arrival_time      TIMESTAMP NOT NULL,
    loading_start_time        TIMESTAMP NOT NULL,
    loading_end_time          TIMESTAMP NOT NULL,
    vehicle_departure_time    TIMESTAMP NOT NULL,
    bay_waiting_min           INT NOT NULL,
    loading_duration_min      INT NOT NULL,
    turnaround_hours          DECIMAL(6,2) NOT NULL,
    order_fulfilment_pct      DECIMAL(5,2) NOT NULL,
    dispatch_accuracy_status  VARCHAR(50) NOT NULL,
    verified_by               VARCHAR(15) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated'
);

CREATE TABLE labour_records (
    log_id                    VARCHAR(25) PRIMARY KEY,
    work_date                 DATE NOT NULL,
    day_number                INT NOT NULL CHECK (day_number BETWEEN 1 AND 90),
    shift                     VARCHAR(30) NOT NULL,
    staff_id                  VARCHAR(15) NOT NULL,
    role                      VARCHAR(35) NOT NULL,
    primary_activity          VARCHAR(50) NOT NULL,
    working_hours             DECIMAL(5,2) NOT NULL CHECK (working_hours > 0),
    handled_qty_kg            DECIMAL(12,2) NOT NULL CHECK (handled_qty_kg >= 0),
    productivity_kg_per_hr    DECIMAL(8,2) NOT NULL,
    data_classification       VARCHAR(20) NOT NULL DEFAULT 'Simulated'
);

-- Performance Indexes for Power BI & Analytical Queries
CREATE INDEX idx_rcv_date      ON fabric_receiving(receipt_date);
CREATE INDEX idx_inv_fabric    ON warehouse_inventory(fabric_type, inventory_status);
CREATE INDEX idx_iss_order     ON material_issuance(order_id, fifo_compliant);
CREATE INDEX idx_mov_date      ON material_movement(movement_date, movement_type);
CREATE INDEX idx_dsp_date      ON dispatch_records(dispatch_date, dispatch_bay);
CREATE INDEX idx_lab_shift     ON labour_records(work_date, shift, role);

-- ----------------------------------------------------------------------------
-- SECTION 2: EXECUTIVE KPI SUMMARY VIEW (ALL 10 PROJECT KPIs)
-- ----------------------------------------------------------------------------

CREATE VIEW vw_executive_kpi_summary AS
SELECT
    -- KPI 01: Warehouse Space Utilization (%)
    ROUND((SELECT SUM(occupied_kg) / NULLIF(SUM(max_capacity_kg), 0) * 100 FROM warehouse_locations), 2) AS warehouse_utilization_pct,
    -- KPI 02: FIFO Compliance Rate (%)
    ROUND((SELECT COUNT(*) FILTER (WHERE fifo_compliant = 'Yes') * 100.0 / NULLIF(COUNT(*), 0) FROM material_issuance), 2) AS fifo_compliance_pct,
    -- KPI 03: Mean Active Inventory Ageing (Days)
    ROUND((SELECT AVG(ageing_days) FROM warehouse_inventory WHERE inventory_status <> 'Issued'), 2) AS avg_active_inventory_age_days,
    -- KPI 04: Mean Material Feeding Lead Time (Hours)
    ROUND((SELECT AVG(lead_time_hours) FROM material_issuance), 2) AS mean_feeding_lead_time_hrs,
    -- KPI 05: On-Time Production Feeding SLA Efficiency (%)
    ROUND((SELECT COUNT(*) FILTER (WHERE on_time_sla_met = 'Yes') * 100.0 / NULLIF(COUNT(*), 0) FROM material_issuance), 2) AS on_time_feeding_sla_pct,
    -- KPI 06: Worker Material Handling Productivity (kg/hr)
    ROUND((SELECT SUM(handled_qty_kg) / NULLIF(SUM(working_hours), 0) FROM labour_records WHERE role = 'Material Handling Worker'), 2) AS worker_productivity_kg_hr,
    -- KPI 07: Dispatch Vehicle Turnaround Time (Hours)
    ROUND((SELECT AVG(turnaround_hours) FROM dispatch_records), 2) AS mean_dispatch_turnaround_hrs,
    -- KPI 08: Average Storage Density (kg/sqm)
    ROUND((SELECT SUM(occupied_kg) / NULLIF(SUM(usable_area_sqm), 0) FROM warehouse_locations), 2) AS avg_storage_density_kg_sqm,
    -- KPI 09: Internal Material Movement Efficiency (%)
    ROUND((SELECT SUM(standard_time_min) / NULLIF(SUM(actual_time_min), 0) * 100 FROM material_movement), 2) AS movement_efficiency_pct,
    -- KPI 10: Stock Movement Recording Accuracy (%)
    ROUND((SELECT COUNT(*) FILTER (WHERE recording_accuracy_status = 'Accurate') * 100.0 / NULLIF(COUNT(*), 0) FROM material_movement), 2) AS stock_movement_accuracy_pct;

-- ----------------------------------------------------------------------------
-- SECTION 3: DIAGNOSTIC & ROOT-CAUSE ANALYTICAL QUERIES (RQ1 - RQ7)
-- ----------------------------------------------------------------------------

-- Q1 (RQ1): Zone-Level Space Utilization, Density & Congestion Diagnostics
SELECT
    zone,
    COUNT(location_id) AS bay_count,
    SUM(usable_area_sqm) AS total_area_sqm,
    SUM(max_capacity_kg) AS total_capacity_kg,
    SUM(occupied_kg) AS total_occupied_kg,
    ROUND(SUM(occupied_kg) / SUM(max_capacity_kg) * 100, 2) AS utilization_pct,
    ROUND(SUM(occupied_kg) / SUM(usable_area_sqm), 2) AS density_kg_sqm,
    STRING_AGG(DISTINCT congestion_flag, ', ') AS congestion_status
FROM warehouse_locations
GROUP BY zone
ORDER BY utilization_pct DESC;

-- Q2 (RQ2): FIFO Compliance & Root-Cause Exception Breakdown by Fabric Type
SELECT
    fabric_type,
    COUNT(*) AS total_issues,
    SUM(CASE WHEN fifo_compliant = 'Yes' THEN 1 ELSE 0 END) AS fifo_compliant_issues,
    ROUND(SUM(CASE WHEN fifo_compliant = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fifo_compliance_pct,
    SUM(CASE WHEN fifo_exception_reason = 'Blocked by Front Stack (Deep Floor)' THEN 1 ELSE 0 END) AS blocked_stack_violations,
    SUM(CASE WHEN fifo_exception_reason = 'Urgent Batch Cherry-Pick' THEN 1 ELSE 0 END) AS cherry_pick_violations
FROM material_issuance
GROUP BY fabric_type
ORDER BY fifo_compliance_pct ASC;

-- Q3 (RQ2): Window-Function FIFO Sequence Audit (Detects Newer Rolls Issued Before Older Stock)
WITH ranked_issues AS (
    SELECT
        mi.issue_id,
        mi.roll_id,
        mi.fabric_type,
        mi.receipt_date,
        mi.issue_timestamp,
        MIN(wi.receipt_date) OVER (
            PARTITION BY mi.fabric_type
            ORDER BY mi.issue_timestamp
            ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING
        ) AS oldest_available_receipt_date
    FROM material_issuance mi
    JOIN warehouse_inventory wi ON mi.roll_id = wi.roll_id
)
SELECT
    issue_id,
    roll_id,
    fabric_type,
    receipt_date AS issued_roll_receipt_date,
    oldest_available_receipt_date,
    (receipt_date - oldest_available_receipt_date) AS fifo_age_skip_days
FROM ranked_issues
WHERE receipt_date > oldest_available_receipt_date
ORDER BY fifo_age_skip_days DESC
LIMIT 25;

-- Q4 (RQ3): Active Inventory Ageing Profile & Slow-Moving Stock (>30 Days)
SELECT
    fabric_type,
    ageing_category,
    COUNT(roll_id) AS roll_count,
    ROUND(SUM(weight_kg), 2) AS total_weight_kg,
    ROUND(AVG(ageing_days), 1) AS mean_age_days
FROM warehouse_inventory
WHERE inventory_status IN ('In Stock', 'Reserved for Batch', 'On Hold')
GROUP BY fabric_type, ageing_category
ORDER BY fabric_type, ageing_category;

-- Q5 (RQ3): Supplier Quality Control (QC) Hold & First-Pass Acceptance Benchmarking
SELECT
    supplier_id,
    supplier_name,
    COUNT(receipt_id) AS total_deliveries,
    ROUND(SUM(received_qty_kg), 2) AS gross_received_kg,
    ROUND(SUM(accepted_qty_kg), 2) AS qc_accepted_kg,
    ROUND(SUM(hold_rejected_qty_kg), 2) AS qc_hold_kg,
    ROUND(SUM(accepted_qty_kg) * 100.0 / NULLIF(SUM(received_qty_kg), 0), 2) AS qc_acceptance_pct,
    ROUND(AVG(unloading_duration_min), 1) AS avg_unloading_min
FROM fabric_receiving
GROUP BY supplier_id, supplier_name
ORDER BY qc_acceptance_pct ASC;

-- Q6 (RQ4): Internal Material Movement Efficiency & Re-Handling Bottlenecks
SELECT
    movement_type,
    COUNT(movement_id) AS total_moves,
    ROUND(AVG(travel_distance_m), 1) AS avg_distance_m,
    ROUND(AVG(standard_time_min), 2) AS avg_std_min,
    ROUND(AVG(actual_time_min), 2) AS avg_act_min,
    ROUND(SUM(standard_time_min) * 100.0 / NULLIF(SUM(actual_time_min), 0), 2) AS efficiency_pct,
    ROUND(SUM(CASE WHEN recording_accuracy_status = 'Accurate' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS scan_accuracy_pct
FROM material_movement
GROUP BY movement_type
ORDER BY efficiency_pct ASC;

-- Q7 (RQ5): Production Feeding Lead Time & On-Time SLA by Production Unit
SELECT
    production_unit,
    COUNT(issue_id) AS total_roll_issues,
    ROUND(SUM(issued_qty_kg), 2) AS total_fed_kg,
    ROUND(AVG(lead_time_min), 1) AS avg_lead_time_min,
    ROUND(AVG(lead_time_hours), 2) AS avg_lead_time_hrs,
    ROUND(SUM(CASE WHEN on_time_sla_met = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS sla_compliance_pct
FROM material_issuance
GROUP BY production_unit
ORDER BY sla_compliance_pct ASC;

-- Q8 (RQ6): Shift-Wise & Activity-Wise Labour Handling Productivity
SELECT
    shift,
    role,
    primary_activity,
    COUNT(log_id) AS shift_logs,
    ROUND(SUM(working_hours), 1) AS total_hours,
    ROUND(SUM(handled_qty_kg), 2) AS total_handled_kg,
    ROUND(SUM(handled_qty_kg) / NULLIF(SUM(working_hours), 0), 2) AS productivity_kg_per_hr
FROM labour_records
GROUP BY shift, role, primary_activity
ORDER BY role, shift, productivity_kg_per_hr DESC;

-- Q9 (RQ7): Outbound Dispatch Turnaround & Peak Hour Bay Congestion Analysis
SELECT
    EXTRACT(HOUR FROM vehicle_arrival_time) AS arrival_hour,
    COUNT(dispatch_id) AS vehicles_arrived,
    ROUND(SUM(dispatched_qty_kg), 2) AS total_dispatched_kg,
    ROUND(AVG(bay_waiting_min), 1) AS avg_bay_wait_min,
    ROUND(AVG(loading_duration_min), 1) AS avg_load_min,
    ROUND(AVG(turnaround_hours), 2) AS avg_turnaround_hrs,
    ROUND(AVG(order_fulfilment_pct), 2) AS avg_fulfilment_pct
FROM dispatch_records
GROUP BY EXTRACT(HOUR FROM vehicle_arrival_time)
ORDER BY arrival_hour;
