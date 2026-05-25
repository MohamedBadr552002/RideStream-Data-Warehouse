/*
    Index Creation Script for Gold Layer
    =====================================
    Purpose: Create clustered indexes on unique keys for all tables 
             and non-clustered columnstore indexes for fact tables to optimize query performance
    
    Author: Data Warehouse Team
    
    This script creates:
    1. Non-clustered columnstore indexes on fact tables for analytical queries
    2.[Optional] Non-clustered indexes on foreign keys and frequently filtered columns
*/

-- ============================================================================
-- NON-CLUSTERED COLUMNSTORE INDEXES FOR FACT TABLES
-- ============================================================================
-- These indexes are optimized for analytical queries on large datasets
-- Columnstore indexes compress data and provide excellent query performance for aggregations

-- Non-Clustered Columnstore Index for gold.fact_trips
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('gold.fact_trips') AND name = 'NCCI_fact_trips_columnstore')
    DROP INDEX NCCI_fact_trips_columnstore ON gold.fact_trips;

CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_fact_trips_columnstore 
ON gold.fact_trips (
    trip_key, trip_id, rider_id, driver_id, 
    pickup_location_id, dropoff_location_id,
    status, requested_at, started_at, completed_at,
    distance_km, duration_time, base_fare, 
    surge_multiplier, total_fare
);

PRINT '✓ Non-Clustered Columnstore Index created on gold.fact_trips';

-- ============================================================================

-- Non-Clustered Columnstore Index for gold.fact_payments
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('gold.fact_payments') AND name = 'NCCI_fact_payments_columnstore')
    DROP INDEX NCCI_fact_payments_columnstore ON gold.fact_payments;

CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_fact_payments_columnstore 
ON gold.fact_payments (
    payment_key, payment_id, trip_id,
    payment_method, status, amount, payment_date
);

PRINT '✓ Non-Clustered Columnstore Index created on gold.fact_payments';

-- ============================================================================

-- Non-Clustered Columnstore Index for gold.fact_reviews
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('gold.fact_reviews') AND name = 'NCCI_fact_reviews_columnstore')
    DROP INDEX NCCI_fact_reviews_columnstore ON gold.fact_reviews;

CREATE NONCLUSTERED COLUMNSTORE INDEX NCCI_fact_reviews_columnstore 
ON gold.fact_reviews (
    review_key, review_id, trip_id,
    rating, reviewed_at
);

PRINT '✓ Non-Clustered Columnstore Index created on gold.fact_reviews';

-- -- ============================================================================
-- -- NON-CLUSTERED INDEXES FOR FOREIGN KEYS AND FILTERS
-- -- ============================================================================

-- -- Indexes on dimension tables for lookup performance
-- CREATE NONCLUSTERED INDEX IX_dim_riders_rider_id 
-- ON gold.dim_riders(rider_id)
-- INCLUDE (name, email, city, rating);

-- PRINT '✓ Non-Clustered Index created on gold.dim_riders (rider_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_riders_city_rating 
-- ON gold.dim_riders(city, rating);

-- PRINT '✓ Non-Clustered Index created on gold.dim_riders (city, rating)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_drivers_driver_id 
-- ON gold.dim_drivers(driver_id)
-- INCLUDE (name, email, city, is_active, rating);

-- PRINT '✓ Non-Clustered Index created on gold.dim_drivers (driver_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_drivers_city_active 
-- ON gold.dim_drivers(city, is_active)
-- INCLUDE (rating, join_date);

-- PRINT '✓ Non-Clustered Index created on gold.dim_drivers (city, is_active)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_locations_zone_city 
-- ON gold.dim_locations(zone_type, city);

-- PRINT '✓ Non-Clustered Index created on gold.dim_locations (zone_type, city)';

-- -- ============================================================================
-- -- NON-CLUSTERED INDEXES FOR FACT TABLE FOREIGN KEYS
-- -- ============================================================================

