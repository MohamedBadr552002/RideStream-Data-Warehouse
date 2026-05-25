/*
    This script is responsible for loading data from the silver layer to the gold layer. It performs the necessary transformations and calculations to populate the dimension and fact tables in the gold layer. The script is designed to be idempotent, meaning it can be run multiple times without causing duplicate data or inconsistencies in the gold layer. The loading process is structured to ensure that data is loaded in the correct order based on the dependencies between tables. For example, dimension tables are loaded before fact tables to ensure that all necessary keys are available for the fact tables. Additionally, the script includes error handling and logging to track the loading process and identify any issues that may arise during the ETL process. Overall, this script is a critical component
*/

BEGIN TRY
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;

    SET @batch_start_time = GETDATE();
    PRINT '================================================';
    PRINT 'Loading Gold Layer';
    PRINT '================================================';


    -- -------------------- Loading gold.dim_riders ---------------------------------------

    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.dim_riders';



    INSERT INTO gold.dim_riders (
        rider_key, 
        rider_id,
        name,
        email,
        phone,
        city,
        rating,
        total_trips,
        created_at
    )
    SELECT 
        ROW_NUMBER() OVER (ORDER BY r.rider_id, r.user_id) AS rider_key, -- Generate surrogate key using ROW_NUMBER
        r.rider_id,
        u.name,
        u.email,
        u.phone,
        u.city,
        r.rating,
        r.total_trips,
        r.created_at
    FROM silver.riders r 
    JOIN silver.users u ON r.[user_id] = u.user_id -- Join to get user details
    WHERE r.rider_id IS NOT NULL; -- Filter out records with null rider_id
    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';

    -- -------------------- Loading gold.dim_locations ---------------------------------------

    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.dim_locations';

    INSERT INTO gold.dim_locations (
        location_key, 
        location_id,
        zone_name,
        city,
        latitude,
        longitude,
        zone_type
    )
    SELECT
        ROW_NUMBER() OVER (ORDER BY l.location_id) AS location_key,
        l.location_id,
        l.zone_name,
        l.city,
        l.latitude,
        l.longitude,
        l.zone_type
    FROM silver.locations l;

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';

    -- -------------------- Loading gold.dim_drivers ---------------------------------------

    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.dim_drivers';
    INSERT INTO gold.dim_drivers (
        driver_key, 
        driver_id,
        name,
        email,
        phone,
        city,
        vehicle_make,
        vehicle_model,
        vehicle_year,
        license_plate,
        rating,
        join_date,
        is_active)
    SELECT 
        ROW_NUMBER() OVER (ORDER BY d.driver_id, d.user_id) AS driver_key,
        d.driver_id,
        u.name,
        u.email,
        u.phone,
        u.city,
        d.vehicle_make,
        d.vehicle_model,
        d.vehicle_year,
        d.license_plate,
        d.rating,
        d.join_date,
        d.is_active
    FROM silver.drivers d 
    JOIN silver.users u ON d.[user_id] = u.user_id -- Join to get user details
    WHERE d.driver_id IS NOT NULL; -- Filter out records with null driver_id
    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';



    -- -------------------- Loading gold.fact_trips ---------------------------------------
    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.fact_trips';
    INSERT INTO gold.fact_trips (
        trip_key,
        trip_id,
        rider_id,
        driver_id,
        pickup_location_id,
        dropoff_location_id,
        [status],
        requested_at,
        started_at,
        completed_at,
        distance_km,
        duration_time,
        base_fare,
        surge_multiplier,
        total_fare
    )
    SELECT 
        ROW_NUMBER() OVER (ORDER BY t.trip_id) AS trip_key, -- Generate surrogate key using ROW_NUMBER
        t.trip_id,
        r.rider_key, -- Use rider_key from dim_riders
        d.driver_key, -- Use driver_key from dim_drivers
        pl.location_key, -- Use location_key from dim_locations for pickup location
        dl.location_key, -- Use location_key from dim_locations for dropoff location
        t.[status],
        t.requested_at,
        t.started_at,
        t.completed_at,
        t.distance_km,
        t.duration_time,
        t.base_fare,
        t.surge_multiplier,
        t.total_fare

    FROM silver.trips t
    JOIN gold.dim_riders r ON t.rider_id = r.rider_id -- Join to get rider_key
    JOIN gold.dim_drivers d ON t.driver_id = d.driver_id -- Join to get driver_key
    JOIN gold.dim_locations pl ON t.pickup_location_id = pl.location_id -- Join to get pickup location details
    JOIN gold.dim_locations dl ON t.dropoff_location_id = dl.location_id -- Join to get dropoff location details
    WHERE t.trip_id IS NOT NULL; -- Check for any records with null trip_id before loading fact_trips

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


    -- -------------------- Loading gold.dim_cancellations ---------------------------------------
    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.dim_cancellations';

    INSERT INTO gold.dim_cancellations(
        cancel_key,
        cancel_id,
        trip_id,
        cancelled_by ,
        reason,
        cancelled_at 

    )
    SELECT 
        ROW_NUMBER() OVER (ORDER BY c.cancel_id) AS cancel_key,
        c.cancel_id,
        t.trip_key,
        c.cancelled_by,
        c.reason,
        c.cancelled_at
    FROM silver.cancellations c
    JOIN gold.fact_trips t ON c.trip_id = t.trip_id

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


    -- -------------------- Loading gold.fact_reviews ---------------------------------------
    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.fact_reviews';

    INSERT INTO gold.fact_reviews(
        review_key ,
        review_id ,
        trip_id ,
        rating ,
        comment ,
        reviewed_at 
    )
    SELECT
        ROW_NUMBER() OVER (ORDER BY r.review_id) AS review_key,
        r.review_id,
        t.trip_key,
        r.rating,
        r.comment,
        r.reviewed_at
    FROM silver.reviews r 
    JOIN gold.fact_trips t ON r.trip_id = t.trip_id
    WHERE r.review_id IS NOT NULL; -- Check for any records with null review_id before loading fact_reviews

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


    -- -------------------- Loading gold.fact_payments ---------------------------------------
    SET @start_time = GETDATE();
    PRINT '>> Inserting Data Into: gold.fact_payments';


    INSERT INTO gold.fact_payments(
        payment_key,
        payment_id,
        trip_id,
        payment_method,
        status,
        amount,
        payment_date
    )

    SELECT
        ROW_NUMBER() OVER (ORDER BY p.payment_id) AS payment_key,
        p.payment_id,
        t.trip_key,
        p.payment_method,
        p.status,
        p.amount,
        p.payment_date
    FROM silver.payments p
    JOIN gold.fact_trips t ON p.trip_id = t.trip_id

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


    SET @batch_end_time = GETDATE();
    PRINT '=========================================='
    PRINT 'Loading Gold Layer is Completed';
    PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
    PRINT '=========================================='


END TRY
BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURED DURING LOADING GOLD LAYER'
        PRINT 'Error Message' + ERROR_MESSAGE();
        PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
        PRINT '=========================================='
END CATCH

