/* ============================================================
    
        MISSION 7 : ANALYSE DES EMPLOYÉS ET PERFORMANCES COMMERCIALES

   ============================================================ */

-- 1. Classement des employés selon leur chiffre d'affaires

WITH CA_Employes AS
(
    SELECT
        e.EmployeeID,
        e.EmployeeName,
        e.Department,
        COUNT(DISTINCT o.OrderID) AS NombreCommandes,
        COALESCE(SUM(od.Quantity), 0) AS QuantitesVendues,

        COALESCE(
            SUM(
                od.Quantity * od.UnitPrice
                * (1 - od.Discount / 100.0)
            ),
            0
        ) AS CA_Total

    FROM Employees AS e

    LEFT JOIN Orders AS o
        ON e.EmployeeID = o.EmployeeID

    LEFT JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID

    GROUP BY
        e.EmployeeID,
        e.EmployeeName,
        e.Department
)

SELECT
    EmployeeID,
    EmployeeName,
    Department,
    CA_Total,
    NombreCommandes, 
    QuantitesVendues,

    RANK() OVER (
        ORDER BY CA_Total DESC, NombreCommandes DESC
    ) AS Rang

FROM CA_Employes
ORDER BY Rang, EmployeeID;



-- 2. Nombre de clients gérés par employé

SELECT
    e.EmployeeID,
    e.EmployeeName,

    COUNT(DISTINCT o.CustomerID) AS NombreClients,

    COUNT(DISTINCT o.OrderID) AS NombreCommandes

FROM Employees AS e

LEFT JOIN Orders AS o
    ON e.EmployeeID = o.EmployeeID

GROUP BY
    e.EmployeeID,
    e.EmployeeName

-- HAVING  COUNT(DISTINCT o.OrderID)  > 600  -- Afficher les Employés ayant gérés plus de 600 commandes

ORDER BY NombreClients DESC;




-- 3. Comparaison du CA de chaque employé avec la moyenne globale

WITH CA_Employes AS
(
    SELECT
        e.EmployeeID,
        e.EmployeeName,

        COALESCE(
            SUM(
                od.Quantity * od.UnitPrice
                * (1 - od.Discount / 100.0)
            ),
            0
        ) AS CA_Total

    FROM Employees AS e

    LEFT JOIN Orders AS o
        ON e.EmployeeID = o.EmployeeID

    LEFT JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID

    GROUP BY
        e.EmployeeID,
        e.EmployeeName
),

Comparaison AS
(
    SELECT
        *,
        AVG(CA_Total) OVER () AS CAMoyen
    FROM CA_Employes
)

SELECT
    EmployeeID,
    EmployeeName,
    CA_Total,
    CAMoyen,

    CA_Total - CAMoyen AS EcartMoyenne,

    CAST(
        (CA_Total - CAMoyen) * 100.0
        / NULLIF(CAMoyen, 0)
        AS DECIMAL(10,2)
    ) AS EcartPourcentage,

    CASE
        WHEN CA_Total > CAMoyen THEN 'Au-dessus de la moyenne'
        WHEN CA_Total < CAMoyen THEN 'En-dessous de la moyenne'
        ELSE 'Dans la moyenne'
    END AS Evaluation

FROM Comparaison
ORDER BY CA_Total DESC;



-- 4. Analyse des performances par département

SELECT
    e.Department,

    COUNT(DISTINCT e.EmployeeID) AS NombreEmployes,

    COUNT(DISTINCT o.OrderID) AS NombreCommandes,

    COUNT(DISTINCT o.CustomerID) AS NombreClients,

    COALESCE(
        SUM(
            od.Quantity * od.UnitPrice
            * (1 - od.Discount / 100.0)
        ),
        0
    ) AS CA_Total

FROM Employees AS e

LEFT JOIN dbo.Orders AS o
    ON e.EmployeeID = o.EmployeeID

LEFT JOIN OrderDetails AS od
    ON o.OrderID = od.OrderID

GROUP BY e.Department

ORDER BY CA_Total DESC;



 
-- 5. Analyse hiérarchique du CA par département et employé

SELECT
    CASE
        WHEN GROUPING(e.Department) = 1
            THEN 'TOTAL GENERAL'
        WHEN GROUPING(e.EmployeeID) = 1
            THEN 'TOTAL DEPARTEMENT'
        ELSE 'EMPLOYE'
    END AS NiveauAnalyse,

    e.Department,
    e.EmployeeID,

    CASE
        WHEN GROUPING(e.EmployeeID) = 1
            THEN NULL
        ELSE EmployeeName
    END AS Employe,

    COUNT(DISTINCT o.OrderID) AS NombreCommandes,

    COALESCE(
        SUM(
            od.Quantity * od.UnitPrice
            * (1 - od.Discount / 100.0)
        ),
        0
    ) AS CA_Total

