/* ============================================================

        MISSION 6 : ANALYSE DES COHORTES ET DE LA RÉTENTION

   ============================================================ */

-- 1. Identification du mois de première commande de chaque client

WITH Premiere_Commande AS
(
    SELECT
        CustomerID,
        MIN(OrderDate) AS DatePremiereCommande
    FROM Orders
    GROUP BY CustomerID
)

SELECT
    CustomerID,
    DatePremiereCommande,
    DATEFROMPARTS(
        YEAR(DatePremiereCommande),
        MONTH(DatePremiereCommande),
        1
    ) AS MoisAcquisition
FROM Premiere_Commande
ORDER BY MoisAcquisition, CustomerID;



-- 2. Combien de clients ayant déjà commandé reviennent effectuer une nouvelle commande au cours des mois suivants.
      -- Nombre de clients actifs et de clients revenus chaque mois

WITH Premiere_Commande AS                          
(
    SELECT
        CustomerID,
        MIN(OrderDate) AS DatePremiereCommande
    FROM Orders
    GROUP BY CustomerID
),

Activite_Mensuelle AS
(
    SELECT DISTINCT
        CustomerID,
        DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MoisActivite
    FROM Orders
),

Analyse_Retour AS
(
    SELECT
        a.MoisActivite,
        COUNT(*) AS ClientsActifs,

        SUM(
            CASE
                WHEN a.MoisActivite >
                     DATEFROMPARTS(
                         YEAR(p.DatePremiereCommande),
                         MONTH(p.DatePremiereCommande),
                         1
                     )
                THEN 1
                ELSE 0
            END
        ) AS ClientsRevenus

    FROM Activite_Mensuelle AS a
    INNER JOIN Premiere_Commande AS p
        ON a.CustomerID = p.CustomerID

    GROUP BY a.MoisActivite
)

SELECT
    MoisActivite,
    ClientsActifs,
    ClientsRevenus
FROM Analyse_Retour
ORDER BY MoisActivite;



-- 3. Calcul du taux de rétention par cohorte

WITH Premiere_Commande AS
(
    SELECT
        CustomerID,
        MIN(OrderDate) AS DatePremiereCommande
    FROM  Orders
    GROUP BY CustomerID
),

Cohortes AS
(
    SELECT
        CustomerID,
        DATEFROMPARTS(
            YEAR(DatePremiereCommande),
            MONTH(DatePremiereCommande),
            1
        ) AS MoisCohorte
    FROM Premiere_Commande
),

Activite_Mensuelle AS
(
    SELECT DISTINCT
        CustomerID,
        DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MoisActivite
    FROM Orders
),

Activite_Cohorte AS
(
    SELECT
        c.MoisCohorte,
        a.MoisActivite,
        DATEDIFF(
            MONTH,
            c.MoisCohorte,
            a.MoisActivite
        ) AS MoisDepuisAcquisition,
        a.CustomerID
    FROM Cohortes AS c
    INNER JOIN Activite_Mensuelle AS a
        ON c.CustomerID = a.CustomerID
),

Taille_Cohorte AS
(
    SELECT
        MoisCohorte,
        COUNT(*) AS NombreClients
    FROM Cohortes
    GROUP BY MoisCohorte
),

Retention AS
(
    SELECT
        ac.MoisCohorte,
        ac.MoisDepuisAcquisition,
        COUNT(DISTINCT ac.CustomerID) AS ClientsActifs
    FROM Activite_Cohorte AS ac
    GROUP BY
        ac.MoisCohorte,
        ac.MoisDepuisAcquisition
)

SELECT
    r.MoisCohorte,
    r.MoisDepuisAcquisition,
    tc.NombreClients AS TailleCohorte,
    r.ClientsActifs,

    CAST(
        r.ClientsActifs * 100.0 / tc.NombreClients
        AS DECIMAL(5,2)
    ) AS TauxRetention

FROM Retention AS r
INNER JOIN Taille_Cohorte AS tc
    ON r.MoisCohorte = tc.MoisCohorte

ORDER BY
    r.MoisCohorte,
    r.MoisDepuisAcquisition;



-- 4. Classement des cohortes selon leur rétention au premier mois

WITH Premiere_Commande AS
(
    SELECT
        CustomerID,
        MIN(OrderDate) AS DatePremiereCommande
    FROM Orders
    GROUP BY CustomerID
),

Cohortes AS
(
    SELECT
        CustomerID,
        DATEFROMPARTS(
            YEAR(DatePremiereCommande),
            MONTH(DatePremiereCommande),
            1
        ) AS MoisCohorte
    FROM Premiere_Commande
),

Activite_Mensuelle AS
(
    SELECT DISTINCT
        CustomerID,
        DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MoisActivite
    FROM Orders
),

Taille_Cohorte AS
(
    SELECT
        MoisCohorte,
        COUNT(*) AS NombreClients
    FROM Cohortes
    GROUP BY MoisCohorte
),

Retention_Mois_1 AS
(
    SELECT
        c.MoisCohorte,
        COUNT(DISTINCT a.CustomerID) AS ClientsRevenus
    FROM Cohortes AS c
    INNER JOIN Activite_Mensuelle AS a
        ON c.CustomerID = a.CustomerID
        AND DATEDIFF(MONTH, c.MoisCohorte, a.MoisActivite) = 1
    GROUP BY c.MoisCohorte
),

