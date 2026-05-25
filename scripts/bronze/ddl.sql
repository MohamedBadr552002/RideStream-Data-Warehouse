/*
    This script creates the necessary tables in the 'bronze' schema for both SQLite and CSV data sources. It checks for the existence of each table and drops it if it already exists before creating a new one. The tables are designed to store raw data as ingested from the respective sources, without any transformations or cleaning applied at this stage.

*/


-- Schema Creation

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');


-- Craete Tables for source 1 (SQLite)

IF OBJECT_ID('bronze.users', 'U') IS NOT NULL
	DROP TABLE bronze.users;


CREATE TABLE bronze.users(

	user_id INT,
	name VARCHAR(50),
	email VARCHAR(50),
	phone VARCHAR(50),
	city VARCHAR(30),
	date_joined DATE,
	is_driver INT
	

);


IF OBJECT_ID('bronze.trips', 'U') IS NOT NULL
	DROP TABLE bronze.trips;


CREATE TABLE bronze.trips(

	trip_id INT,
	rider_id INT,
	driver_id INT,
	pickup_location_id INT,
	dropoff_location_id INT,
	requested_at DATETIME,
	started_at DATETIME,
	completed_at DATETIME,
	status VARCHAR(20),
	distance_km REAL,
	duration_mins INT,
	base_fare REAL,
	surge_multiplier REAL,
	total_fare REAL,
	payment_method VARCHAR(30)
	
	
);


IF OBJECT_ID('bronze.payments', 'U') IS NOT NULL
	DROP TABLE bronze.payments;


CREATE TABLE bronze.payments(

	payment_id INT,
	trip_id INT,
	amount REAL,
	method VARCHAR(30),
	status VARCHAR(30),
	paid_at DATETIME
	
	
);

PRINT '>> SQLite tables Created successfully';


-- Craete Tables for source 2 CSV files

IF OBJECT_ID('bronze.riders', 'U') IS NOT NULL
	DROP TABLE bronze.riders;


CREATE TABLE bronze.riders(

	rider_id INT,
	user_id INT,
	rating REAL,
	total_trips INT,
	created_at VARCHAR(50)
	
	

);


IF OBJECT_ID('bronze.reviews', 'U') IS NOT NULL
	DROP TABLE bronze.reviews;


CREATE TABLE bronze.reviews(

	review_id INT,
	trip_id INT,
	reviewer_id INT,
	reviewee_id INT,
	rating INT,
	comment TEXT,
	reviewed_at VARCHAR(50)
		

);



IF OBJECT_ID('bronze.locations', 'U') IS NOT NULL
	DROP TABLE bronze.locations;


CREATE TABLE bronze.locations(

	location_id INT,
	zone_name VARCHAR(50),
	city VARCHAR(50),
	latitude REAL,
	longitude REAL,
	zone_type VARCHAR(50)
		
);

IF OBJECT_ID('bronze.drivers', 'U') IS NOT NULL
	DROP TABLE bronze.drivers;


CREATE TABLE bronze.drivers(

	driver_id INT,
	user_id INT,
	vehicle_make VARCHAR(50),
	vehicle_model VARCHAR(50),
	vehicle_year INT,
	license_plate VARCHAR(50),
	rating REAL,
	join_date VARCHAR(50),
	is_active INT
		
);


IF OBJECT_ID('bronze.cancellations', 'U') IS NOT NULL
	DROP TABLE bronze.cancellations;


CREATE TABLE bronze.cancellations(

	cancel_id INT,
	trip_id INT,
	cancelled_by VARCHAR(50),
	reason VARCHAR(50),
	cancelled_at VARCHAR(50)

		
);

PRINT '>> CSV tables Created successfully';
