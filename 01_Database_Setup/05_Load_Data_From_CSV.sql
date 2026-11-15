USE EcommerceAnalyticsDB;
GO

-- Vérifier le nombre de lignes actuellement présentes
SELECT
    t.name AS TableName,
    SUM(p.rows) AS NombreLignes
FROM sys.tables AS t
INNER JOIN sys.partitions AS p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;
GO


/* ============================================================
   1. CHARGEMENT DE LA TABLE Cities
   Fichier source : Cities.csv
   Nombre de lignes attendu : 100
   ============================================================ */

BULK INSERT Cities
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Cities.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de villes importées
SELECT COUNT(*) AS NombreDeVilles
FROM Cities;
GO

-- Aperçu des 10 premieres villes
SELECT TOP 10 *
FROM Cities;
GO

/* ============================================================
   2. CHARGEMENT DE LA TABLE Categories
   Fichier source : Categories.csv
   Nombre de lignes attendu : 15
   ============================================================ */

BULK INSERT Categories
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Categories.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de catégories importées
SELECT COUNT(*) AS NombreDeCategories
FROM Categories;
GO

-- Aperçu des catégories importées
SELECT *
FROM Categories
ORDER BY CategoryID;
GO


/* ============================================================
   3. CHARGEMENT DE LA TABLE Suppliers
   Fichier source : Suppliers.csv
   Nombre de lignes attendu : 200
   ============================================================ */

BULK INSERT Suppliers
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Suppliers.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de fournisseurs importés
SELECT COUNT(*) AS NombreDeFournisseurs
FROM Suppliers;
GO

-- Aperçu des fournisseurs importés
SELECT TOP 10 *
FROM Suppliers
ORDER BY SupplierID;
GO


/* ============================================================
   4. CHARGEMENT DE LA TABLE Promotions
   Fichier source : Promotions.csv
   Nombre de lignes attendu : 30
   ============================================================ */

BULK INSERT Promotions
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Promotions.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de promotions importées
SELECT COUNT(*) AS NombreDePromotions
FROM Promotions;
GO

-- Aperçu des promotions importées
SELECT TOP 10 *
FROM Promotions
ORDER BY PromotionID;
GO


/* ============================================================
   5. CHARGEMENT DE LA TABLE Warehouses
   Fichier source : Warehouses.csv
   Nombre de lignes attendu : 20
   ============================================================ */

BULK INSERT Warehouses
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Warehouses.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre d'entrepôts importés
SELECT COUNT(*) AS NombreEntrepots
FROM dbo.Warehouses;
GO

-- Aperçu des entrepôts importés
SELECT TOP 10 *
FROM Warehouses
ORDER BY WarehouseID;
GO


/* ============================================================
   6. CHARGEMENT DE LA TABLE DimDate
   Fichier source : DimDate.csv
   Nombre de lignes attendu : 2 191
   ============================================================ */

BULK INSERT DimDate
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\DimDate.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de dates importées
SELECT COUNT(*) AS NombreDeDates
FROM DimDate;
GO

-- Vérification de la période couverte
SELECT
    MIN(FullDate) AS DateDebut,
    MAX(FullDate) AS DateFin
FROM DimDate;
GO

-- Aperçu des dix premières dates
SELECT TOP 10 *
FROM DimDate
ORDER BY FullDate;
GO


/* ============================================================
   7. CHARGEMENT DE LA TABLE Customers
   Fichier source : Customers.csv
   Nombre de lignes attendu : 15 000
   ============================================================ */

BULK INSERT Customers
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Customers.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de clients importés
SELECT COUNT(*) AS NombreDeClients
FROM Customers;
GO

-- Aperçu des dix premiers clients
SELECT TOP 10 *
FROM Customers
ORDER BY CustomerID;
GO


/* ============================================================
   8. CHARGEMENT DE LA TABLE Employees
   Fichier source : Employees.csv
   Nombre de lignes attendu : 100
   ============================================================ */

BULK INSERT Employees
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Employees.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre d'employés importés
SELECT COUNT(*) AS NombreEmployes
FROM Employees;
GO

-- Aperçu des dix premiers employés
SELECT TOP 10 *
FROM Employees
ORDER BY EmployeeID;
GO


/* ============================================================
   9. CHARGEMENT DE LA TABLE Products
   Fichier source : Products.csv
   Nombre de lignes attendu : 3 000
   ============================================================ */

BULK INSERT Products
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Products.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérification du nombre de produits importés
SELECT COUNT(*) AS NombreProduits
FROM Products;
GO

-- Aperçu des dix premiers produits
SELECT TOP 10 *
FROM Products
ORDER BY ProductID;
GO


/* ============================================================
   10. CHARGEMENT DE LA TABLE Orders
   Fichier source : Orders.csv
   Nombre de lignes attendu : 60 000
   ============================================================ */

BULK INSERT Orders
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Orders.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    KEEPNULLS,
    TABLOCK
);
GO

-- Vérifier le nombre de commandes importées
SELECT COUNT(*) AS NombreCommandes
FROM Orders;
GO

-- Afficher les dix premières commandes
SELECT TOP 10 *
FROM Orders
ORDER BY OrderID;
GO


/* ============================================================
   11. CHARGEMENT DE LA TABLE OrderDetails
   Fichier source : OrderDetails.csv
   Nombre de lignes attendu : 150 000
   ============================================================ */

BULK INSERT OrderDetails
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\OrderDetails.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM OrderDetails;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM OrderDetails
ORDER BY OrderDetailID;
GO


/* ============================================================
   12. CHARGEMENT DE LA TABLE Payments
   Fichier source : Payments.csv
   Nombre de lignes attendu : 65 000
   ============================================================ */

BULK INSERT Payments
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Payments.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM Payments;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM Payments
ORDER BY PaymentID;
GO


/* ============================================================
   13. CHARGEMENT DE LA TABLE Shipments
   Fichier source : Shipments.csv
   Nombre de lignes attendu : 60 000
   ============================================================ */

BULK INSERT Shipments
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Shipments.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM Shipments;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM Shipments
ORDER BY ShipmentID;
GO

/* ============================================================
   14. CHARGEMENT DE LA TABLE Returns
   Fichier source : Returns.csv
   Nombre de lignes attendu : 8 000
   ============================================================ */

BULK INSERT Returns
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Returns.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM Returns;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM Returns
ORDER BY ReturnID;
GO


/* ============================================================
   15. CHARGEMENT DE LA TABLE Inventory
   Fichier source : Inventory.csv
   Nombre de lignes attendu : 5 000
   ============================================================ */

BULK INSERT Inventory
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\Inventory.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM Inventory;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM Inventory
ORDER BY InventoryID;
GO


/* ============================================================
   16. CHARGEMENT DE LA TABLE StockMovements
   Fichier source : StockMovements.csv
   Nombre de lignes attendu : 30 000
   ============================================================ */

BULK INSERT StockMovements
FROM 'C:\Users\DELL\Desktop\Babou\SQL\SQL_project\E-commerce_Sales_Performance\02_Dataset\CSV\StockMovements.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    TABLOCK
);
GO

-- Vérifier le nombre de lignes importées
SELECT COUNT(*) AS NombreDeLignes
FROM dbo.StockMovements;

-- Afficher les 10 premières lignes
SELECT TOP 10 *
FROM dbo.StockMovements
ORDER BY MovementID;
GO