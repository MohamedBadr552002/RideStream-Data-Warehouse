/*
    this script performs the ETL process for the Silver layer of the data warehouse. It extracts data from the Bronze layer, applies necessary transformations and data quality checks, and loads the cleaned data into the Silver layer. The script also includes error handling to capture any issues that occur during the ETL process and logs the duration of each step for performance monitoring.

*/

CREATE OR ALTER PROCEDURE silver.sp_LoadSilverLayer AS
BEGIN
    BEGIN TRY
        DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;

        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';


        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.users';
        TRUNCATE TABLE silver.users;
        PRINT '>> Inserting Data Into: silver.users';
        INSERT INTO silver.users (user_id, name, email, phone, city, date_joined, is_driver)			
        SELECT 
            t.[user_id],
            COALESCE(t.[name], 'Unknown') AS name,
            -- mail validator
            CASE 
                WHEN t.email LIKE '%_@__%.__%' 
                AND t.email NOT LIKE '%@%@%'
                AND t.email NOT LIKE '%..%' 
                THEN LOWER(t.email) 
                ELSE 'Unknown' 
            END AS email,
            -- phone validator
            CASE 
                WHEN t.phone LIKE '%[0-9]%' AND LEN(t.phone) >= 10 THEN t.phone 
                ELSE 'Unknown' 
            END AS phone,
            COALESCE(t.[city], 'Unknown') AS city,
            CASE 
                WHEN t.date_joined < '2018-12-31' THEN 'Unknown' 
                ELSE CAST(t.date_joined AS DATE)
            END AS date_joined,
            CASE t.is_driver 
                WHEN 1 THEN 'Yes' 
                WHEN 0 THEN 'No' 
                ELSE 'Unknown' 
            END AS is_driver
        FROM (

                SELECT
                    *,
                    ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY date_joined DESC) AS flag_last
                FROM bronze.users
                WHERE user_id IS NOT NULL)
        AS t
        WHERE flag_last = 1

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- -------------------- Loading silver.drivers ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.drivers';
        TRUNCATE TABLE silver.drivers;
        PRINT '>> Inserting Data Into: silver.drivers';

        INSERT INTO silver.drivers (driver_id, user_id, vehicle_make, vehicle_model, vehicle_year, license_plate, rating, join_date, is_active)
        SELECT
            t.driver_id,
            t.user_id,
            COALESCE(t.vehicle_make, 'Unknown') AS vehicle_make,
            COALESCE(t.vehicle_model, 'Unknown') AS vehicle_model,
            CASE 
                    WHEN t.vehicle_year < 1970 OR t.vehicle_year > YEAR(GETDATE()) THEN NULL 
                    ELSE t.vehicle_year 
            END AS vehicle_year,
            UPPER(t.license_plate) AS license_plate,
            FORMAT(t.rating, 'N2') AS rating,
            TRY_CAST(REPLACE(t.join_date , '"' , '') AS DATE) AS join_date,
            CASE t.is_active 
                WHEN 1 THEN 'Yes' 
                WHEN 0 THEN 'No' 
                ELSE 'Unknown' 
            END AS is_active
        FROM(
            SELECT 
                *,
                ROW_NUMBER() OVER (PARTITION BY driver_id ORDER BY join_date ASC) AS flag_last
            FROM bronze.drivers
            WHERE driver_id IS NOT NULL 

        ) as t
        WHERE flag_last = 1


        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- -------------------- Loading silver.reviews ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.reviews';
        TRUNCATE TABLE silver.reviews;
        PRINT '>> Inserting Data Into: silver.reviews';

        INSERT INTO silver.reviews (review_id, trip_id, reviewer_id, reviewee_id, rating, comment, reviewed_at)
        SELECT
            t.review_id,
            t.trip_id,
            t.reviewer_id,
            t.reviewee_id,
            CASE 
                WHEN t.rating < 0 OR t.rating > 5 THEN NULL 
                ELSE t.rating 
            END AS rating,
            CASE  
                WHEN LEN(t.reviewed_at ) > 21 THEN CONCAT(t.comment , SUBSTRING(t.reviewed_at, 1 , LEN(t.reviewed_at )-22))
                ELSE t.comment
            END AS comment,
            TRY_CAST(REPLACE(SUBSTRING(t.reviewed_at, LEN(t.reviewed_at )-20 , LEN(t.reviewed_at )), '"' , '') AS DATETIME) AS reviewed_at

            
        FROM(
            SELECT 
                *,
                ROW_NUMBER() OVER (PARTITION BY r.review_id ORDER BY r.reviewed_at ASC) AS flag_last
            FROM bronze.reviews r
            WHERE review_id IS NOT NULL 

        ) as t
        WHERE flag_last = 1

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- -------------------- Loading silver.Cancellations ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.Cancellations';
        TRUNCATE TABLE silver.cancellations;
        PRINT '>> Inserting Data Into: silver.Cancellations';

        INSERT INTO silver.cancellations (cancel_id, trip_id, cancelled_by, reason, cancelled_at)
        SELECT
            t.cancel_id,
            t.trip_id,
            CASE
                WHEN t.cancelled_by = 'driver' THEN 'Driver'
                WHEN t.cancelled_by = 'rider' THEN 'Rider'
                ELSE NULL
            END AS cancelled_by,
            COALESCE(t.reason, 'No Reason') AS reason,
            TRY_CAST(REPLACE(t.cancelled_at , '"' , '') AS DATETIME) AS cancelled_at
        FROM(
            SELECT 
                *,
                ROW_NUMBER() OVER (PARTITION BY c.cancel_id ORDER BY c.cancelled_at ASC) AS flag_last
            FROM bronze.cancellations c
            WHERE c.cancel_id IS NOT NULL 

        ) as t
        WHERE flag_last = 1

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- -------------------- Loading silver.payments ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.payments';
        TRUNCATE TABLE silver.payments;
        PRINT '>> Inserting Data Into: silver.payments';

        INSERT INTO silver.payments (payment_id, trip_id, payment_method, status, amount, payment_date)
        SELECT
            t.payment_id,
            t.trip_id,
            CASE
                WHEN t.method = 'card' THEN 'Credit Card'
                WHEN t.method = 'cash' THEN 'Cash'
                WHEN t.method = 'wallet' THEN 'Wallet'
                ELSE NULL
            END AS payment_method,
            t.status, 
            COALESCE(t.amount, 0) AS amount,
            TRY_CAST(REPLACE(t.paid_at , '"' , '') AS DATETIME) AS payment_date
        FROM(
            SELECT 
                *,
                ROW_NUMBER() OVER (PARTITION BY p.payment_id ORDER BY p.paid_at DESC) AS flag_last
            FROM bronze.payments p
            WHERE p.payment_id IS NOT NULL 

        ) as t
        WHERE flag_last = 1

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- -------------------- Loading silver.locations ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.locations';
        TRUNCATE TABLE silver.locations;
        PRINT '>> Inserting Data Into: silver.locations';

        INSERT INTO silver.locations (location_id, city, zone_name, latitude, longitude, zone_type)
        SELECT 
            l.location_id,
            COALESCE( l.city,'Unknown') AS city,
            COALESCE(l.zone_name, 'Unknown') AS zone_name,
            CASE 
                WHEN l.latitude < -90 OR l.latitude > 90 THEN NULL 
                ELSE l.latitude 
            END AS latitude,
            CASE 
                WHEN l.longitude < -180 OR l.longitude > 180 THEN NULL 
                ELSE l.longitude 
            END AS longitude,
            l.zone_type AS zone_type
        FROM bronze.locations l

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- -------------------- Loading silver.riders ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.riders';
        TRUNCATE TABLE silver.riders;
        PRINT '>> Inserting Data Into: silver.riders';

        INSERT INTO silver.riders (rider_id, user_id, rating, total_trips, created_at)
        SELECT
            r.rider_id as rider_id,
            r.[user_id] as user_id,
            CASE 
                WHEN r.rating < 0 OR r.rating > 5 THEN NULL 
                ELSE FORMAT(r.rating, 'N2') 
            END AS rating,
            r.total_trips as total_trips,
            TRY_CAST(REPLACE(r.created_at , '"' , '') AS DATETIME) AS created_at
        FROM bronze.riders r

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';



        -- -------------------- Loading silver.trips ---------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: silver.trips';
        TRUNCATE TABLE silver.trips;
        PRINT '>> Inserting Data Into: silver.trips';

        WITH CTE_StatusChange AS (

            -- change in_progress to completed for trips that have been in progress 
            SELECT 
                T.trip_id,
                T.started_at,
                DATEADD(minute, T.duration_mins, CAST('00:00:00' AS TIME)) AS duration_time, 
                CASE 
                    WHEN T.status = 'in_progress' AND T.completed_at IS NULL THEN T.started_at + CAST(DATEADD(minute, T.duration_mins, CAST('00:00:00' AS TIME)) AS DATETIME)
                    ELSE T.completed_at
                END AS completed_at,
                CASE T.status
                    WHEN  'in_progress' THEN 'completed'
                    ELSE T.status
                END AS status
            FROM bronze.trips T 
        

        ), CTE_CleanedTrips AS (

            SELECT
                t.trip_id AS trip_id,
                t.rider_id AS rider_id,
                t.driver_id AS driver_id,
                t.pickup_location_id AS pickup_location_id,
                t.dropoff_location_id AS dropoff_location_id,
                c.[status] AS status,
                t.requested_at AS requested_at,
                c.started_at AS started_at,
                c.completed_at AS completed_at,
                CASE 
                    WHEN t.distance_km < 0 THEN NULL 
                    ELSE t.distance_km 
                END AS distance_km,
                CASE
                    WHEN DATEDIFF(minute , t.started_at, t.completed_at) != t.duration_mins THEN DATEADD(minute, t.duration_mins, CAST('00:00:00' AS TIME))
                    ELSE c.duration_time
                END AS duration_time,
                t.base_fare AS base_fare,
                t.surge_multiplier AS surge_multiplier,
                ROUND(t.base_fare * t.surge_multiplier,2) AS total_fare

            FROM bronze.trips t
            JOIN CTE_StatusChange c ON t.trip_id = c.trip_id
        )

        INSERT INTO silver.trips (
            trip_id,
            rider_id,
            driver_id,
            pickup_location_id,
            dropoff_location_id,
            status,
            requested_at,
            started_at,
            completed_at,
            distance_km,
            duration_time,
            base_fare,
            surge_multiplier,
            total_fare
        )
        -- load only trips that have valid time sequences: requested_at < started_at < completed_at (or current time if completed_at is null)
        SELECT * FROM CTE_CleanedTrips t
        WHERE t.requested_at < t.started_at AND t.started_at < (
            CASE
                WHEN t.completed_at IS NULL THEN GETDATE() 
                ELSE t.completed_at 
            END
        )
        
        

        EXEC sp_executesql N'
            CREATE OR ALTER VIEW silver.vw_QuarantinedTrips AS
            SELECT 
                *,
                ''Invalid Time Sequence'' AS quarantine_reason,
                GETDATE() AS quarantined_at
            FROM bronze.trips t
            WHERE NOT (t.requested_at < t.started_at AND t.started_at < (
                CASE
                    WHEN t.completed_at IS NULL THEN GETDATE() 
                    ELSE t.completed_at 
                END
            ))
        ';



        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';



        SET @batch_end_time = GETDATE();
        PRINT '=========================================='
        PRINT 'Loading Silver Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '=========================================='
    END TRY
    BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURED DURING LOADING SILVER LAYER'
        PRINT 'Error Message' + ERROR_MESSAGE();
        PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
        PRINT '=========================================='
    END CATCH
END


