/* ============================================================

        MISSION 9 : ANALYSE LOGISTIQUE

   ============================================================ */

-- 1. Délai moyen de livraison par transporteur

SELECT
    Carrier,
    COUNT(*) AS NombreLivraisons,

    AVG(
        CAST(
            DATEDIFF(DAY, ShippingDate, DeliveryDate)
            AS DECIMAL(10,2)
        )
    ) AS DelaiMoyenJours,

    MIN(DATEDIFF(DAY, ShippingDate, DeliveryDate))
        AS DelaiMinimum,

    MAX(DATEDIFF(DAY, ShippingDate, DeliveryDate))
        AS DelaiMaximum

FROM Shipments

WHERE
    ShipmentStatus = 'Delivered'
    AND ShippingDate IS NOT NULL
    AND DeliveryDate IS NOT NULL

GROUP BY Carrier

ORDER BY DelaiMoyenJours;



-- 2. Identification des livraisons ayant pris plus de 5 jours

SELECT
    s.ShipmentID,
    s.OrderID,
    s.Carrier,
    s.ShippingDate,
    s.DeliveryDate,

    DATEDIFF(
        DAY,
        s.ShippingDate,
        s.DeliveryDate
    ) AS DelaiLivraison,

    CASE
        WHEN DATEDIFF(DAY, s.ShippingDate, s.DeliveryDate) > 5
            THEN 'Livraison longue'
        ELSE 'Livraison dans le seuil'
    END AS Evaluation

FROM Shipments AS s

WHERE
    s.ShipmentStatus = 'Delivered'
    AND s.ShippingDate IS NOT NULL
    AND s.DeliveryDate IS NOT NULL

ORDER BY DelaiLivraison DESC;



-- 3. Performance globale des transporteurs

