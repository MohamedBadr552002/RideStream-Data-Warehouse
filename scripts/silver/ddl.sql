/*
    This script creates the necessary tables in the 'silver' schema for the cleaned and transformed data. It checks for the existence of each table and drops it if it already exists before creating a new one. The tables in the silver layer are designed to store data that has been cleaned, standardized, and transformed from the raw bronze layer, making it ready for analysis and reporting.

*/


-- Schema Creation

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');




IF OBJECT_ID('silver.users', 'U') IS NOT NULL
	DROP TABLE silver.users;


CREATE TABLE silver.users(

	user_id INT,
	name VARCHAR(50),
	email VARCHAR(50),
	phone VARCHAR(50),
	city VARCHAR(30),
	date_joined DATE,
	is_driver VARCHAR(5)
	

);


IF OBJECT_ID('silver.trips', 'U') IS NOT NULL
	DROP TABLE silver.trips;


CREATE TABLE silver.trips(

	trip_id INT,
	rider_id INT,
	driver_id INT,
	pickup_location_id INT,
	dropoff_location_id INT,
    status VARCHAR(20),
	requested_at DATETIME,
	started_at DATETIME,
	completed_at DATETIME,
	distance_km REAL,
	duration_time TIME,
	base_fare REAL,
	surge_multiplier REAL,
	total_fare REAL
	
);



IF OBJECT_ID('silver.payments', 'U') IS NOT NULL
	DROP TABLE silver.payments;


CREATE TABLE silver.payments(

	payment_id INT,
	trip_id INT,
	payment_method VARCHAR(30),
	status VARCHAR(30),
	amount REAL,
	payment_date DATETIME
	
);


IF OBJECT_ID('silver.riders', 'U') IS NOT NULL
	DROP TABLE silver.riders;


CREATE TABLE silver.riders(

	rider_id INT,
	user_id INT,
	rating REAL,
	total_trips INT,
	created_at DATETIME
	
);


IF OBJECT_ID('silver.reviews', 'U') IS NOT NULL
	DROP TABLE silver.reviews;


CREATE TABLE silver.reviews(

	review_id INT,
	trip_id INT,
	reviewer_id INT,
	reviewee_id INT,
	rating INT,
	comment TEXT,
	reviewed_at DATETIME
		

);



IF OBJECT_ID('silver.locations', 'U') IS NOT NULL
	DROP TABLE silver.locations;


CREATE TABLE silver.locations(

	location_id INT,
	zone_name VARCHAR(50),
	city VARCHAR(50),
	latitude REAL,
	longitude REAL,
	zone_type VARCHAR(50)
		
);

IF OBJECT_ID('silver.drivers', 'U') IS NOT NULL
	DROP TABLE silver.drivers;


CREATE TABLE silver.drivers(

	driver_id INT,
	user_id INT,
	vehicle_make VARCHAR(50),
	vehicle_model VARCHAR(50),
	vehicle_year INT,
	license_plate VARCHAR(50),
	rating REAL,
	join_date DATE,
	is_active VARCHAR(5)
		
);


IF OBJECT_ID('silver.cancellations', 'U') IS NOT NULL
	DROP TABLE silver.cancellations;


CREATE TABLE silver.cancellations(

	cancel_id INT,
	trip_id INT,
	cancelled_by VARCHAR(50),
	reason VARCHAR(50),
	cancelled_at DATETIME

		
);

PRINT '>> Silver Layer Tables Created Successfully';
