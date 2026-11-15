
/*==========================================
    PROJET: ECOMMERCE BUSINESS INTELLIGENCE
    DATABASE: EcommerceAnalyticsDB
 ==========================================*/
 
USE master;
GO

ALTER DATABASE EcommerceAnalyticsDB
SET SINGLE_USER
WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE EcommerceAnalyticsDB;
GO

-- Create database
IF DB_ID('EcommerceAnalyticsDB') IS NULL
BEGIN
    CREATE DATABASE EcommerceAnalyticsDB;
END;
GO

-- Select database
USE EcommerceAnalyticsDB;
GO

-- Verify database
SELECT
    name AS DatabaseName,
    database_id,
    create_date
FROM sys.databases
WHERE name = 'EcommerceAnalyticsDB';
GO