SELECT
    Carrier,

    COUNT(*) AS NombreExpeditions,

    SUM(CASE
        WHEN ShipmentStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS LivraisonsEffectuees,

    SUM(CASE
        WHEN ShipmentStatus = 'Cancelled' THEN 1
        ELSE 0
    END) AS ExpeditionsAnnulees,

    SUM(CASE
        WHEN ShipmentStatus IN (
            'Preparing',
            'Shipped',
            'InTransit',
            'Delayed'
        )
        THEN 1
        ELSE 0
    END) AS ExpeditionsEnCours,

    CAST(
        SUM(CASE
            WHEN ShipmentStatus = 'Delivered' THEN 1.0
            ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS TauxLivraison

FROM Shipments

GROUP BY Carrier

ORDER BY TauxLivraison DESC;


-- 4. Analyse des coûts de livraison par transporteur

SELECT
    Carrier,

    COUNT(*) AS NombreExpeditions,

    SUM(ShippingCost) AS CoutTotal,

    AVG(ShippingCost) AS CoutMoyen,

    MIN(ShippingCost) AS CoutMinimum,

    MAX(ShippingCost) AS CoutMaximum

FROM Shipments

GROUP BY Carrier

ORDER BY CoutMoyen;



-- 5. Analyse des retours par transporteur

WITH Retours_Transporteurs AS
(
    SELECT
        s.Carrier,
        r.ReturnID,
        r.ReturnQuantity,
        r.RefundAmount,
        r.ReturnReason

    FROM Returns AS r

    INNER JOIN OrderDetails AS od
        ON r.OrderDetailID = od.OrderDetailID

    INNER JOIN Orders AS o
        ON od.OrderID = o.OrderID

    INNER JOIN Shipments AS s
        ON o.OrderID = s.OrderID
)

SELECT
    Carrier,

    COUNT(DISTINCT ReturnID) AS NombreRetours,

    SUM(ReturnQuantity) AS QuantiteRetournee,

    SUM(RefundAmount) AS MontantRembourse,

    AVG(RefundAmount) AS RemboursementMoyen

FROM Retours_Transporteurs

GROUP BY Carrier

ORDER BY NombreRetours DESC;




-- 6. Répartition des motifs de retour par transporteur

SELECT
    s.Carrier,
    r.ReturnReason,

    COUNT(DISTINCT r.ReturnID) AS NombreRetours,

    SUM(r.RefundAmount) AS MontantRembourse

FROM Returns AS r

INNER JOIN OrderDetails AS od
    ON r.OrderDetailID = od.OrderDetailID

INNER JOIN Orders AS o
    ON od.OrderID = o.OrderID

INNER JOIN Shipments AS s
    ON o.OrderID = s.OrderID

GROUP BY
    s.Carrier,
    r.ReturnReason

ORDER BY
    s.Carrier,
    NombreRetours DESC;




/* ============================================================
   BILAN DE LA MISSION 9 : ANALYSE LOGISTIQUE
   ============================================================

   OBJECTIF :
   Évaluer les performances logistiques des transporteurs à
   travers les délais de livraison, les coûts d'expédition,
   les taux de livraison et les retours clients.

   1. DÉLAIS MOYENS DE LIVRAISON
   - Analyse des délais moyens, minimums et maximums par
     transporteur.
   - Africa Global Logistics présente le délai moyen le plus
     faible avec environ 5,43 jours.
   - La Poste présente le délai moyen le plus élevé avec
     environ 5,56 jours.
   - L'écart entre les transporteurs reste relativement faible.


   2. IDENTIFICATION DES LIVRAISONS LONGUES
   - Identification des expéditions dont le délai de livraison
     dépasse strictement 5 jours.
   - Classification des livraisons selon le respect du seuil
     de 5 jours.
   - Les résultats permettent d'identifier individuellement
     les expéditions présentant des délais importants.


   3. PERFORMANCE GLOBALE DES TRANSPORTEURS
   - Analyse du volume total des expéditions, des livraisons
     effectuées, des expéditions annulées et des expéditions
     en cours.
   - Identification du statut Preparing, initialement absent
     de la classification des expéditions en cours.
   - Correction de la requête pour intégrer les quatre statuts
     suivants : Preparing, Shipped, InTransit et Delayed.
   - Africa Global Logistics présente initialement le taux de
     livraison le plus élevé avec 65,62 %.


   4. ANALYSE DES COÛTS DE LIVRAISON
   - Calcul des coûts totaux, moyens, minimums et maximums
     par transporteur.
   - UPS présente le coût moyen le plus faible avec environ
     7 702,19 unités monétaires.
   - Aramex présente le coût moyen le plus élevé avec environ
     7 836,24 unités monétaires.

 
   5. ANALYSE DES RETOURS PAR TRANSPORTEUR
   - Analyse du nombre de retours, des quantités retournées
     et des montants remboursés par transporteur.
   - Vérification de la cardinalité entre Orders et Shipments.
   - Aucune commande ne possède plusieurs expéditions dans
     le jeu de données actuel.
   - Les jointures utilisées ne provoquent donc pas de
     duplication liée à plusieurs expéditions par commande.


   6. RÉPARTITION DES MOTIFS DE RETOUR
   - Analyse des différents motifs de retour par transporteur.
   - Identification des volumes de retours et des montants
     remboursés associés à chaque motif.
   - Distinction nécessaire entre les retours imputables à
     un problème logistique et ceux relevant d'autres causes,
     comme le changement d'avis du client.


   CONTRÔLES DE QUALITÉ EFFECTUÉS
   - Vérification de l'existence de plusieurs expéditions
     pour une même commande.
   - Vérification de l'ensemble des statuts présents dans
     la table Shipments.
   - Identification du statut Preparing, responsable de
     l'écart initial dans la classification des expéditions.
   - Les dates de livraison futures relevées dans certaines
     expéditions marquées Delivered restent à examiner.

  
   CONCLUSION
   Cette mission a permis d'évaluer les performances
   logistiques des différents transporteurs selon plusieurs
   indicateurs opérationnels et financiers.

   Les analyses mettent en évidence des différences de
   performance concernant les délais de livraison, les coûts
   d'expédition et les volumes de retours.

   Les contrôles de cohérence réalisés ont également permis
   d'améliorer la fiabilité des indicateurs et de détecter
   certaines anomalies potentielles dans les données.

   ============================================================ */

