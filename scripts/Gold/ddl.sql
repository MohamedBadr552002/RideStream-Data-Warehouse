/*
    DDL Script for Gold Layer Tables, including surrogate keys and necessary columns for analytics.
    This script creates the following tables in the 'gold' schema:
    1. gold.trips: Contains detailed information about each trip, including surrogate key, trip details, and fare information.
    2. gold.payments: Contains payment details for each trip, including surrogate key,
         payment method, status, and amount.
    3. gold.riders: Contains rider information, including surrogate key, personal details, and rating.
    4. gold.reviews: Contains reviews for each trip, including surrogate key, rating, and comments.
    5. gold.locations: Contains location details, including surrogate key, zone information, and coordinates.
    6. gold.drivers: Contains driver information, including surrogate key, personal details, vehicle information, and rating.
    7. gold.cancellations: Contains cancellation details, including surrogate key, trip ID, cancellation reason, and timestamp.
    Note: This script drops existing tables in the 'gold' schema before creating new ones. 
    Ensure that you have backups of any important data before running this script.
*/


-- Schema Creation

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');


-- Drop tables in dependency order (dependent tables first)
IF OBJECT_ID('gold.fact_payments', 'U') IS NOT NULL
	DROP TABLE gold.fact_payments;

IF OBJECT_ID('gold.fact_reviews', 'U') IS NOT NULL
	DROP TABLE gold.fact_reviews;

IF OBJECT_ID('gold.dim_cancellations', 'U') IS NOT NULL
	DROP TABLE gold.dim_cancellations;

IF OBJECT_ID('gold.fact_trips', 'U') IS NOT NULL
	DROP TABLE gold.fact_trips;

IF OBJECT_ID('gold.dim_riders', 'U') IS NOT NULL
	DROP TABLE gold.dim_riders;

IF OBJECT_ID('gold.dim_drivers', 'U') IS NOT NULL
	DROP TABLE gold.dim_drivers;

IF OBJECT_ID('gold.dim_locations', 'U') IS NOT NULL
	DROP TABLE gold.dim_locations;


CREATE TABLE gold.dim_riders(
    rider_key INT  PRIMARY KEY,
	rider_id INT,
	name VARCHAR(50),
	email VARCHAR(50),
	phone VARCHAR(50),
	city VARCHAR(30),
	rating REAL,
	total_trips INT,
	created_at DATETIME
	
);





IF OBJECT_ID('gold.dim_locations', 'U') IS NOT NULL
	DROP TABLE gold.dim_locations;


CREATE TABLE gold.dim_locations(

    location_key INT PRIMARY KEY,
	location_id INT,
	zone_name VARCHAR(50),
	city VARCHAR(50),
	latitude REAL,
	longitude REAL,
	zone_type VARCHAR(50)
		
);


CREATE TABLE gold.dim_drivers(

    driver_key INT PRIMARY KEY,
	driver_id INT,
	name VARCHAR(50),
	email VARCHAR(50),
	phone VARCHAR(50),
	city VARCHAR(30),
	vehicle_make VARCHAR(50),
	vehicle_model VARCHAR(50),
	vehicle_year INT,
	license_plate VARCHAR(50),
	rating REAL,
	join_date DATE,
	is_active VARCHAR(5)
		
);


CREATE TABLE gold.fact_trips(

    trip_key INT PRIMARY KEY, -- Surrogate key
	trip_id INT,
	rider_id INT FOREIGN KEY REFERENCES gold.dim_riders(rider_key),
	driver_id INT FOREIGN KEY REFERENCES gold.dim_drivers(driver_key),
	pickup_location_id INT FOREIGN KEY REFERENCES gold.dim_locations(location_key),
	dropoff_location_id INT FOREIGN KEY REFERENCES gold.dim_locations(location_key),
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


CREATE TABLE gold.fact_payments(

    payment_key INT PRIMARY KEY,
	payment_id INT,
	trip_id INT FOREIGN KEY REFERENCES gold.fact_trips(trip_key),
	payment_method VARCHAR(30),
	status VARCHAR(30),
	amount REAL,
	payment_date DATETIME
	
);




IF OBJECT_ID('gold.fact_reviews', 'U') IS NOT NULL
	DROP TABLE gold.fact_reviews;


CREATE TABLE gold.fact_reviews(

    review_key INT PRIMARY KEY,
	review_id INT,
	trip_id INT FOREIGN KEY REFERENCES gold.fact_trips(trip_key),
	rating INT,
	comment TEXT,
	reviewed_at DATETIME

);

IF OBJECT_ID('gold.dim_cancellations', 'U') IS NOT NULL
	DROP TABLE gold.dim_cancellations;


CREATE TABLE gold.dim_cancellations(
    cancel_key INT PRIMARY KEY,
	cancel_id INT,
	trip_id INT FOREIGN KEY REFERENCES gold.fact_trips(trip_key),
	cancelled_by VARCHAR(50),
	reason VARCHAR(50),
	cancelled_at DATETIME

		
);

PRINT '>> gold Layer Tables Created Successfully';