-- -- Foreign key indexes for fact_trips
-- CREATE NONCLUSTERED INDEX IX_fact_trips_rider_id 
-- ON gold.fact_trips(rider_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (rider_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_trips_driver_id 
-- ON gold.fact_trips(driver_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (driver_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_trips_pickup_location_id 
-- ON gold.fact_trips(pickup_location_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (pickup_location_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_trips_dropoff_location_id 
-- ON gold.fact_trips(dropoff_location_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (dropoff_location_id)';

-- -- ============================================================================
-- -- NON-CLUSTERED INDEXES FOR DATE AND STATUS FILTERS
-- -- ============================================================================

-- -- Date-based indexes for time-series queries
-- CREATE NONCLUSTERED INDEX IX_fact_trips_requested_at 
-- ON gold.fact_trips(requested_at)
-- INCLUDE (status, rider_id, driver_id, total_fare);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (requested_at)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_trips_completed_at 
-- ON gold.fact_trips(completed_at)
-- INCLUDE (status, total_fare, distance_km);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (completed_at)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_trips_status 
-- ON gold.fact_trips(status)
-- INCLUDE (requested_at, total_fare);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (status)';

-- -- ============================================================================

-- -- Composite index for common analytics queries
-- CREATE NONCLUSTERED INDEX IX_fact_trips_date_status_fare 
-- ON gold.fact_trips(requested_at, status)
-- INCLUDE (total_fare, distance_km, rider_id, driver_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_trips (requested_at, status)';

-- -- ============================================================================

-- -- Payment table indexes
-- CREATE NONCLUSTERED INDEX IX_fact_payments_trip_id 
-- ON gold.fact_payments(trip_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_payments (trip_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_payments_payment_date 
-- ON gold.fact_payments(payment_date)
-- INCLUDE (payment_method, status, amount);

-- PRINT '✓ Non-Clustered Index created on gold.fact_payments (payment_date)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_payments_method_status 
-- ON gold.fact_payments(payment_method, status)
-- INCLUDE (amount, payment_date);

-- PRINT '✓ Non-Clustered Index created on gold.fact_payments (payment_method, status)';

-- -- ============================================================================

-- -- Reviews table indexes
-- CREATE NONCLUSTERED INDEX IX_fact_reviews_trip_id 
-- ON gold.fact_reviews(trip_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_reviews (trip_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_reviews_rating 
-- ON gold.fact_reviews(rating)
-- INCLUDE (reviewed_at);

-- PRINT '✓ Non-Clustered Index created on gold.fact_reviews (rating)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_fact_reviews_reviewed_at 
-- ON gold.fact_reviews(reviewed_at)
-- INCLUDE (rating, trip_id);

-- PRINT '✓ Non-Clustered Index created on gold.fact_reviews (reviewed_at)';

-- -- ============================================================================

-- -- Cancellations table indexes
-- CREATE NONCLUSTERED INDEX IX_dim_cancellations_trip_id 
-- ON gold.dim_cancellations(trip_id);

-- PRINT '✓ Non-Clustered Index created on gold.dim_cancellations (trip_id)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_cancellations_reason 
-- ON gold.dim_cancellations(reason)
-- INCLUDE (cancelled_at);

-- PRINT '✓ Non-Clustered Index created on gold.dim_cancellations (reason)';

-- -- ============================================================================

-- CREATE NONCLUSTERED INDEX IX_dim_cancellations_cancelled_at 
-- ON gold.dim_cancellations(cancelled_at)
-- INCLUDE (reason, cancelled_by);

-- PRINT '✓ Non-Clustered Index created on gold.dim_cancellations (cancelled_at)';

-- ============================================================================
-- INDEX STATISTICS AND VERIFICATION
-- ============================================================================

PRINT '';
PRINT '================================================';
PRINT 'Index Creation Summary';
PRINT '================================================';

-- Display all indexes created in gold schema
SELECT 
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    COUNT(ic.column_id) AS ColumnCount
FROM sys.indexes i
LEFT JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
WHERE OBJECT_SCHEMA_NAME(i.object_id) = 'gold'
    AND i.name IS NOT NULL
GROUP BY i.object_id, i.name, i.type_desc
ORDER BY TableName, IndexName;

PRINT '';
PRINT '>> All indexes created successfully!';
PRINT '>> Update statistics to ensure optimal query execution:';
PRINT '>> EXEC sp_updatestats;';

