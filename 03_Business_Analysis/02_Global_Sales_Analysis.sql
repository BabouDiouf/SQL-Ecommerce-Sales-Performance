
/* ============================================================
   
        MISSION 2 : ANALYSE GLOBALE DES VENTES

   ============================================================ */

   -- 1. Quel est le chiffre d'affaires net généré par l'entreprise sur toute la période ? 
         -- Chiffre d'affaires total

SELECT
    SUM(
        Quantity * UnitPrice * (1 - Discount / 100.0)
    ) AS ChiffreAffairesTotal
FROM OrderDetails;



-- 2. Combien de commandes ont été enregistrées dans la base de données ?
      -- Nombre total de commandes

SELECT
    COUNT(*) AS NombreTotalCommandes
FROM Orders;



-- 3. Combien de clients ont effectué au moins une commande ?
      -- Nombre de clients actifs

SELECT
    COUNT(DISTINCT CustomerID) AS NombreClientsActifs
FROM Orders;



-- 4. Quel est le montant moyen dépensé par un client lors d'une commande ?
      -- Nombre de clients actifs

WITH MontantsCommandes AS
(
    SELECT
        OrderID,
        SUM(
            Quantity * UnitPrice * (1 - Discount / 100.0)
        ) AS MontantCommande
    FROM OrderDetails
    GROUP BY OrderID
)

SELECT
    AVG(MontantCommande) AS PanierMoyen
FROM MontantsCommandes;



-- 5. combien d'unités de produits ont été vendues sur toute la période ?
      -- Calcul des quantités totales vendues

SELECT
    SUM(Quantity) AS QuantitesTotalesVendues
FROM OrderDetails;



-- 6. Comment le chiffre d'affaires évolue-t-il d'une année à l'autre ?
      -- Évolution annuelle du chiffre d'affaires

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




/* ============================================================
   BILAN DE LA MISSION 2 : ANALYSE GLOBALE DES VENTES
   ============================================================

   1. INDICATEURS GLOBAUX
      - Chiffre d'affaires total : 240 335 069,75
      - Nombre total de commandes : 60 000
      - Nombre de clients actifs : 14 747
      - Panier moyen : 4 005,58
      - Quantités totales vendues : 824 530

   2. ÉVOLUTION ANNUELLE DU CHIFFRE D'AFFAIRES
      - 2021 : 1 650 942,30
      - 2022 : 6 460 542,85 (+291,32 %)
      - 2023 : 14 694 613,55 (+127,45 %)
      - 2024 : 28 706 258,56 (+95,35 %)
      - 2025 : 56 178 441,37 (+95,70 %)
      - 2026 : 132 644 271,14 (+136,11 %)

   3. CONSTATS
      - Le chiffre d'affaires progresse chaque année sur la
        période étudiée.
      - La croissance est particulièrement forte en 2022.
      - L'année 2026 présente le chiffre d'affaires annuel
        le plus élevé de la période.
      - Le nombre de clients actifs est inférieur au nombre
        total de clients enregistrés dans la base.

   4. RÈGLES DE CALCUL RETENUES
      - Le chiffre d'affaires est calculé après application
        des remises accordées sur les lignes de commande.
      - Les remboursements ne sont pas déduits du chiffre
        d'affaires dans cette analyse.
      - Toutes les commandes sont incluses, quel que soit
        leur statut.
      - L'année 2026 est considérée comme une année complète
        dans le jeu de données.

   5. COMPÉTENCES SQL MOBILISÉES
      - Agrégations : SUM(), COUNT(), AVG()
      - Regroupements : GROUP BY
      - Jointures : INNER JOIN
      - Expressions conditionnelles : CASE WHEN
      - CTE : WITH
      - Fonction de fenêtre : LAG()
      - Calcul des variations annuelles en valeur et en %

   ============================================================ */