Comparaison AS
(
    SELECT
        tc.MoisCohorte,
        tc.NombreClients,
        COALESCE(r.ClientsRevenus, 0) AS ClientsRevenus,

        CAST(
            COALESCE(r.ClientsRevenus, 0) * 100.0
            / tc.NombreClients
            AS DECIMAL(5,2)
        ) AS TauxRetention

    FROM Taille_Cohorte AS tc
    LEFT JOIN Retention_Mois_1 AS r
        ON tc.MoisCohorte = r.MoisCohorte
)

SELECT
    MoisCohorte,
    NombreClients,
    ClientsRevenus,
    TauxRetention,

    DENSE_RANK() OVER (
        ORDER BY TauxRetention DESC
    ) AS RangCohorte

FROM Comparaison
ORDER BY RangCohorte, MoisCohorte;



-- 5. Calcul du délai entre deux commandes successives

WITH Historique_Commandes AS
(
    SELECT
        CustomerID,
        OrderID,
        OrderDate,

        LAG(OrderDate) OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, OrderID
        ) AS DateCommandePrecedente

    FROM Orders
),

Delais_Commandes AS
(
    SELECT
        CustomerID,
        OrderID,
        DateCommandePrecedente,
        OrderDate AS DateCommandeActuelle,

        DATEDIFF(
            DAY,
            DateCommandePrecedente,
            OrderDate
        ) AS DelaiJours

    FROM Historique_Commandes
    WHERE DateCommandePrecedente IS NOT NULL
)

SELECT
    CustomerID,
    OrderID,
    DateCommandePrecedente,
    DateCommandeActuelle,
    DelaiJours
FROM Delais_Commandes
ORDER BY CustomerID, DateCommandeActuelle;




-- 6. Délai moyen entre deux commandes par client

WITH Historique_Commandes AS
(
    SELECT
        CustomerID,
        OrderDate,

        LAG(OrderDate) OVER (
            PARTITION BY CustomerID
            ORDER BY OrderDate, OrderID
        ) AS DateCommandePrecedente

    FROM Orders
),

Delais AS
(
    SELECT
        CustomerID,
        DATEDIFF(
            DAY,
            DateCommandePrecedente,
            OrderDate
        ) AS DelaiJours

    FROM Historique_Commandes
    WHERE DateCommandePrecedente IS NOT NULL
)

SELECT
    CustomerID,
    COUNT(*) AS NombreIntervalles,
    AVG(CAST(DelaiJours AS DECIMAL(10,2))) AS DelaiMoyenJours,
    MIN(DelaiJours) AS DelaiMinimum,
    MAX(DelaiJours) AS DelaiMaximum
FROM Delais
GROUP BY CustomerID
ORDER BY DelaiMoyenJours;



/* ============================================================
   BILAN DE LA MISSION 6 : ANALYSE DES COHORTES ET DE LA RETENTION CLIENTS
   ============================================================

   1. IDENTIFICATION DES COHORTES
      - Identification du premier mois de commande de chaque client.
      - Regroupement des clients selon leur mois d'acquisition.
      - Analyse de la taille des cohortes de janvier 2021
        à décembre 2026.

   2. ACTIVITE MENSUELLE DES CLIENTS
      - Calcul du nombre de clients actifs chaque mois.
      - Identification des clients actifs après leur mois
        d'acquisition.
      - Suivi de l'évolution de l'activité client dans le temps.

   3. ANALYSE DE LA RETENTION
      - Calcul du nombre de clients actifs par cohorte et
        par mois suivant leur acquisition.
      - Calcul du taux de rétention de chaque cohorte.
      - Comparaison des performances de rétention entre cohortes.

   4. CLASSEMENT DES COHORTES
      - Classement des cohortes selon leur taux de rétention
        au premier mois suivant l'acquisition.
      - Identification des cohortes présentant les meilleurs
        taux de retour.

   5. COMPORTEMENT D'ACHAT
      - Calcul du délai entre deux commandes successives
        pour chaque client.
      - Calcul du délai moyen, minimal et maximal entre
        les commandes.
      - Identification des différences de fréquence d'achat
        entre les clients.

   6. PRINCIPALES OBSERVATIONS
      - Les cohortes couvrent la période de janvier 2021
        à décembre 2026.
      - Le nombre de nouveaux clients acquis chaque mois
        augmente globalement au fil des années.
      - La cohorte de décembre 2026 compte 379 clients.
      - Les taux de rétention permettent de comparer
        le comportement des différentes cohortes.
      - Les cohortes récentes disposent d'un recul temporel
        plus limité que les cohortes anciennes.

   7. POINTS DE VIGILANCE
      - Les cohortes récentes ne doivent pas être comparées
        aux anciennes sur des périodes de rétention qu'elles
        n'ont pas encore atteintes.
      - Un délai de 0 jour entre deux commandes signifie
        que les commandes ont été enregistrées à des dates
        calendaires identiques.
      - Le délai calculé avec DATEDIFF(DAY) représente
        un nombre de jours calendaires, et non une durée
        exacte en heures.

   ============================================================ */