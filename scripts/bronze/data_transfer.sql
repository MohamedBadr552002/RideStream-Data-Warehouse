/*

    This script defines a stored procedure named 'load_bronze_layer' within the 'bronze' schema. The procedure is responsible for loading data into the bronze layer of the data warehouse from both a SQLite database and CSV files. It uses linked servers to connect to the SQLite database and BULK INSERT for loading data from CSV files. The procedure also includes error handling to catch and log any issues that occur during the loading process, along with timing the duration of each load operation for performance monitoring.

*/

CREATE OR ALTER PROCEDURE bronze.load_bronze_layer AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 

    BEGIN TRY
        -- Enable Ad Hoc Distributed Queries (required for OPENROWSET)
        EXEC sp_configure 'show advanced options', 1;
        RECONFIGURE;
        EXEC sp_configure 'Ad Hoc Distributed Queries', 1;
        RECONFIGURE;


        -- Drop the existing linked server
        EXEC sp_dropserver 'SQLite_Link', 'droplogins';

        -- Re-initialize with proper connection string (including file path)
        EXEC sp_addlinkedserver 
        @server = 'SQLite_Link', 
        @srvproduct = 'SQLite',
        @provider = 'MSDASQL', 
        @datasrc = 'Driver={SQLite3 ODBC Driver};Database=d:\work\Data Analysis\Projects\data-warehouse\data\rideshare.db';

        PRINT '== Link Server established Successfully ==';

        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Bronze Layer';
        PRINT '================================================';

        PRINT '------------------------------------------------';
        PRINT 'Loading Tables From SQLite Database';
        PRINT '------------------------------------------------';

        -- ------------------------------------------------------------

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.users';
        TRUNCATE TABLE bronze.users;
        PRINT '>> Inserting Data Into: bronze.users';
        -- Starting Transfer data
        INSERT INTO bronze.users(
            user_id ,
            name,
            email,
            phone,
            city,
            date_joined,
            is_driver
        )
        SELECT *
        FROM OPENROWSET('MSDASQL', 'Driver={SQLite3 ODBC Driver};Database=d:\work\Data Analysis\Projects\data-warehouse\data\rideshare.db', 'SELECT * FROM users');

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- ------------------------------------------------------------


        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.trips';
        TRUNCATE TABLE bronze.trips;
        PRINT '>> Inserting Data Into: bronze.trips';
        -- Starting Transfer data
        INSERT INTO bronze.trips(
            trip_id,
            rider_id,
            driver_id,
            pickup_location_id ,
            dropoff_location_id,
            requested_at ,
            started_at,
            completed_at ,
            status ,
            distance_km ,
            duration_mins ,
            base_fare,
            surge_multiplier ,
            total_fare ,
            payment_method 
        )
        SELECT *
        FROM OPENROWSET('MSDASQL', 'Driver={SQLite3 ODBC Driver};Database=d:\work\Data Analysis\Projects\data-warehouse\data\rideshare.db', 'SELECT * FROM trips');

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';



        -- ------------------------------------------------------------


        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.payments';
        TRUNCATE TABLE bronze.payments;
        PRINT '>> Inserting Data Into: bronze.payments';
        -- Starting Transfer data
        INSERT INTO bronze.payments(
            payment_id,
            trip_id,
            amount,
            method,
            status,
            paid_at
        )
        SELECT *
        FROM OPENROWSET('MSDASQL', 'Driver={SQLite3 ODBC Driver};Database=d:\work\Data Analysis\Projects\data-warehouse\data\rideshare.db', 'SELECT * FROM payments');

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- ------------------------------------------------------------

        PRINT '------------------------------------------------';
        PRINT 'Loading Tables From CSV Files';
        PRINT '------------------------------------------------';

        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.riders';
        TRUNCATE TABLE bronze.riders;
        PRINT '>> Inserting Data Into: bronze.riders';

        BULK INSERT bronze.riders
        FROM 'd:\work\Data Analysis\Projects\data-warehouse\data\riders.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '\n',
            FIELDQUOTE = '"',
            TABLOCK
        );

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- ------------------------------------------------------------
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.reviews';
        TRUNCATE TABLE bronze.reviews;
        PRINT '>> Inserting Data Into: bronze.reviews';

        BULK INSERT bronze.reviews
        FROM 'd:\work\Data Analysis\Projects\data-warehouse\data\reviews.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '\n',
            FIELDQUOTE = '"',
            TABLOCK
        );

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- ------------------------------------------------------------
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.locations';
        TRUNCATE TABLE bronze.locations;
        PRINT '>> Inserting Data Into: bronze.locations';

        BULK INSERT bronze.locations
        FROM 'd:\work\Data Analysis\Projects\data-warehouse\data\locations.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '\n',
            FIELDQUOTE = '"',
            TABLOCK
        );

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- ------------------------------------------------------------
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.drivers';
        TRUNCATE TABLE bronze.drivers;
        PRINT '>> Inserting Data Into: bronze.drivers';

        BULK INSERT bronze.drivers
        FROM 'd:\work\Data Analysis\Projects\data-warehouse\data\drivers.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '\n',
            FIELDQUOTE = '"',
            TABLOCK
        );

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';


        -- ------------------------------------------------------------
        SET @start_time = GETDATE();
        PRINT '>> Truncating Table: bronze.cancellations';
        TRUNCATE TABLE bronze.cancellations;
        PRINT '>> Inserting Data Into: bronze.cancellations';

        BULK INSERT bronze.cancellations
        FROM 'd:\work\Data Analysis\Projects\data-warehouse\data\cancellations.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '\n',
            FIELDQUOTE = '"',
            TABLOCK
        );

        SET @end_time = GETDATE();
        PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds';
        PRINT '>> -------------';

        -- ------------------------------------------------------------
        SET @batch_end_time = GETDATE();
        PRINT '=========================================='
        PRINT 'Loading Bronze Layer is Completed';
        PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '=========================================='    

    END TRY
    BEGIN CATCH
        PRINT '=========================================='
        PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
        PRINT 'Error Message' + ERROR_MESSAGE();
        PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
        PRINT '=========================================='
    END CATCH
END