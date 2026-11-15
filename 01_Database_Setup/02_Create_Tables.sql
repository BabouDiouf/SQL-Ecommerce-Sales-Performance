
USE EcommerceAnalyticsDB;
GO

/* =============================================
    1. TABLE CITIES
    ============================================= */

CREATE TABLE Cities (
    CityID INT PRIMARY KEY,
    CityName NVARCHAR(100) NOT NULL,
    Region NVARCHAR(100) NOT NULL,
    Country NVARCHAR(100) NOT NULL
);
GO

/* ============================================
     2. TABLE CUSTOMERS
    ============================================= */

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Gender VARCHAR(20) NULL,
    BirthDate DATE NULL,
    RegistrationDate DATE NOT NULL,
    CityID INT NOT NULL,
    CustomerSegment VARCHAR(30) NULL,

    CONSTRAINT FK_Customers_Cities
        FOREIGN KEY (CityID)
        REFERENCES Cities(CityID)
);
GO

/* =============================================
   3. TABLE CATEGORIES
 ============================================= */

CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE,
    Department NVARCHAR(100) NOT NULL
);
GO

/* =============================================
     4. TABLE SUPPLIERS
     ============================================= */

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    SupplierName NVARCHAR(150) NOT NULL,
    Country NVARCHAR(100) NOT NULL,
    ContactEmail NVARCHAR(150) NULL
);
GO

/* =============================================
     5. TABLE PRODUCTS
 ============================================= */

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName NVARCHAR(150) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    UnitCost DECIMAL(10,2) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    LaunchDate DATE NOT NULL,
    IsActive BIT NOT NULL,
    StockQuantity INT NOT NULL,
    ReorderLevel INT NOT NULL,

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID),

    CONSTRAINT FK_Products_Suppliers
        FOREIGN KEY (SupplierID)
        REFERENCES Suppliers(SupplierID)
    
);
GO

/* =============================================
     6. TABLE EMPLOYEES
     ============================================= */

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName NVARCHAR(120) NOT NULL,
    Department NVARCHAR(100) NOT NULL,
    HireDate DATE NOT NULL,
    ManagerID INT NULL,
    
    CONSTRAINT FK_Employees_Manager
        FOREIGN KEY (ManagerID)
        REFERENCES Employees(EmployeeID)
);
GO

/* =============================================
     7. TABLE PROMOTIONS
     ============================================= */

CREATE TABLE Promotions (
    PromotionID INT PRIMARY KEY,
    PromotionName NVARCHAR(120) NOT NULL,
    DiscountRate DECIMAL(5,2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL

);
GO

/* =============================================
     8. TABLE WAREHOUSES
     ============================================= */

CREATE TABLE Warehouses (
    WarehouseID INT PRIMARY KEY,
    WarehouseName NVARCHAR(120) NOT NULL,
    CityID INT NOT NULL,
    Capacity INT NOT NULL,

    CONSTRAINT FK_Warehouses_Cities
        FOREIGN KEY (CityID)
        REFERENCES Cities(CityID)
);
GO

/* =============================================
     9. TABLE ORDERS
     ============================================= */

CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    EmployeeID INT NOT NULL,
    OrderDate DATETIME2 NOT NULL,
    OrderStatus VARCHAR(30) NOT NULL,
    ShippingCityID INT NOT NULL,
    PromotionID INT NULL,

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_Orders_Employees
        FOREIGN KEY (EmployeeID)
        REFERENCES Employees(EmployeeID),

    CONSTRAINT FK_Orders_Cities
        FOREIGN KEY (ShippingCityID)
        REFERENCES Cities(CityID),

    CONSTRAINT FK_Orders_Promotions
        FOREIGN KEY (PromotionID)
        REFERENCES Promotions(PromotionID)
);
GO

/* =============================================
     10. TABLE ORDERDETAILS
     ============================================= */

CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(12,2) NOT NULL,
    Discount DECIMAL(5,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID)
);
GO

/* =============================================
     11. TABLE PAYMENTS
     ============================================= */

CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    PaymentDate DATETIME2 NOT NULL,
    PaymentMethod VARCHAR(30) NOT NULL,
    PaymentAmount DECIMAL(12,2) NOT NULL,
    PaymentStatus VARCHAR(30) NOT NULL,

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID)
);
GO

/* =============================================
     12. TABLE SHIPMENTS
     ============================================= */

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    ShippingDate DATE NULL,
    DeliveryDate DATE NULL,
    Carrier NVARCHAR(100) NOT NULL, -- Transporteur
    ShippingCost DECIMAL(12,2) NOT NULL,
    ShipmentStatus VARCHAR(30) NOT NULL,
 
    CONSTRAINT FK_Shipments_Orders
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)

);
GO

/* =============================================
     13. TABLE RETURNS
     ============================================= */

CREATE TABLE Returns (
    ReturnID INT PRIMARY KEY,
    OrderDetailID INT NOT NULL,
    ReturnDate DATE NOT NULL,
    ReturnQuantity INT NOT NULL,
    ReturnReason NVARCHAR(150) NOT NULL,
    RefundAmount DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_Returns_OrderDetails
        FOREIGN KEY (OrderDetailID)
        REFERENCES OrderDetails(OrderDetailID)

);
GO

/* =============================================
     14. TABLE INVENTORY
     ============================================= */

CREATE TABLE Inventory (
    InventoryID INT PRIMARY KEY,
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    StockQuantity INT NOT NULL,
    ReorderLevel INT NOT NULL,  -- Réapprovisionnement
    LastUpdated DATETIME2 NOT NULL,

    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_Inventory_Warehouses
        FOREIGN KEY (WarehouseID)
        REFERENCES Warehouses(WarehouseID)
);
GO

/* =============================================
     15. TABLE STOCKMOVEMENTS
     ============================================= */

CREATE TABLE StockMovements (
    MovementID BIGINT PRIMARY KEY,
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    MovementDate DATETIME2 NOT NULL,
    MovementType VARCHAR(20) NOT NULL,
    Quantity INT NOT NULL,
    ReferenceID INT NULL,

    CONSTRAINT FK_StockMovements_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT FK_StockMovements_Warehouses
        FOREIGN KEY (WarehouseID)
        REFERENCES Warehouses(WarehouseID)
);
GO

/* =============================================
     16. TABLE DIMDATE
     ============================================= */

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    [Day] TINYINT NOT NULL,
    [Month] TINYINT NOT NULL,
    MonthName NVARCHAR(20) NOT NULL,
    [Quarter] TINYINT NOT NULL,
    [Year] SMALLINT NOT NULL,
    WeekNumber TINYINT NOT NULL,
    IsWeekend BIT NOT NULL
);
GO

-- Vérification du nombre et des noms des tables
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Vérification du nombre total de tables
SELECT COUNT(*) AS TotalTables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
