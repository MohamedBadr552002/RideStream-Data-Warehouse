/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'RideStream_DWH' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas 
    within the database: 'bronze', 'silver', and 'gold'.
	
WARNING:
    Running this script will drop the entire 'RideStream_DWH' database if it exists. 
    All data in the database will be permanently deleted. Proceed with caution 
    and ensure you have proper backups before running this script.
*/

USE master;
GO

-- Drop and recreate the 'RideStream_DWH' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'RideStream_DWH')
BEGIN
    ALTER DATABASE RideStream_DWH SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE RideStream_DWH;
END;
GO

-- Create the 'RideStream_DWH' database
CREATE DATABASE RideStream_DWH
COLLATE SQL_Latin1_General_CP1_CS_AS;
GO

USE RideStream_DWH;
GO

-- Create Schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO


bronze.load_bronze_layer;
GO

