
USE EcommerceAnalyticsDB;
GO
SELECT DB_NAME() AS BaseDeDonneesActive;

/* =============================================
	 1. INDEX SUR LES CLÉS ÉTRANGÈRES
	 ============================================= */

-- Table Customers
CREATE NONCLUSTERED INDEX IX_Customers_CityID
ON Customers (CityID);
GO

-- Table Products
CREATE NONCLUSTERED INDEX IX_Products_CategoryID
ON Products (CategoryID);
GO

CREATE NONCLUSTERED INDEX IX_Products_SupplierID
ON Products (SupplierID);
GO

-- Table Employees
CREATE NONCLUSTERED INDEX IX_Employees_ManagerID
ON Employees (ManagerID);
GO

-- Table Orders
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON Orders (CustomerID);
GO

CREATE NONCLUSTERED INDEX IX_Orders_EmployeeID
ON Orders (EmployeeID);
GO

CREATE NONCLUSTERED INDEX IX_Orders_PromotionID
ON Orders (PromotionID);
GO

CREATE NONCLUSTERED INDEX IX_Orders_ShippingCityID
ON Orders (ShippingCityID);
GO

-- Table OrderDetails
CREATE NONCLUSTERED INDEX IX_OrderDetails_OrderID
ON OrderDetails (OrderID);
GO

CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID
ON OrderDetails (ProductID);
GO

-- Table Payments
CREATE NONCLUSTERED INDEX IX_Payments_OrderID
ON Payments (OrderID);
GO

-- Table Shipments
CREATE NONCLUSTERED INDEX IX_Shipments_OrderID
ON Shipments (OrderID);
GO

-- Table Returns
CREATE NONCLUSTERED INDEX IX_Returns_OrderDetailID
ON Returns (OrderDetailID);
GO

-- Table Inventory
CREATE NONCLUSTERED INDEX IX_Inventory_WarehouseID
ON Inventory (WarehouseID);
GO

-- Table StockMovements
CREATE NONCLUSTERED INDEX IX_StockMovements_ProductID
ON StockMovements (ProductID);
GO

CREATE NONCLUSTERED INDEX IX_StockMovements_WarehouseID
ON StockMovements (WarehouseID);
GO


-- Afficher les index créés dans la base de données
SELECT
    t.name AS NomTable,
    i.name AS NomIndex,
    i.type_desc AS TypeIndex
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
WHERE i.name LIKE 'IX_%'
ORDER BY t.name, i.name;



/* =============================================
     2. INDEX COMPOSITES
     ============================================= */

-- Recherche des commandes d'un client par date
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate
ON Orders (CustomerID, OrderDate);
GO

-- Analyse des commandes par statut et date
CREATE NONCLUSTERED INDEX IX_Orders_OrderStatus_OrderDate
ON Orders (OrderStatus, OrderDate);
GO

-- Analyse des produits vendus dans les commandes
CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID_OrderID
ON OrderDetails (ProductID, OrderID);
GO

-- Analyse des paiements par statut et date
CREATE NONCLUSTERED INDEX IX_Payments_PaymentStatus_PaymentDate
ON Payments (PaymentStatus, PaymentDate);
GO

-- Analyse des mouvements de stock par produit et date
CREATE NONCLUSTERED INDEX IX_StockMovements_ProductID_MovementDate
ON StockMovements (ProductID, MovementDate);
GO

-- Analyse des expéditions par statut et date
CREATE NONCLUSTERED INDEX IX_Shipments_ShipmentStatus_ShippingDate
ON Shipments (ShipmentStatus, ShippingDate);
GO



-- Afficher les index composites de la base de données
SELECT
    t.name AS NomTable,
    i.name AS NomIndex,
    STRING_AGG(c.name, ', ')
        WITHIN GROUP (ORDER BY ic.key_ordinal) AS ColonnesIndexees
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
INNER JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id
INNER JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE i.name LIKE 'IX_%'
    AND i.is_hypothetical = 0
    AND ic.key_ordinal > 0
GROUP BY t.name, i.name
HAVING COUNT(*) > 1
ORDER BY t.name, i.name;



/* =============================================
     3. INDEX AVEC COLONNES INCLUDE
     ============================================= */

-- Optimiser la recherche des commandes par client
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_Include
ON Orders (CustomerID)
INCLUDE (OrderDate, OrderStatus, EmployeeID);
GO

-- Optimiser l'analyse des ventes par produit
CREATE NONCLUSTERED INDEX IX_OrderDetails_ProductID_Include
ON OrderDetails (ProductID)
INCLUDE (Quantity, UnitPrice, Discount);
GO

-- Optimiser l'analyse des paiements par commande
CREATE NONCLUSTERED INDEX IX_Payments_OrderID_Include
ON Payments (OrderID)
INCLUDE (PaymentDate, PaymentAmount, PaymentStatus);
GO

-- Optimiser l'analyse des expéditions par commande
CREATE NONCLUSTERED INDEX IX_Shipments_OrderID_Include
ON Shipments (OrderID)
INCLUDE (ShippingDate, DeliveryDate, ShippingCost);
GO

-- Optimiser l'analyse des mouvements de stock
CREATE NONCLUSTERED INDEX IX_StockMovements_ProductID_Include
ON StockMovements (ProductID)
INCLUDE (MovementDate, MovementType, Quantity);
GO


-- Vérifier les cinq index avec colonnes incluses
SELECT
    t.name AS NomTable,
    i.name AS NomIndex,
    c.name AS NomColonne,
    CASE
        WHEN ic.is_included_column = 1
            THEN 'Colonne incluse'
        ELSE 'Colonne clé'
    END AS TypeColonne
FROM sys.indexes i
INNER JOIN sys.tables t
    ON i.object_id = t.object_id
INNER JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id
INNER JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE i.name LIKE '%Include%'
ORDER BY t.name, i.name, ic.index_column_id;


-- Suppression des index redondants

DROP INDEX IX_OrderDetails_ProductID
ON dbo.OrderDetails;
GO

DROP INDEX IX_Orders_CustomerID
ON dbo.Orders;
GO

DROP INDEX IX_StockMovements_ProductID
ON dbo.StockMovements;
GO


