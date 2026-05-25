# RideStream Data Warehouse

## Project Overview

**RideStream Data Warehouse** is a comprehensive data warehouse solution built using the **Medallion Architecture** (Bronze → Silver → Gold layers) to support analytics and business intelligence for a ride-sharing platform. The warehouse ingests raw operational data from multiple sources and transforms it into clean, standardized, dimension-fact tables optimized for analytical queries.


![alt text](docs/data-architecture.jpg)

---

## Table of Contents
- [Project Requirements & Specifications](#project-requirements--specifications)
- [Architecture Overview](#architecture-overview)
- [Data Sources](#data-sources)
- [Implementation Status](#implementation-status)
- [Setup & Execution](#setup--execution)
- [Project Structure](#project-structure)

---

## Project Requirements & Specifications

### Business Objectives
The data warehouse is designed to:
- Centralize ride-sharing operational data from multiple sources
- Enable historical analytics and trend analysis
- Support business intelligence dashboards and reporting
- Maintain data quality and consistency across analytical queries
- Optimize query performance for complex analytical operations

### Data Scope
The warehouse tracks **8 core entities**:

| Entity | Purpose | Source |
|--------|---------|--------|
| **users** | Platform users (riders & drivers) | SQLite |
| **drivers** | Driver profiles and vehicles | SQLite |
| **riders** | Rider information | CSV |
| **trips** | Trip/ride transactions | SQLite |
| **payments** | Payment transactions | SQLite |
| **reviews** | Trip reviews and ratings | CSV |
| **locations** | Geographic zones and areas | CSV |
| **cancellations** | Trip cancellations | CSV |

### Key Technical Requirements

#### 1. **Database Configuration**
- **Database Name**: `RideStream_DWH`
- **Collation**: `SQL_Latin1_General_CP1_CS_AS` (Case-Sensitive)
  - **Critical**: Default collation is case-insensitive. Must explicitly set case-sensitive to ensure data integrity for identity fields.
  - ✓ **Implemented** in [datawarehouse_init.sql](scripts/datawarehouse_init.sql)

#### 2. **Medallion Architecture (3-Tier)**

```
Data Sources
    ↓
[BRONZE LAYER] - Raw data as-is from sources
    ↓
[SILVER LAYER] - Cleaned, deduplicated, standardized data
    ↓
[GOLD LAYER] - Star schema with dimension and fact tables for analytics
```

#### 3. **Data Quality Standards**
- **Email Validation**: Must match pattern `_@__%.__%`
- **Phone Validation**: Must contain digits and be ≥10 characters
- **Date Range Validation**: date_joined must be ≥2019-01-01
- **Rating Validation**: Ratings must be 0-5 range
- **Vehicle Year Validation**: Must be between 1970 and current year
- **Deduplication**: Remove duplicate records by most recent date

#### 4. **Star Schema Design** (Gold Layer)
- **Dimension Tables**: Riders, Drivers, Locations, Cancellations
- **Fact Tables**: Trips, Payments, Reviews
- **Surrogate Keys**: Generated using ROW_NUMBER() for each dimension
- **Foreign Keys**: Fact tables reference dimension surrogate keys

#### 5. **Performance Optimization**
- **Indexes**: Non-clustered columnstore indexes on fact tables
- **Partitioning**: Supported for large fact tables (future enhancement)
- **Compression**: Columnstore compression for analytical queries

---

## Architecture Overview

### Layer Descriptions

#### **Bronze Layer** 📥
- **Purpose**: Raw data ingestion layer
- **Characteristics**: 
  - Exact replica of source data (no transformations)
  - Maintains data types as received from sources
  - Allows audit trail of raw data
  - Used for data quality validation and reconciliation
- **Tables**: 8 tables (users, drivers, riders, trips, payments, reviews, locations, cancellations)

#### **Silver Layer** 🔄
- **Purpose**: Data cleaning and standardization layer
- **Transformations Applied**:
  - Email validation and normalization (lowercase)
  - Phone number validation
  - Date range validation
  - Deduplication (keep most recent record)
  - Data type standardization (INT → VARCHAR for flags)
  - Null value handling (COALESCE to 'Unknown')
  - Format standardization (LICENSE_PLATE → UPPER)
- **Tables**: 8 tables (matches Bronze structure with cleaned data)

#### **Gold Layer** ✨
- **Purpose**: Analytics-optimized star schema layer
- **Design**:
  - **Dimension Tables** (lookup tables):
    - `dim_riders`: Rider master data with surrogate key
    - `dim_drivers`: Driver master data with vehicle info
    - `dim_locations`: Geographic zones and coordinates
    - `dim_cancellations`: Cancellation details
  - **Fact Tables** (transactional data):
    - `fact_trips`: Trip details with surrogate keys and foreign keys to dimensions
    - `fact_payments`: Payment transactions linked to trips
    - `fact_reviews`: Trip reviews and ratings
- **Optimizations**:
  - Surrogate keys for performance
  - Foreign key relationships for data integrity
  - Columnstore indexes for OLAP queries
  - Additive fact tables design

### Data Flow Architecture

```
┌─────────────────────────────────────────────────────────┐
│              DATA SOURCES                               │
│  ┌──────────────┐         ┌──────────────────────┐     │
│  │  SQLite DB   │         │   CSV Files          │     │
│  │ (rideshare)  │         │ (riders, reviews,    │     │
│  │              │         │  locations, etc)     │     │
│  └──────┬───────┘         └──────────┬───────────┘     │
└─────────┼────────────────────────────┼──────────────────┘
          │                            │
          ├─────── OPENROWSET ────────┤
          │     (ODBC driver)         │
          ├────── BULK INSERT ────────┤
          │
┌─────────▼────────────────────────────────────────────────┐
│     BRONZE LAYER (raw ingestion)                         │
│  bronze.users, bronze.trips, bronze.payments, etc.       │
│  • No transformations                                    │
│  • Maintains source data types                           │
│  • Audit trail of raw data                               │
└─────────┬─────────────────────────────────────────────────┘
          │
          │ sp_LoadSilverLayer (ETL procedure)
          │ • Data quality validation
          │ • Deduplication
          │ • Standardization
          │
┌─────────▼─────────────────────────────────────────────────┐
│     SILVER LAYER (cleaned & standardized)                │
│  silver.users, silver.trips, silver.payments, etc.       │
│  • Validated and deduplicated data                       │
│  • Standardized formats & types                          │
│  • Ready for analytics                                   │
└─────────┬─────────────────────────────────────────────────┘
          │
          │ Gold Layer ETL
          │ • Surrogate key generation
          │ • Dimension-fact separation
          │ • Foreign key mapping
          │
┌─────────▼─────────────────────────────────────────────────┐
│     GOLD LAYER (star schema for analytics)               │
│  ┌─────────────────────────────────────────────────┐     │
│  │  DIMENSION TABLES                              │     │
│  │  • dim_riders (rider_key, rider_id, ...)      │     │
│  │  • dim_drivers (driver_key, driver_id, ...)   │     │
│  │  • dim_locations (location_key, ...)          │     │
│  │  • dim_cancellations (...)                    │     │
│  └─────────────────────────────────────────────────┘     │
│  ┌─────────────────────────────────────────────────┐     │
│  │  FACT TABLES                                    │     │
│  │  • fact_trips (trip_key, FK→dim_riders, ...)  │     │
│  │  • fact_payments (payment_key, FK→...)        │     │
│  │  • fact_reviews (review_key, ...)             │     │
│  └─────────────────────────────────────────────────┘     │
│  • Columnstore indexes for OLAP                         │
│  • Optimized for analytics queries                       │
└─────────────────────────────────────────────────────────┘
```

---

## Data Sources

### Source 1: SQLite Database (`rideshare.db`)
**Location**: `data/rideshare.db`  
**Access Method**: ODBC Driver via OPENROWSET  
**Tables Ingested**:
- users (168 records)
- drivers
- trips
- payments

**Load Method**: 
```sql
OPENROWSET('MSDASQL', 'Driver={SQLite3 ODBC Driver};Database=...', 'SELECT * FROM table')
```

### Source 2: CSV Files
**Location**: `data/` directory  
**Files**:
- `riders.csv` - Rider profiles
- `reviews.csv` - Trip reviews
- `locations.csv` - Geographic zones (40 locations across NYC, Chicago, LA, Houston)
- `cancellations.csv` - Trip cancellations
- `drivers.csv` - Driver information

**Load Method**: BULK INSERT (SQL Server native)

### Source Schema Reference
See [data/schema.sql](data/schema.sql) for complete data definitions.

---

## Implementation Status

### ✅ COMPLETED Components

#### 1. **Database Initialization**
- **File**: [scripts/datawarehouse_init.sql](scripts/datawarehouse_init.sql)
- **Status**: ✅ Complete
- **Features**:
  - Creates `RideStream_DWH` database with case-sensitive collation
  - Initializes bronze, silver, gold schemas
  - Includes proper error handling for database recreation

#### 2. **Bronze Layer**
- **Files**:
  - [scripts/bronze/ddl.sql](scripts/bronze/ddl.sql) - ✅ Complete
  - [scripts/bronze/data_transfer.sql](scripts/bronze/data_transfer.sql) -
- **Implementation**:
  - ✅ All 8 tables created with raw source schema
  - ✅ SQLite data loading via ODBC OPENROWSET
  - ✅ Includes linked server configuration
  - ✅ Error handling and logging
  - ✅ Performance timing for each load

#### 3. **Silver Layer**
- **Files**:
  - [scripts/silver/ddl.sql](scripts/silver/ddl.sql) - ✅ Complete
  - [scripts/silver/silver_ETL.sql](scripts/silver/silver_ETL.sql) - 
- **Implementation Status by Table**:
  - ✅ **users**: Full ETL with email/phone validation, deduplication
  - ✅ **drivers**: Full ETL with vehicle year validation, license plate normalization
  - ✅ **reviews**: Full ETL with rating validation, date extraction
  - ✅ **cancellations**: Full ETL with proper transformations


#### 4. **Gold Layer**
- **Files**:
  - [scripts/Gold/ddl.sql](scripts/Gold/ddl.sql) - ✅ Complete 
  - [scripts/Gold/ETL.sql](scripts/Gold/ETL.sql) - ✅ Completee
  - [scripts/Gold/indexes.sql](scripts/Gold/indexes.sql) - ✅ Complete
- **Implementation**:
  - ✅ Star schema with dimension and fact tables defined
  - ✅ Surrogate key generation via ROW_NUMBER()
  - ✅ Foreign key relationships structured
  - ✅ Columnstore indexes on fact tables
 

#### 5. **Testing**
- **File**: [scripts/test/silver/test-silver.sql](scripts/test/silver/test-silver.sql)
- **Status**: ✅ File exists (content not verified)

---

## Setup & Execution

### Prerequisites
1. **SQL Server 2019+** or SQL Server 2022
2. **SQLite ODBC Driver** installed
3. **Power**: Script execution requires appropriate permissions

### Installation Steps

#### Step 1: Create Database
```sql
-- Run this script first
SQLCMD -S YOUR_SERVER -i scripts/datawarehouse_init.sql
```

#### Step 2: Load Bronze Layer
```sql
-- Create and load Bronze tables
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/bronze/ddl.sql
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/bronze/data_transfer.sql

-- Execute the load procedure
EXEC bronze.load_bronze_layer;
```

#### Step 3: Load Silver Layer
```sql
-- Create Silver tables
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/silver/ddl.sql

-- Load Silver data
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/silver/silver_ETL.sql

-- Execute the load procedure
EXEC silver.sp_LoadSilverLayer;
```

#### Step 4: Load Gold Layer
```sql
-- Create Gold tables
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/Gold/ddl.sql

-- Load Gold data (after fixes)
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/Gold/ETL.sql

-- Create indexes
SQLCMD -S YOUR_SERVER -d RideStream_DWH -i scripts/Gold/indexes.sql
```

### Verification Queries
```sql
-- Check Bronze layer row counts
SELECT 'bronze.users' AS [Table], COUNT(*) AS TotalRows 
FROM bronze.users
UNION ALL
SELECT 'bronze.trips', COUNT(*) 
FROM bronze.trips
UNION ALL
SELECT 'bronze.payments', COUNT(*) 
FROM bronze.payments
UNION ALL
SELECT 'bronze.riders', COUNT(*) 
FROM bronze.riders
UNION ALL
SELECT 'bronze.drivers', COUNT(*) 
FROM bronze.drivers
UNION ALL
SELECT 'bronze.locations', COUNT(*) 
FROM bronze.locations
UNION ALL
SELECT 'bronze.cancellations', COUNT(*) 
FROM bronze.cancellations
UNION ALL
SELECT 'bronze.reviews', COUNT(*) 
FROM bronze.reviews;

-- Check Silver layer
SELECT 
    t.name AS TableName,
    SUM(p.rows) AS TotalRows
FROM sys.tables t
JOIN sys.partitions p 
    ON t.object_id = p.object_id
WHERE t.schema_id = SCHEMA_ID('silver')
    AND p.index_id IN (0,1)
GROUP BY t.name
ORDER BY t.name;

-- Check Gold layer star schema
SELECT 
    t.name AS TableName,
    SUM(p.rows) AS TotalRows
FROM sys.tables t
JOIN sys.partitions p 
    ON t.object_id = p.object_id
WHERE t.schema_id = SCHEMA_ID('gold')
    AND p.index_id IN (0,1)
GROUP BY t.name
ORDER BY t.name;
```

---

## Project Structure

```
data-warehouse/
├── data/                          # Source data files
│   ├── rideshare.db              # SQLite source database
│   ├── riders.csv                # Rider data (CSV)
│   ├── reviews.csv               # Review data (CSV)
│   ├── locations.csv             # Location data (CSV)
│   ├── cancellations.csv         # Cancellation data (CSV)
│   ├── drivers.csv               # Driver data (CSV)
│   └── schema.sql                # Source schema reference
│
├── docs/                          # Documentation
│   ├── data-architecture.drawio   # Architecture diagram
│   ├── data-architecture.jpg      # Architecture image
│   ├── data_warehouse_specs_documentation.pdf  # Complete specs
│   └── report.md                 # Known issues and notes
│
├── scripts/                       # ETL and DDL scripts
│   ├── datawarehouse_init.sql    # Database creation
│   │
│   ├── bronze/                    # Bronze layer (raw ingestion)
│   │   ├── ddl.sql               # Table creation
│   │   └── data_transfer.sql     # Data loading from sources
│   │
│   ├── silver/                    # Silver layer (clean & standardized)
│   │   ├── ddl.sql               # Table creation
│   │   └── silver_ETL.sql        # Data transformation & loading
│   │
│   ├── gold/                      # Gold layer (star schema)
│   │   ├── ddl.sql               # Dimension & fact table creation
│   │   ├── ETL.sql               # Surrogate key generation & loading
│   │   └── indexes.sql           # Columnstore indexes
│   │
│   └── test/                      # Testing scripts
│       └── silver/
│           └── test-silver.sql   # Silver layer validation tests
│
└── README.md                      # This file
```

---



## Appendix: Key Decisions & Rationale

### Why Medallion Architecture?
- **Bronze**: Provides audit trail and data reconciliation capability
- **Silver**: Enables reusable, quality-assured data set
- **Gold**: Optimized for specific analytical workloads

### Why Star Schema in Gold?
- Simplifies join logic for analysts
- Improves query performance
- Enables standard BI tool integration (Power BI, Tableau)

### Why Surrogate Keys?
- Isolates Gold layer from source key changes
- Enables slowly changing dimensions in future
- Improves query performance vs. composite keys

### Why Columnstore Indexes?
- 10x compression for analytical data
- Vectorized query execution
- Ideal for aggregate queries (SUM, COUNT, AVG)

---


