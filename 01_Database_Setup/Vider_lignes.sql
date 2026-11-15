USE EcommerceAnalyticsDB;
GO

BEGIN TRANSACTION;

-- 1. Supprimer les tables dépendantes des commandes
DELETE FROM dbo.StockMovements;
DELETE FROM dbo.Inventory;
DELETE FROM dbo.Returns;
DELETE FROM dbo.Shipments;
DELETE FROM dbo.Payments;
DELETE FROM dbo.OrderDetails;

-- 2. Supprimer les commandes
DELETE FROM dbo.Orders;

-- 3. Supprimer les tables dépendantes des produits et employés
DELETE FROM dbo.Products;
DELETE FROM dbo.Employees;

-- 4. Supprimer les clients
DELETE FROM dbo.Customers;

-- 5. Supprimer les tables de référence
DELETE FROM dbo.Warehouses;
DELETE FROM dbo.Promotions;
DELETE FROM dbo.Suppliers;
DELETE FROM dbo.Categories;
DELETE FROM dbo.Cities;
DELETE FROM dbo.DimDate;

COMMIT TRANSACTION;
GO