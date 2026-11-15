/* ============================================================

        MISSION 4 : ANALYSE DES PRODUITS

   ============================================================ */

-- 1. Quels sont les dix produits qui génèrent le plus de chiffre d'affaires ?
      -- Top 10 des produits par chiffre d'affaires

WITH CA_Produits AS
(
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Products p
    INNER JOIN OrderDetails od
        ON p.ProductID = od.ProductID
    GROUP BY
        p.ProductID,
        p.ProductName
)

SELECT TOP 10
    ProductID,
    ProductName,
    ChiffreAffaires,
    RANK() OVER (
        ORDER BY ChiffreAffaires DESC
    ) AS Rang
FROM CA_Produits
ORDER BY ChiffreAffaires DESC;



-- 2. Quels sont les produits les plus performants à l'intérieur de chaque catégorie ?
      -- Classement des 5 premiers produits par catégorie

WITH CA_Produits AS
(
    SELECT
        c.CategoryID,
        c.CategoryName,
        p.ProductID,
        p.ProductName,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Categories c
    INNER JOIN Products p
        ON c.CategoryID = p.CategoryID
    INNER JOIN OrderDetails od
        ON p.ProductID = od.ProductID
    GROUP BY
        c.CategoryID,
        c.CategoryName,
        p.ProductID,
        p.ProductName
),

Classement_Produits AS
(
    SELECT
        CategoryName,
        ProductID,
        ProductName,
        ChiffreAffaires,
        DENSE_RANK() OVER (
            PARTITION BY CategoryID
            ORDER BY ChiffreAffaires DESC
        ) AS RangDansCategorie
    FROM CA_Produits
)

SELECT
   CategoryName,
   ProductID,
   ProductName,
   ChiffreAffaires,
   RangDansCategorie

FROM Classement_Produits
WHERE RangDansCategorie <= 5
ORDER BY
   CategoryName,
   RangDansCategorie ;




-- 3. Quels produits génèrent les bénéfices les plus importants ?
      -- Classement des 50 premiers produits par bénéfice brut

WITH Rentabilite_Produits AS
(
    SELECT
        p.ProductID,
        p.ProductName,
        c.CategoryName,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires,

        SUM(
            od.Quantity * p.UnitCost
        ) AS CoutTotal

    FROM Products p
    INNER JOIN OrderDetails od
        ON p.ProductID = od.ProductID
    INNER JOIN Categories c
        ON c.CategoryID = p.CategoryID
    GROUP BY
        p.ProductID,
        p.ProductName,
        c.CategoryName
)

SELECT TOP 50
    ProductID,
    ProductName,
    CategoryName,
    ChiffreAffaires,
    CoutTotal,
    ChiffreAffaires - CoutTotal AS BeneficeBrut,
    CASE
        WHEN ChiffreAffaires = 0 THEN NULL
        ELSE ROUND(
            (ChiffreAffaires - CoutTotal)
            * 100.0 / ChiffreAffaires,
            2
        )
    END AS TauxMarge
FROM Rentabilite_Produits
ORDER BY BeneficeBrut DESC;



-- 4. Quels produits sont les plus concernés par les retours clients ?
      -- Classement des 50 pires produits selon les retours

WITH Retours_Produits AS
(
    SELECT
        p.ProductID,
        p.ProductName,
        COUNT(r.ReturnID) AS NombreRetours,
        SUM(r.ReturnQuantity) AS QuantiteRetournee,
        SUM(r.RefundAmount) AS MontantRembourse
    FROM Products p
    INNER JOIN dbo.OrderDetails od
        ON p.ProductID = od.ProductID
    INNER JOIN Returns r
        ON od.OrderDetailID = r.OrderDetailID
    GROUP BY
        p.ProductID,
        p.ProductName
)

SELECT TOP 50
    ProductID,
    ProductName,
    NombreRetours,
    QuantiteRetournee,
    MontantRembourse,
    DENSE_RANK() OVER (
        ORDER BY NombreRetours DESC
    ) AS RangRetours
FROM Retours_Produits
ORDER BY NombreRetours DESC;



-- 5. Quels produits n'ont enregistré aucune vente ?

SELECT
    p.ProductID,
    p.ProductName,
    p.CategoryID,
    p.SupplierID
FROM Products p
WHERE NOT EXISTS
(
    SELECT *
    FROM OrderDetails od
    WHERE od.ProductID = p.ProductID
)
ORDER BY p.ProductName;



/* ============================================================
   BILAN DE LA MISSION 4 – ANALYSE DES PRODUITS
   ============================================================

   1. PERFORMANCE COMMERCIALE
      - Identification des 10 produits générant le plus de CA.
      - Classement des 5 meilleurs produits dans chaque catégorie.

   2. RENTABILITÉ DES PRODUITS
      - Calcul du chiffre d'affaires net des remises.
      - Calcul du coût total des produits vendus.
      - Calcul du bénéfice brut et du taux de marge.
      - Classement des 50 produits les plus rentables.

   3. ANALYSE DES RETOURS
      - Identification des produits les plus retournés.
      - Calcul du nombre d'enregistrements de retour.
      - Calcul des quantités retournées.
      - Calcul des montants remboursés.

   4. PRODUITS SANS VENTE
      - Aucun produit sans vente détecté.
      - Les 3 000 produits ont enregistré au moins une vente.

   5. PRINCIPAUX CONSTATS
      - Le produit générant le plus de CA est un Acer Aspire 5 :
        689 723,78.
      - Le produit générant le plus de bénéfice brut est un
        Lenovo ThinkPad : 231 720,47.
      - Son taux de marge est de 35,27 %.
      - Quatre produits sont à égalité en tête du classement
        des retours, avec 9 retours chacun.
      - Aucun produit ne présente une absence totale de ventes.

   6. COMPÉTENCES SQL MOBILISÉES
      - INNER JOIN
      - GROUP BY
      - SUM() et COUNT()
      - TOP
      - CTE (WITH)
      - RANK() et DENSE_RANK()
      - PARTITION BY
      - NOT EXISTS
      - CASE WHEN

   ============================================================ */