FROM Employees AS e

LEFT JOIN Orders AS o
    ON e.EmployeeID = o.EmployeeID

LEFT JOIN OrderDetails AS od
    ON o.OrderID = od.OrderID

GROUP BY ROLLUP
(
    e.Department,
    (e.EmployeeID, e.EmployeeName)
)

ORDER BY
    GROUPING(e.Department),
    e.Department,
    GROUPING(e.EmployeeID),
    CA_Total DESC;



-- 6. Classement des employés à l'intérieur de chaque département

WITH CA_Employes AS
(
    SELECT
        e.EmployeeID,
        e.EmployeeName,
        e.Department,

        COALESCE(
            SUM(
                od.Quantity * od.UnitPrice
                * (1 - od.Discount / 100.0)
            ),
            0
        ) AS CA_Total

    FROM Employees AS e

    LEFT JOIN Orders AS o
        ON e.EmployeeID = o.EmployeeID

    LEFT JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID

    GROUP BY
        e.EmployeeID,
        e.EmployeeName,
        e.Department
)

SELECT
    EmployeeID,
    EmployeeName,
    Department,
    CA_Total,

    DENSE_RANK() OVER (
        PARTITION BY Department
        ORDER BY CA_Total DESC
    ) AS Rang_dans_Departement,

    SUM(CA_Total) OVER (
        PARTITION BY Department
    ) AS CADepartement,

    CAST(
        CA_Total * 100.0
        / NULLIF(
            SUM(CA_Total) OVER (PARTITION BY Department),
            0
        )
        AS DECIMAL(10,2)
    ) AS Contribution_dans_Departement

FROM CA_Employes
ORDER BY
    Department,
    Rang_dans_Departement;




/* ============================================================
   BILAN DE LA MISSION 7 - PERFORMANCE DES EMPLOYÉS
   ============================================================

   OBJECTIF
   Analyser les commandes et le chiffre d'affaires attribués
   aux employés, comparer leurs résultats et étudier la
   répartition de l'activité par département.

   1. CLASSEMENT DES EMPLOYÉS PAR CHIFFRE D'AFFAIRES
      - 100 employés analysés.
      - Margot du Lopez (EmployeeID 47) arrive en première
        position avec un CA de 2 716 116,7455 FCFA.
      - Elle est associée à 659 commandes et 9 133 unités vendues.

   2. CLIENTS ET COMMANDES PAR EMPLOYÉ
      - Le nombre de clients distincts et de commandes a été
        calculé pour chaque employé.
      - Margot du Lopez arrive en tête avec 652 clients
        distincts et 659 commandes.
      - Un même client peut être associé à plusieurs employés.

   3. COMPARAISON AVEC LE CA MOYEN
      - CA moyen par employé : 2 403 350,697545 FCFA.
      - 52 employés ont un CA supérieur à cette moyenne.
      - 48 employés ont un CA inférieur à cette moyenne.

   4. ANALYSE PAR DÉPARTEMENT
      - Les 8 départements ont été analysés.
      - Finance présente le CA attribué le plus élevé :
        38 431 041,5995 FCFA.
      - Sales présente le CA attribué le plus faible :
        21 997 641,887 FCFA.
      - Ces résultats correspondent aux commandes attribuées
        aux employés de chaque département.

   5. ANALYSE HIÉRARCHIQUE AVEC ROLLUP
      - Le chiffre d'affaires a été agrégé par employé,
        par département et au niveau global.
      - Le CA global obtenu est de 240 335 069,7545 FCFA.
      - Ce montant correspond exactement au résultat de
        la mission 2, ce qui confirme la cohérence des calculs.

   6. CLASSEMENT AU SEIN DES DÉPARTEMENTS
      - Les employés ont été classés par CA dans leur
        département respectif avec DENSE_RANK().
      - La contribution de chaque employé au CA de son
        département a également été calculée.
      - La contribution la plus élevée observée est celle
        de Margot du Lopez dans le département Sales : 12,35 %.

   7. CONTRÔLE DE LA RÉPARTITION DES COMMANDES
      - 100 employés répartis dans 8 départements.
      - Les 100 employés ont au moins une commande attribuée.
      - Les 60 000 commandes sont réparties entre les employés
        selon leur département.

   OBSERVATIONS ET LIMITES
      - Les requêtes SQL sont techniquement correctes.
      - La colonne Orders.EmployeeID permet d'attribuer les
        commandes aux employés.
      - La signification métier exacte de cette attribution
        n'est pas établie : employé ayant enregistré la commande,
        responsable commercial ou attribution générée.
      - Les résultats doivent donc être interprétés comme une
        analyse des commandes et du CA attribués aux employés,
        et non comme une mesure certaine de leur performance
        commerciale réelle.

   ============================================================ */