
USE EcommerceAnalyticsDB;
GO

--  1. Active le plan d'exécution réel avec Ctrl + M.

--  2. Activer les statistiques de lecture et de temps
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- 3. Exécute les requetes suivantes (une par une)


-- =========================================================
-- BENCHMARK 01 : CHIFFRE D'AFFAIRES PAR PRODUIT
-- =========================================================

SET STATISTICS IO ON;
SET STATISTICS TIME ON;


WITH CA_Annuel AS  
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY YEAR(o.OrderDate)
),

Evolution AS
(
    SELECT
        Annee,
        ChiffreAffaires,
        LAG(ChiffreAffaires) OVER (
            ORDER BY Annee
        ) AS CA_AnneePrecedente
    FROM CA_Annuel
)

SELECT
    Annee,
    ChiffreAffaires,
    CA_AnneePrecedente,
    ChiffreAffaires - CA_AnneePrecedente AS VariationCA,
    CASE
        WHEN CA_AnneePrecedente IS NULL THEN NULL
        WHEN CA_AnneePrecedente = 0 THEN NULL
        ELSE
            ROUND(
                (ChiffreAffaires - CA_AnneePrecedente)
                * 100.0 / CA_AnneePrecedente,
                2
            )
    END AS EvolutionPourcentage
FROM Evolution
ORDER BY Annee;



SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- =========================================================
-- BENCHMARK 02 : COMMANDES PAR CLIENT
-- =========================================================

SELECT
    o.CustomerID,
    o.OrderID,
    o.OrderDate,
    o.OrderStatus
FROM Orders AS o
WHERE o.CustomerID = 1001
ORDER BY
    o.OrderDate DESC;


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- =========================================================
-- BENCHMARK 03 : EVOLUTION MENSUELLE DU CA
-- =========================================================

SELECT
    YEAR(o.OrderDate) AS Annee,
    MONTH(o.OrderDate) AS Mois,
    SUM(
        od.Quantity * od.UnitPrice * (1 - od.Discount)
    ) AS CA_Total
FROM Orders AS o
INNER JOIN OrderDetails AS od
    ON o.OrderID = od.OrderID
GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate)
ORDER BY
    Annee,
    Mois;




-- =========================================================
-- BENCHMARK 04 : REPARTITION DES COMMANDES PAR STATUT
-- =========================================================

SELECT
    o.OrderStatus,
    COUNT(*) AS Nombre_Commandes,
    COUNT(DISTINCT o.CustomerID) AS Nombre_Clients
FROM Orders AS o
GROUP BY
    o.OrderStatus
ORDER BY
    Nombre_Commandes DESC;



--  4. A la fin des opérations, désactiver les statistiques de lecture et de temps
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;