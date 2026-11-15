USE EcommerceAnalyticsDB;
GO

USE EcommerceAnalyticsDB;
GO

-- Afficher la structure complète des 16 tables
SELECT
    TABLE_NAME AS NomTable,
    COLUMN_NAME AS NomColonne,
    DATA_TYPE AS TypeDonnee,
    CHARACTER_MAXIMUM_LENGTH AS LongueurMax,
    IS_NULLABLE AS AccepteNull,
    COLUMN_DEFAULT AS ValeurParDefaut
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- Vérifier la précision et l'échelle des colonnes numériques
SELECT
    TABLE_NAME AS NomTable,
    COLUMN_NAME AS NomColonne,
    DATA_TYPE AS TypeDonnee,
    NUMERIC_PRECISION AS Precision,
    NUMERIC_SCALE AS Echelle
FROM INFORMATION_SCHEMA.COLUMNS
WHERE DATA_TYPE IN ('decimal', 'numeric')
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- Vérifier le nombre de lignes dans les 16 tables
SELECT
    t.name AS NomTable,
    SUM(p.rows) AS NombreDeLignes
FROM sys.tables t
INNER JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;


-- Lister toutes les clés étrangères de la base de données

SELECT
    fk.name AS NomContrainte,
    OBJECT_NAME(fk.parent_object_id) AS TableSource,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS ColonneSource,
    OBJECT_NAME(fk.referenced_object_id) AS TableReferencee,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS ColonneReferencee
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY TableSource, NomContrainte;


-- Vérifier que toutes les clés étrangères sont activées et approuvées

SELECT
    name AS NomContrainte,
    OBJECT_NAME(parent_object_id) AS TableSource,
    is_disabled AS Desactivee,
    is_not_trusted AS NonVerifiee
FROM sys.foreign_keys
ORDER BY TableSource, name;



-- Vérifier les références orphelines dans les tables liées

SELECT 'Customers.CityID' AS Relation, COUNT(*) AS Anomalies
FROM dbo.Customers c
LEFT JOIN dbo.Cities ci ON c.CityID = ci.CityID
WHERE c.CityID IS NOT NULL AND ci.CityID IS NULL

UNION ALL

SELECT 'Employees.ManagerID', COUNT(*)
FROM dbo.Employees e
LEFT JOIN dbo.Employees m ON e.ManagerID = m.EmployeeID
WHERE e.ManagerID IS NOT NULL AND m.EmployeeID IS NULL

UNION ALL

SELECT 'Inventory.ProductID', COUNT(*)
FROM dbo.Inventory i
LEFT JOIN dbo.Products p ON i.ProductID = p.ProductID
WHERE p.ProductID IS NULL

UNION ALL

SELECT 'Inventory.WarehouseID', COUNT(*)
FROM dbo.Inventory i
LEFT JOIN dbo.Warehouses w ON i.WarehouseID = w.WarehouseID
WHERE w.WarehouseID IS NULL

UNION ALL

SELECT 'OrderDetails.OrderID', COUNT(*)
FROM dbo.OrderDetails od
LEFT JOIN dbo.Orders o ON od.OrderID = o.OrderID
WHERE o.OrderID IS NULL

UNION ALL

SELECT 'OrderDetails.ProductID', COUNT(*)
FROM dbo.OrderDetails od
LEFT JOIN dbo.Products p ON od.ProductID = p.ProductID
WHERE p.ProductID IS NULL

UNION ALL

SELECT 'Orders.ShippingCityID', COUNT(*)
FROM dbo.Orders o
LEFT JOIN dbo.Cities c ON o.ShippingCityID = c.CityID
WHERE c.CityID IS NULL

UNION ALL

SELECT 'Orders.CustomerID', COUNT(*)
FROM dbo.Orders o
LEFT JOIN dbo.Customers c ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL

UNION ALL

SELECT 'Orders.EmployeeID', COUNT(*)
FROM dbo.Orders o
LEFT JOIN dbo.Employees e ON o.EmployeeID = e.EmployeeID
WHERE e.EmployeeID IS NULL

UNION ALL

SELECT 'Orders.PromotionID', COUNT(*)
FROM dbo.Orders o
LEFT JOIN dbo.Promotions p ON o.PromotionID = p.PromotionID
WHERE o.PromotionID IS NOT NULL AND p.PromotionID IS NULL

UNION ALL

SELECT 'Payments.OrderID', COUNT(*)
FROM dbo.Payments p
LEFT JOIN dbo.Orders o ON p.OrderID = o.OrderID
WHERE o.OrderID IS NULL

UNION ALL

SELECT 'Products.CategoryID', COUNT(*)
FROM dbo.Products p
LEFT JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
WHERE c.CategoryID IS NULL

