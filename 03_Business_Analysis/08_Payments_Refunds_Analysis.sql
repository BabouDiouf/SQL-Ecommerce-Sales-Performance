/* ============================================================

        MISSION 8 : ANALYSE DES PAIEMENTS ET REMBOURSEMENTS

   ============================================================ */

-- 1. Répartition des paiements par moyen de paiement

SELECT
    PaymentMethod,
    COUNT(*) AS NombrePaiements,

    SUM(PaymentAmount) AS MontantTotal,

    AVG(PaymentAmount) AS MontantMoyen,

    CAST(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS PourcentagePaiements

FROM Payments

GROUP BY PaymentMethod

ORDER BY NombrePaiements DESC;



-- 2. Identification des paiements échoués

SELECT
    PaymentID,
    OrderID,
    PaymentMethod,
    PaymentAmount,
    PaymentStatus

FROM dbo.Payments

WHERE PaymentStatus = 'Failed'

ORDER BY OrderID;



-- 3. Taux de paiements échoués

SELECT
    COUNT(*) AS NombrePaiements,

    SUM(
        CASE
            WHEN PaymentStatus = 'Failed' THEN 1
            ELSE 0
        END
    ) AS PaiementsEchoues,

    CAST(
        SUM(
            CASE
                WHEN PaymentStatus = 'Failed' THEN 1.0
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS TauxEchec

FROM Payments;



-- 4. Identification des commandes partiellement payées

WITH Montant_Commandes AS
(
    SELECT
        OrderID,

        SUM(
            Quantity * UnitPrice
            * (1 - Discount / 100.0)
        ) AS MontantCommande

    FROM OrderDetails

    GROUP BY OrderID
),

Montant_Paiements AS
(
    SELECT
        OrderID,

        SUM(
            CASE
                WHEN PaymentStatus = 'Completed'
                THEN PaymentAmount
                ELSE 0
            END
        ) AS MontantPaye

    FROM Payments

    GROUP BY OrderID
)

SELECT
    mc.OrderID,
    mc.MontantCommande,

    COALESCE(mp.MontantPaye, 0) AS MontantPaye,

    mc.MontantCommande
        - COALESCE(mp.MontantPaye, 0) AS SoldeRestant

FROM Montant_Commandes AS mc

LEFT JOIN Montant_Paiements AS mp
    ON mc.OrderID = mp.OrderID

WHERE
    COALESCE(mp.MontantPaye, 0) > 0
    AND COALESCE(mp.MontantPaye, 0) < mc.MontantCommande

ORDER BY SoldeRestant DESC;



-- 5. Commandes sans aucun paiement réussi

SELECT
    o.OrderID,
    o.CustomerID,
    o.OrderDate

FROM Orders AS o

WHERE NOT EXISTS
(
    SELECT *
    FROM Payments AS p
    WHERE p.OrderID = o.OrderID
      AND p.PaymentStatus = 'Completed'
)

ORDER BY o.OrderDate;



-- 6. Analyse des montants remboursés

SELECT
    COUNT(*) AS NombreRemboursements,

    SUM(RefundAmount) AS MontantTotalRembourse,

    AVG(RefundAmount) AS MontantMoyenRembourse

FROM Returns;



-- 7. Montants remboursés par motif de retour

SELECT
    ReturnReason,
    COUNT(*) AS NombreRetours,
    SUM(RefundAmount) AS MontantRembourse

FROM Returns

GROUP BY ReturnReason

ORDER BY MontantRembourse DESC;



-- 8. Comparaison des montants des commandes et des paiements

WITH Montant_Commandes AS
(
    SELECT
        OrderID,

        SUM(
            Quantity * UnitPrice
            * (1 - Discount / 100.0)
        ) AS MontantCommande

    FROM OrderDetails

    GROUP BY OrderID
),

Montant_Paiements AS
(
    SELECT
        OrderID,

        SUM(
            CASE
                WHEN PaymentStatus = 'Completed'
                THEN PaymentAmount
                ELSE 0
            END
        ) AS MontantPaye

    FROM Payments

    GROUP BY OrderID
),

Comparaison AS
(
    SELECT
        mc.OrderID,
        mc.MontantCommande,

        COALESCE(mp.MontantPaye, 0) AS MontantPaye,

        mc.MontantCommande
            - COALESCE(mp.MontantPaye, 0) AS Ecart

    FROM Montant_Commandes AS mc

    LEFT JOIN Montant_Paiements AS mp
        ON mc.OrderID = mp.OrderID
)

SELECT
    OrderID,
    MontantCommande,
    MontantPaye,
    Ecart,

    CASE
        WHEN Ecart > 0 THEN 'Paiement insuffisant'
        WHEN Ecart < 0 THEN 'Paiement excedentaire'
        ELSE 'Paiement conforme'
    END AS SituationPaiement

FROM Comparaison

ORDER BY ABS(Ecart) DESC;



/* ===============================================================================
    MISSION 8 - ANALYSE DES PAIEMENTS ET DES REMBOURSEMENTS
===============================================================================

OBJECTIF
Analyser les moyens de paiement, les échecs de transaction, les montants
encaissés, les commandes insuffisamment payées et les remboursements.

1. REPARTITION DES PAIEMENTS PAR MOYEN DE PAIEMENT
- Card : 16 378 paiements (25,20 %).
- MobileMoney : 16 336 paiements (25,13 %).
- BankTransfer : 16 146 paiements (24,84 %).
- Cash : 16 140 paiements (24,83 %).

Les quatre moyens de paiement sont utilisés de manière relativement équilibrée.

2. ANALYSE DES PAIEMENTS ECHOUES
- Nombre de tentatives de paiement : 65 000.
- Paiements échoués : 3 313.
- Taux d'échec : 5,10 %.

Le taux d'échec est calculé sur le nombre total de tentatives de paiement,
et non sur le nombre de commandes.

3. REPARTITION DES STATUTS DE PAIEMENT
- Completed : 51 918 paiements.
- Pending : 4 541 paiements.
- Failed : 3 313 paiements.
- Refunded : 3 176 paiements.
- PartiallyRefunded : 2 052 paiements.

Les paiements Completed représentent environ 79,87 % des tentatives.
Seuls les paiements Completed sont considérés comme des paiements validés
dans les comparaisons entre montants commandés et montants payés.

4. COMMANDES PARTIELLEMENT PAYEES
La comparaison entre le montant de chaque commande et les paiements
Completed permet d'identifier les commandes ayant reçu un paiement
supérieur à zéro, mais inférieur au montant de la commande.

Les écarts de 0,01 FCFA observés dans les résultats proviennent de différences
de précision décimale entre les montants calculés et les montants enregistrés.
Une comparaison à deux décimales permet d'éviter de considérer ces écarts
comme de véritables soldes impayés.

5. COMMANDES SANS PAIEMENT VALIDE
Les commandes ne possédant aucun paiement au statut Completed sont identifiées
à l'aide de NOT EXISTS.
Elles peuvent avoir des tentatives de paiement échouées, en attente ou
ne posséder aucun enregistrement de paiement.

6. ANALYSE DES REMBOURSEMENTS
- Nombre de retours : 8 000.
- Montant total remboursé : 7 576 513,74 FCFA.
- Montant moyen remboursé par retour : 947,06 FCFA.

7. REMBOURSEMENTS PAR MOTIF
- Changement d'avis : montant remboursé le plus élevé
  (1 132 091,92 FCFA).
- Produit défectueux : nombre de retours le plus élevé
  (1 184 retours).

Les motifs de retour présentent des volumes et des montants relativement
proches.

8. COMPARAISON ENTRE MONTANTS COMMANDES ET PAIEMENTS VALIDES
Sur les 60 000 commandes analysées :
- Paiement conforme : 46 376 commandes (77,29 %).
- Paiement insuffisant : 13 624 commandes (22,71 %).
- Paiement excédentaire : 0 commande.

Cette classification repose uniquement sur les paiements Completed et
sur une comparaison des montants arrondis à deux décimales.

CONCLUSION
L'analyse met en évidence un taux d'échec des paiements de 5,10 % et
13 624 commandes dont le montant payé validé est inférieur au montant
calculé de la commande.

Ces commandes ne correspondent pas nécessairement à des impayés définitifs :
certaines peuvent avoir des paiements en attente ou échoués.

Les remboursements représentent un montant total de 7 576 513,74 FCFA
pour 8 000 retours.

=============================================================================== */
