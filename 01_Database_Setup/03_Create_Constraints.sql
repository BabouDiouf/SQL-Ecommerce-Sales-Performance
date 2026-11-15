
USE EcommerceAnalyticsDB;
GO

/* =============================================
     1. CONTRAINTES SUR LES CLIENTS
     ============================================= */

ALTER TABLE Customers
ADD CONSTRAINT CK_Customers_Gender
CHECK (
    Gender IS NULL
    OR Gender IN ('Male', 'Female', 'Other')
);
GO

ALTER TABLE Customers
ADD CONSTRAINT CK_Customers_CustomerSegment
CHECK (
    CustomerSegment IN ('New', 'Regular', 'Premium', 'VIP')
);
GO

/* =============================================
     2. CONTRAINTES SUR LES PRODUITS
     ============================================= */

ALTER TABLE Products
ADD CONSTRAINT CK_Products_UnitCost
    CHECK (UnitCost >= 0);
GO

ALTER TABLE Products
ADD CONSTRAINT CK_Products_UnitPrice
    CHECK (UnitPrice >= 0);
GO

--Prix de vente supérieur ou égal au coût d'achat
ALTER TABLE Products
ADD CONSTRAINT CK_Products_UnitPrice_GreaterThan_UnitCost
    CHECK (UnitPrice >= UnitCost);
GO

ALTER TABLE Products
ADD CONSTRAINT CK_Products_StockQuantity
    CHECK (StockQuantity >= 0);
GO

ALTER TABLE Products
ADD CONSTRAINT CK_Products_ReorderLevel
    CHECK (ReorderLevel >= 0);
GO


/* =============================================
     3. CONTRAINTES SUR LES PROMOTIONS
     ============================================= */

ALTER TABLE Promotions
ADD CONSTRAINT CK_Promotions_DiscountRate
CHECK (DiscountRate BETWEEN 0 AND 100);
GO

ALTER TABLE Promotions
ADD CONSTRAINT CK_Promotions_Dates
CHECK (EndDate >= StartDate);
GO

/* =============================================
     4. CONTRAINTES SUR LES ENTREPOTS
     ============================================= */

ALTER TABLE Warehouses
ADD CONSTRAINT CK_Warehouses_Capacity
CHECK (Capacity > 0);
GO

/* =============================================
     5. CONTRAINTES SUR LES COMMANDES
     ============================================= */

ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_Status
CHECK (
    OrderStatus IN (
        'Pending',
        'Processing',
        'Shipped',
        'Delivered',
        'Cancelled',
        'Returned'
    )
);
GO

/* =============================================
     6. CONTRAINTES SUR LES LIGNES DE COMMANDES
     ============================================= */

ALTER TABLE OrderDetails
ADD CONSTRAINT CK_OrderDetails_Quantity
CHECK (Quantity > 0);
GO

ALTER TABLE OrderDetails
ADD CONSTRAINT CK_OrderDetails_UnitPrice
CHECK (UnitPrice >= 0);
GO

ALTER TABLE OrderDetails
ADD CONSTRAINT CK_OrderDetails_Discount
CHECK (Discount BETWEEN 0 AND 100);
GO

/* =============================================
     7. CONTRAINTES SUR LES PAIEMENTS
     ============================================= */

ALTER TABLE Payments
ADD CONSTRAINT CK_Payments_Amount
CHECK (PaymentAmount > 0);
GO

ALTER TABLE Payments
ADD CONSTRAINT CK_Payments_Status
CHECK (
    PaymentStatus IN (
        'Pending',
        'Completed',
        'Failed',
        'Refunded',
        'PartiallyRefunded'
    )
);
GO

/* =============================================
     8. CONTRAINTES SUR LES EXPEDITIONS
     ============================================= */

ALTER TABLE Shipments
ADD CONSTRAINT CK_Shipments_Cost
CHECK (ShippingCost >= 0);
GO

ALTER TABLE Shipments
ADD CONSTRAINT CK_Shipments_Dates
CHECK (
    DeliveryDate IS NULL
    OR ShippingDate IS NULL
    OR DeliveryDate >= ShippingDate
    );
GO

ALTER TABLE Shipments
ADD CONSTRAINT CK_Shipments_Status
    CHECK (
     ShipmentStatus IN (
       'Preparing',
       'Shipped',
       'InTransit',
       'Delivered',
       'Delayed',
       'Cancelled'
        )
     );
GO

/* =============================================
     9. CONTRAINTES SUR LES RETOURS
     ============================================= */

ALTER TABLE Returns
ADD CONSTRAINT CK_Returns_Quantity
CHECK (ReturnQuantity > 0);
GO

ALTER TABLE Returns
ADD CONSTRAINT CK_Returns_Refund
CHECK (RefundAmount >= 0);
GO

/* =============================================
     10. CONTRAINTES SUR LES STOCKS
     ============================================= */

ALTER TABLE Inventory
ADD CONSTRAINT CK_Inventory_StockQuantity
CHECK (StockQuantity >= 0);
GO

ALTER TABLE Inventory
ADD CONSTRAINT CK_Inventory_ReorderLevel
CHECK (ReorderLevel >= 0);
GO

ALTER TABLE Inventory
ADD CONSTRAINT UQ_Inventory_Product_Warehouse
UNIQUE (ProductID, WarehouseID);
GO


/* =============================================
    11. CONTRAINTES SUR LES MOUVEMENTS DE STOCK
   ============================================= */

ALTER TABLE StockMovements
ADD CONSTRAINT CK_StockMovements_Type
CHECK (
    MovementType IN (
        'IN',
        'OUT',
        'ADJUSTMENT',
        'TRANSFER_IN',
        'TRANSFER_OUT'
    )
);
GO

ALTER TABLE StockMovements
ADD CONSTRAINT CK_StockMovements_Quantity
CHECK (Quantity > 0);
GO

/* =============================================
     12. CONTRAINTES SUR LES DATES
     ============================================= */

ALTER TABLE DimDate
ADD CONSTRAINT CK_DimDate_Month
CHECK ([Month] BETWEEN 1 AND 12);
GO

ALTER TABLE DimDate
ADD CONSTRAINT CK_DimDate_Quarter
CHECK ([Quarter] BETWEEN 1 AND 4);
GO

ALTER TABLE DimDate
ADD CONSTRAINT CK_DimDate_Day
CHECK ([Day] BETWEEN 1 AND 31);
GO

ALTER TABLE DimDate
ADD CONSTRAINT CK_DimDate_WeekNumber
CHECK (WeekNumber BETWEEN 1 AND 53);
GO



-- Liste des contraintes de validation

SELECT
    t.name AS NomTable,
    cc.name AS NomContrainte,
    cc.definition AS RegleValidation
FROM sys.check_constraints cc
INNER JOIN sys.tables t
    ON cc.parent_object_id = t.object_id
ORDER BY t.name;