UNION ALL

SELECT 'Products.SupplierID', COUNT(*)
FROM dbo.Products p
LEFT JOIN dbo.Suppliers s ON p.SupplierID = s.SupplierID
WHERE s.SupplierID IS NULL

UNION ALL

SELECT 'Returns.OrderDetailID', COUNT(*)
FROM dbo.Returns r
LEFT JOIN dbo.OrderDetails od ON r.OrderDetailID = od.OrderDetailID
WHERE od.OrderDetailID IS NULL

UNION ALL

SELECT 'Shipments.OrderID', COUNT(*)
FROM dbo.Shipments s
LEFT JOIN dbo.Orders o ON s.OrderID = o.OrderID
WHERE o.OrderID IS NULL

UNION ALL

SELECT 'StockMovements.ProductID', COUNT(*)
FROM dbo.StockMovements sm
LEFT JOIN dbo.Products p ON sm.ProductID = p.ProductID
WHERE p.ProductID IS NULL

UNION ALL

SELECT 'StockMovements.WarehouseID', COUNT(*)
FROM dbo.StockMovements sm
LEFT JOIN dbo.Warehouses w ON sm.WarehouseID = w.WarehouseID
WHERE w.WarehouseID IS NULL

UNION ALL

SELECT 'Warehouses.CityID', COUNT(*)
FROM dbo.Warehouses w
LEFT JOIN dbo.Cities c ON w.CityID = c.CityID
WHERE c.CityID IS NULL;


-- Approuver les clés étrangères
-- Customers
ALTER TABLE dbo.Customers
WITH CHECK CHECK CONSTRAINT FK_Customers_Cities;

-- Employees
ALTER TABLE dbo.Employees
WITH CHECK CHECK CONSTRAINT FK_Employees_Manager;

-- Inventory
ALTER TABLE dbo.Inventory
WITH CHECK CHECK CONSTRAINT FK_Inventory_Products;

ALTER TABLE dbo.Inventory
WITH CHECK CHECK CONSTRAINT FK_Inventory_Warehouses;

-- OrderDetails
ALTER TABLE dbo.OrderDetails
WITH CHECK CHECK CONSTRAINT FK_OrderDetails_Orders;

ALTER TABLE dbo.OrderDetails
WITH CHECK CHECK CONSTRAINT FK_OrderDetails_Products;

-- Orders
ALTER TABLE dbo.Orders
WITH CHECK CHECK CONSTRAINT FK_Orders_Cities;

ALTER TABLE dbo.Orders
WITH CHECK CHECK CONSTRAINT FK_Orders_Customers;

ALTER TABLE dbo.Orders
WITH CHECK CHECK CONSTRAINT FK_Orders_Employees;

ALTER TABLE dbo.Orders
WITH CHECK CHECK CONSTRAINT FK_Orders_Promotions;

-- Payments
ALTER TABLE dbo.Payments
WITH CHECK CHECK CONSTRAINT FK_Payments_Orders;

-- Products
ALTER TABLE dbo.Products
WITH CHECK CHECK CONSTRAINT FK_Products_Categories;

ALTER TABLE dbo.Products
WITH CHECK CHECK CONSTRAINT FK_Products_Suppliers;

-- Returns
ALTER TABLE dbo.Returns
WITH CHECK CHECK CONSTRAINT FK_Returns_OrderDetails;

-- Shipments
ALTER TABLE dbo.Shipments
WITH CHECK CHECK CONSTRAINT FK_Shipments_Orders;

-- StockMovements
ALTER TABLE dbo.StockMovements
WITH CHECK CHECK CONSTRAINT FK_StockMovements_Products;

ALTER TABLE dbo.StockMovements
WITH CHECK CHECK CONSTRAINT FK_StockMovements_Warehouses;

-- Warehouses
ALTER TABLE dbo.Warehouses
WITH CHECK CHECK CONSTRAINT FK_Warehouses_Cities;



-- Vérifier que toutes les clés étrangères sont activées et approuvées
SELECT
    name AS NomContrainte,
    OBJECT_NAME(parent_object_id) AS TableSource,
    is_disabled AS Desactivee,
    is_not_trusted AS NonVerifiee
FROM sys.foreign_keys
ORDER BY TableSource, name;


-- Vérifier les commandes sans aucune ligne de détail
SELECT
    COUNT(*) AS NombreCommandesSansDetail
FROM dbo.Orders o
LEFT JOIN dbo.OrderDetails od
    ON o.OrderID = od.OrderID
WHERE od.OrderID IS NULL;


-- Examiner les valeurs de remise
SELECT
    Discount,
    COUNT(*) AS NombreLignes
FROM dbo.OrderDetails
GROUP BY Discount
ORDER BY Discount;