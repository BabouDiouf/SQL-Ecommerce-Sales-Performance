/* ============================================================

        MISSION 5 : SEGMENTATION DES CLIENTS

   ============================================================ */

-- 1. Mise à jour du segment de chaque client selon son nombre de commandes

WITH Frequence_Clients AS
(
    SELECT
        CustomerID,
        COUNT(*) AS NombreCommandes
    FROM Orders
    GROUP BY CustomerID
)

UPDATE c
SET CustomerSegment =
    CASE
        WHEN COALESCE(fc.NombreCommandes, 0) >= 10 THEN 'VIP'
        WHEN COALESCE(fc.NombreCommandes, 0) >= 4 THEN 'Premium'
        WHEN COALESCE(fc.NombreCommandes, 0) >= 1 THEN 'Regular'
        ELSE 'New'
    END
FROM Customers AS c
LEFT JOIN Frequence_Clients AS fc
    ON c.CustomerID = fc.CustomerID;



-- 2. Répartition des clients par segment

SELECT
    CustomerSegment,
    COUNT(*) AS NombreClients,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS Pourcentage
FROM Customers
GROUP BY CustomerSegment
ORDER BY NombreClients DESC;



-- 3. Identification des clients VIP

SELECT
    CustomerID,
    FirstName,
    LastName,
    CustomerSegment
FROM Customers
WHERE CustomerSegment = 'VIP'
ORDER BY CustomerID;



-- 4. Identification des clients sans commande

SELECT
    CustomerID,
    FirstName,
    LastName,
    CustomerSegment
FROM Customers
WHERE CustomerSegment = 'New'
ORDER BY CustomerID;

    -- OU 

SELECT
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.CustomerSegment
FROM Customers c
WHERE NOT EXISTS (
        SELECT CustomerID
        FROM Orders o
        WHERE c.CustomerID = o.CustomerID
    )
ORDER BY CustomerID;



-- 5. Analyse RFM (Recency, Frequency, Monetary) des clients

WITH DateReference AS                
(
    SELECT MAX(OrderDate) AS DateMax
    FROM Orders
),

Analyse_Clients AS
(
    SELECT
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment,

        DATEDIFF(
            DAY,
            MAX(o.OrderDate),
            dr.DateMax
        ) AS Recency,

        COUNT(DISTINCT o.OrderID) AS Frequency,

        COALESCE(
            SUM(
                od.Quantity * od.UnitPrice
                * (1 - od.Discount / 100.0)
            ),
            0
        ) AS Monetary

    FROM Customers AS c

    LEFT JOIN Orders AS o
        ON c.CustomerID = o.CustomerID

    LEFT JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID

    CROSS JOIN DateReference AS dr

    GROUP BY
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment,
        dr.DateMax
),

Scoring_RFM AS
(
    SELECT
        *,

       CASE
           WHEN Recency IS NULL THEN 1
           ELSE NTILE(5) OVER (
            ORDER BY Recency DESC
            )
        END AS R_Score,

        NTILE(5) OVER (
            ORDER BY Frequency ASC
        ) AS F_Score,

        NTILE(5) OVER (
            ORDER BY Monetary ASC
        ) AS M_Score

    FROM Analyse_Clients
)


SELECT
    CustomerID,
    FirstName,
    LastName,
    CustomerSegment,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    CONCAT(R_Score, F_Score, M_Score) AS RFM_Score

FROM Scoring_RFM
ORDER BY
    RFM_Score DESC;


/* SELECT
    R_Score,
    F_Score,
    M_Score,
    COUNT(*) AS NombreClients
FROM Scoring_RFM
GROUP BY
    R_Score,
    F_Score,
    M_Score
ORDER BY
    R_Score DESC,
    F_Score DESC,
    M_Score DESC;
*/



-- 6. Identification des clients à risque

WITH DateReference AS                        
(
    SELECT MAX(OrderDate) AS DateMax
    FROM Orders
),

Derniere_Commande AS
(
    SELECT
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment,
        COUNT(o.OrderID) AS NombreCommandes,
        MAX(o.OrderDate) AS DerniereCommande

    FROM Customers AS c

    INNER JOIN Orders AS o
        ON c.CustomerID = o.CustomerID

    GROUP BY
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment
)

SELECT
    dc.CustomerID,
    dc.FirstName,
    dc.LastName,
    dc.CustomerSegment,
    dc.NombreCommandes,
    dc.DerniereCommande,

    DATEDIFF(
        DAY,
        dc.DerniereCommande,
        dr.DateMax
    ) AS JoursSansCommande

FROM Derniere_Commande AS dc

CROSS JOIN DateReference AS dr

WHERE
    dc.NombreCommandes >= 2
    AND DATEDIFF(
        DAY,
        dc.DerniereCommande,
        dr.DateMax
    ) > 90

ORDER BY JoursSansCommande DESC;



-- 7. Classement des clients selon leur chiffre d'affaires

WITH CA_Clients AS
(
    SELECT
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment,

        COALESCE(
            SUM(
                od.Quantity * od.UnitPrice
                * (1 - od.Discount / 100.0)
            ),
            0
        ) AS CA_Total,

        COUNT(DISTINCT o.OrderID) AS Nombre_Commandes

    FROM Customers AS c

    LEFT JOIN Orders AS o
        ON c.CustomerID = o.CustomerID

    LEFT JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID

    GROUP BY
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.CustomerSegment
)

SELECT
    CustomerID,
    FirstName,
    LastName,
    CustomerSegment,
    CA_Total,
    Nombre_Commandes,

    RANK() OVER (
        ORDER BY CA_Total DESC, Nombre_Commandes DESC
    ) AS Position

FROM CA_Clients
ORDER BY Position;




/* ============================================================
   BILAN DE LA MISSION 5 : SEGMENTATION ET ANALYSE DES CLIENTS
   ============================================================

   1. SEGMENTATION DE LA CLIENTÈLE
      - Mise à jour des segments selon la fréquence d'achat.
      - VIP : 10 commandes ou plus.
      - Premium : entre 4 et 9 commandes.
      - Regular : entre 1 et 3 commandes.
      - New : aucun achat.

   2. RÉPARTITION DES SEGMENTS
      - Premium : 8 399 clients (55,99 %).
      - Regular : 6 235 clients (41,57 %).
      - New : 253 clients (1,69 %).
      - VIP : 113 clients (0,75 %).

   3. ANALYSE RFM
      - Calcul de la récence, de la fréquence et du montant dépensé.
      - Attribution de scores de 1 à 5 avec NTILE().
      - Construction d'un score RFM pour identifier les profils clients.

   4. CLIENTS À RISQUE
      - Identification des clients ayant effectué au moins
        deux commandes et n'ayant pas commandé depuis plus de 90 jours.

   5. CLASSEMENT DES CLIENTS
      - Classement des clients selon leur chiffre d'affaires.
      - Calcul du nombre de commandes avec COUNT(DISTINCT OrderID).

   6. OBSERVATIONS MÉTIER
      - Le segment Premium représente la majorité de la clientèle.
      - Les clients VIP constituent une cible importante pour
        les actions de fidélisation.
      - Les clients sans commande peuvent faire l'objet
        de campagnes d'activation.
      - L'analyse RFM permet d'affiner la connaissance
        des comportements d'achat.

   ============================================================ */



