-- ============================================================================
-- PROJECT 02: BULK CSV DATA LOAD SCRIPT (PostgreSQL & MySQL)
-- Load Order: Parent tables first (Locations, Receiving, Orders) -> Child tables
-- ============================================================================

-- ----------------------------------------------------------------------------
-- OPTION A: POSTGRESQL (psql \copy commands - run from your dataset folder)
-- ----------------------------------------------------------------------------
/*
\copy warehouse_locations FROM '06_Warehouse_Location_Capacity_Dataset.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy fabric_receiving    FROM '02_Fabric_Receiving_Dataset.csv'         WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy production_orders   FROM '05_Production_Orders_Dataset.csv'        WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy warehouse_inventory FROM '03_Warehouse_Inventory_Dataset.csv'      WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy material_issuance   FROM '04_Material_Issuance_Dataset.csv'        WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy material_movement   FROM '07_Material_Movement_Dataset.csv'        WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy dispatch_records    FROM '08a_Dispatch_Records_Dataset.csv'        WITH (FORMAT csv, HEADER true, DELIMITER ',');
\copy labour_records      FROM '08b_Labour_Records_Dataset.csv'          WITH (FORMAT csv, HEADER true, DELIMITER ',');
*/

-- ----------------------------------------------------------------------------
-- OPTION B: MYSQL 8.0+ (LOAD DATA LOCAL INFILE statements)
-- ----------------------------------------------------------------------------
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE '06_Warehouse_Location_Capacity_Dataset.csv'
INTO TABLE warehouse_locations FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '02_Fabric_Receiving_Dataset.csv'
INTO TABLE fabric_receiving FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '05_Production_Orders_Dataset.csv'
INTO TABLE production_orders FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '03_Warehouse_Inventory_Dataset.csv'
INTO TABLE warehouse_inventory FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '04_Material_Issuance_Dataset.csv'
INTO TABLE material_issuance FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '07_Material_Movement_Dataset.csv'
INTO TABLE material_movement FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '08a_Dispatch_Records_Dataset.csv'
INTO TABLE dispatch_records FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '08b_Labour_Records_Dataset.csv'
INTO TABLE labour_records FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
