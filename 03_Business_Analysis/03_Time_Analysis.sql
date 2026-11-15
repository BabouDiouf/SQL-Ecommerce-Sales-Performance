/*  ============================================================

        MISSION 3 : ANALYSE TEMPORELLE

   ============================================================ */

-- 1. Calcul du chiffre d'affaires mensuel

SELECT
    YEAR(o.OrderDate) AS Annee,
    MONTH(o.OrderDate) AS NumeroMois,
    DATENAME(MONTH, o.OrderDate) AS Mois,
    SUM(
        od.Quantity * od.UnitPrice *
        (1 - od.Discount / 100.0)
    ) AS ChiffreAffaires
FROM Orders o
INNER JOIN OrderDetails od
    ON o.OrderID = od.OrderID
GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate),
    DATENAME(MONTH, o.OrderDate)
ORDER BY
    Annee,
    NumeroMois;



-- 2. Évolution du chiffre d'affaires par rapport au mois précédent
      -- Évolution mensuelle MoM

WITH CA_Mensuel AS
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        MONTH(o.OrderDate) AS NumeroMois,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
),

Evolution AS
(
    SELECT
        Annee,
        NumeroMois,
        ChiffreAffaires,
        LAG(ChiffreAffaires) OVER (
            ORDER BY Annee, NumeroMois
        ) AS CAPrecedent
    FROM CA_Mensuel
)

SELECT
    Annee,
    NumeroMois,
    ChiffreAffaires,
    CAPrecedent,
    ChiffreAffaires - CAPrecedent AS VariationCA,
    CASE
        WHEN CAPrecedent IS NULL OR CAPrecedent = 0 THEN NULL
        ELSE ROUND(
            (ChiffreAffaires - CAPrecedent)
            * 100.0 / CAPrecedent,
            2
        )
    END AS EvolutionMoM
FROM Evolution
ORDER BY Annee, NumeroMois;



-- 3. Évolution du chiffre d'affaires par rapport au même mois de l'année précédente
     -- Évolution annuelle YoY

WITH CA_Mensuel AS
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        MONTH(o.OrderDate) AS NumeroMois,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
),

Evolution AS
(
    SELECT
        Annee,
        NumeroMois,
        ChiffreAffaires,
        LAG(ChiffreAffaires, 12) OVER (
            ORDER BY Annee, NumeroMois
        ) AS CAAnneePrecedente
    FROM CA_Mensuel
)

SELECT
    Annee,
    NumeroMois,
    ChiffreAffaires,
    CAAnneePrecedente,
    ChiffreAffaires - CAAnneePrecedente AS VariationCA,
    CASE
        WHEN CAAnneePrecedente IS NULL OR CAAnneePrecedente = 0 THEN NULL
        ELSE ROUND(
            (ChiffreAffaires - CAAnneePrecedente)
            * 100.0 / CAAnneePrecedente,
            2
        )
    END AS EvolutionYoY
FROM Evolution
ORDER BY Annee, NumeroMois;



-- 4. Calcul du chiffre d'affaires cumulé depuis le début de l'année
      -- Chiffre d'affaires cumulé YTD

WITH CA_Mensuel AS
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        MONTH(o.OrderDate) AS NumeroMois,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
)

SELECT
    Annee,
    NumeroMois,
    ChiffreAffaires,
    SUM(ChiffreAffaires) OVER (
        PARTITION BY Annee
        ORDER BY NumeroMois
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CA_Cumule_YTD
FROM CA_Mensuel
ORDER BY Annee, NumeroMois;



-- 5. Calcul de la moyenne mobile du chiffre d'affaires sur trois mois
      -- Moyenne mobile sur trois mois

WITH CA_Mensuel AS
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        MONTH(o.OrderDate) AS NumeroMois,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM dbo.Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
)

SELECT
    Annee,
    NumeroMois,
    ChiffreAffaires,
    AVG(ChiffreAffaires) OVER (
        ORDER BY Annee, NumeroMois
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS MoyenneMobile3Mois
FROM CA_Mensuel
ORDER BY Annee, NumeroMois;



-- 6. Classement des mois selon le chiffre d'affaires
      -- Meilleurs et moins bons mois

WITH CA_Mensuel AS
(
    SELECT
        YEAR(o.OrderDate) AS Annee,
        MONTH(o.OrderDate) AS NumeroMois,
        DATENAME(MONTH, o.OrderDate) AS Mois,
        SUM(
            od.Quantity * od.UnitPrice *
            (1 - od.Discount / 100.0)
        ) AS ChiffreAffaires
    FROM Orders o
    INNER JOIN OrderDetails od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate),
        DATENAME(MONTH, o.OrderDate)
)

SELECT
    Annee,
    NumeroMois,
    Mois,
    ChiffreAffaires,
    RANK() OVER (
        ORDER BY ChiffreAffaires DESC
    ) AS RangMeilleursMois,
    RANK() OVER (
        ORDER BY ChiffreAffaires ASC
    ) AS RangMoinsBonsMois
FROM CA_Mensuel
ORDER BY ChiffreAffaires DESC;



/* ============================================================
   BILAN DE LA MISSION 3 : ANALYSE TEMPORELLE
   ============================================================

   1. ANALYSE MENSUELLE
      - Calcul du chiffre d'affaires par année et par mois.
      - Identification des périodes les plus et les moins
        performantes.

   2. ÉVOLUTION DU CHIFFRE D'AFFAIRES
      - Analyse MoM : comparaison avec le mois précédent.
      - Analyse YoY : comparaison avec le même mois de
        l'année précédente.
      - Calcul des variations en valeur et en pourcentage.

   3. ANALYSE CUMULATIVE
      - Calcul du chiffre d'affaires cumulé depuis le début
        de chaque année (YTD).
      - Vérification de la correspondance entre le cumul
        de décembre et le chiffre d'affaires annuel.

   4. TENDANCE ET CLASSEMENT
      - Calcul d'une moyenne mobile sur trois mois.
      - Classement des 72 périodes mensuelles selon leur
        chiffre d'affaires.

   5. PRINCIPAUX CONSTATS
      - Progression globale du chiffre d'affaires mensuel
        sur la période 2021-2026.
      - Décembre 2026 est la période la plus performante :
        21 669 558,97.
      - Janvier 2021 est la période la moins performante :
        9 884,77.
      - Croissance MoM de décembre 2026 : +41,20 %.
      - Croissance YoY de décembre 2026 : +249,11 %.

   6. COMPÉTENCES SQL MOBILISÉES
      - YEAR(), MONTH(), DATENAME()
      - SUM(), AVG()
      - GROUP BY et ORDER BY
      - CTE (WITH)
      - LAG()
      - Fonctions de fenêtre avec OVER()
      - PARTITION BY et ROWS BETWEEN
      - RANK()

   ============================================================ */


