/* ============================================================

        MISSION 10 : ANALYSE DES STOCKS

   ============================================================ */

   -- 1. Identifier les produits en rupture

   SELECT
    p.ProductID,
    p.ProductName,
    w.WarehouseName,
    i.StockQuantity,
    i.ReorderLevel
FROM Inventory i
INNER JOIN Products p
    ON i.ProductID = p.ProductID
INNER JOIN Warehouses w
    ON i.WarehouseID = w.WarehouseID
WHERE i.StockQuantity = 0
ORDER BY p.ProductName;



-- 2. Identifier les stocks inférieurs au seuil de réapprovisionnement

SELECT
    p.ProductID,
    p.ProductName,
    w.WarehouseName,
    i.StockQuantity,
    i.ReorderLevel,
    i.ReorderLevel - i.StockQuantity AS Quantite_A_Reapprovisionner,
    CASE
        WHEN i.StockQuantity = 0 THEN 'Rupture'
        WHEN i.StockQuantity < i.ReorderLevel THEN 'Réapprovisionnement urgent'
        ELSE 'Stock suffisant'
    END AS EtatStock
FROM Inventory i
INNER JOIN Products p
    ON i.ProductID = p.ProductID
INNER JOIN Warehouses w
    ON i.WarehouseID = w.WarehouseID
WHERE i.StockQuantity < i.ReorderLevel
ORDER BY Quantite_A_Reapprovisionner DESC;



-- 3. Calculer la valeur financière du stock de produit

SELECT
    p.ProductID,
    p.ProductName,
    i.StockQuantity,
    p.UnitCost,
    i.StockQuantity * p.UnitCost AS Valeur_Produit_Stock
FROM Inventory i
INNER JOIN Products p
    ON i.ProductID = p.ProductID
ORDER BY Valeur_Produit_Stock DESC;



-- 4. Calculer la valeur financière totale du stock 

SELECT
    SUM(i.StockQuantity * p.UnitCost) AS ValeurTotaleStock
FROM Inventory i
INNER JOIN Products p
    ON i.ProductID = p.ProductID;



-- 5. Répartir les stocks par entrepôt

SELECT
    w.WarehouseID,
    w.WarehouseName,
    COUNT(DISTINCT i.ProductID) AS NombreProduits,
    SUM(i.StockQuantity) AS QuantiteTotaleStock,
    SUM(i.StockQuantity * p.UnitCost) AS ValeurTotaleStock,
    w.Capacity
FROM Warehouses w
INNER JOIN Inventory i
    ON w.WarehouseID = i.WarehouseID
INNER JOIN Products p
    ON i.ProductID = p.ProductID
GROUP BY
    w.WarehouseID,
    w.WarehouseName,
    w.Capacity
ORDER BY ValeurTotaleStock DESC;



-- 6. Identifier les produits à faible rotation (produit qui sort peu du stock sur une période donnée)

WITH Sorties_Produits AS
(
    SELECT
        ProductID,
        SUM(Quantity) AS QuantiteSortie,
        COUNT(*) AS NombreMouvements
    FROM StockMovements
    WHERE MovementType = 'OUT'
      AND MovementDate >= DATEADD(
          MONTH, -12,
          (SELECT MAX(MovementDate) FROM StockMovements)
      )
    GROUP BY ProductID
)


SELECT
    p.ProductID,
    p.ProductName,
    COALESCE(s.QuantiteSortie, 0) AS QuantiteSortie,
    COALESCE(s.NombreMouvements, 0) AS NombreMouvements,
    CASE
        WHEN COALESCE(s.QuantiteSortie, 0) = 0 THEN 'Aucune sortie'
        WHEN s.QuantiteSortie <= 10 THEN 'Faible rotation'
        WHEN s.QuantiteSortie <= 50 THEN 'Rotation moyenne'
        ELSE 'Forte rotation'
    END AS NiveauRotation
FROM Products p
LEFT JOIN Sorties_Produits s
    ON p.ProductID = s.ProductID
WHERE p.IsActive = 1
ORDER BY QuantiteSortie ASC;



-- 7. Créer une vue pour suivre les stocks

GO
CREATE VIEW vw_StockOverview
AS
SELECT
    p.ProductID,
    p.ProductName,
    w.WarehouseID,
    w.WarehouseName,
    i.StockQuantity,
    i.ReorderLevel,
    p.UnitCost,
    i.StockQuantity * p.UnitCost AS ValeurStock,
    CASE
        WHEN i.StockQuantity = 0 THEN 'Rupture'
        WHEN i.StockQuantity < i.ReorderLevel THEN 'Stock faible'
        ELSE 'Stock suffisant'
    END AS EtatStock,
    i.LastUpdated
FROM Inventory i
INNER JOIN Products p
    ON i.ProductID = p.ProductID
INNER JOIN dbo.Warehouses w
    ON i.WarehouseID = w.WarehouseID;


SELECT *
FROM vw_StockOverview;

-- afficher uniquement les produits en rupture
SELECT *
FROM dbo.vw_StockOverview
WHERE EtatStock = 'Rupture';



--------------------------------------------
SELECT
    MovementType,
    COUNT(*) AS NombreMouvements,
    SUM(Quantity) AS QuantiteTotale
FROM StockMovements
GROUP BY MovementType
ORDER BY NombreMouvements DESC;


EXEC sp_help 'Warehouses';


SELECT
    ProductID,
    WarehouseID,
    COUNT(*) AS NombreEnregistrements
FROM Inventory
GROUP BY
    ProductID,
    WarehouseID
HAVING COUNT(*) > 1;




/* =====================================================================
   MISSION 10 : ANALYSE DES STOCKS
   =====================================================================

   OBJECTIF :
   Analyser les niveaux de stock, identifier les ruptures, évaluer
   la valeur financière des stocks et étudier la rotation des produits.


   1. IDENTIFICATION DES PRODUITS EN RUPTURE
   - 5 produits ont été identifiés avec un stock nul.
   - Ces produits sont répartis dans plusieurs entrepôts.
   - Leurs seuils de réapprovisionnement permettent de mesurer
     les besoins de réapprovisionnement.

   CONCLUSION :
   Ces produits nécessitent une intervention prioritaire afin
   d'éviter les indisponibilités prolongées.


   2. IDENTIFICATION DES STOCKS INFÉRIEURS AU SEUIL DE RÉAPPROVISIONNEMENT
   - Les produits dont le stock est inférieur au ReorderLevel
     ont été identifiés.
   - La quantité à réapprovisionner a été calculée avec :
     ReorderLevel - StockQuantity.
   - Une classification métier a été réalisée pour distinguer
     les ruptures, les réapprovisionnements urgents et les stocks
     suffisamment approvisionnés.

   CONCLUSION :
   Le suivi du seuil de réapprovisionnement permet d'anticiper
   les ruptures et de mieux organiser les commandes fournisseurs.


   3. ÉVALUATION DE LA VALEUR FINANCIÈRE DU STOCK PAR PRODUIT
   - La valeur du stock a été calculée à partir de la quantité
     disponible multipliée par le coût unitaire du produit.
   - L'analyse initiale présente la valeur du stock par couple
     produit-entrepôt.
   - Une agrégation complémentaire par produit permet d'obtenir
     une valeur consolidée sur l'ensemble des entrepôts.

   FORMULE :
   Valeur du stock = StockQuantity * UnitCost


   4. CALCUL DE LA VALEUR FINANCIÈRE TOTALE DU STOCK
     Valeur totale du stock : 276 005 175,97
   - Cette valeur représente le coût total du stock disponible,
     calculé sur l'ensemble des produits et des entrepôts.

   CONCLUSION :
   Cet indicateur permet d'évaluer le capital immobilisé dans
   les stocks et de suivre son évolution financière.


   5. ANALYSE DE LA RÉPARTITION DES STOCKS PAR ENTREPÔT
   - 20 entrepôts ont été analysés.
   - Le nombre de produits distincts, la quantité totale en stock
     et la valeur financière du stock ont été calculés pour chaque
     entrepôt.
   - Les entrepôts ont été classés selon la valeur financière
     de leurs stocks.

  
   6. IDENTIFICATION DES PRODUITS À FAIBLE ROTATION
   - Les mouvements de type OUT ont été utilisés pour mesurer
     les sorties de stock sur une période de 12 mois.
   - La période est calculée à partir de la date maximale
     enregistrée dans StockMovements.
   - Les produits actifs ont été classés selon leur volume
     de sorties :
       * Aucune sortie : 0 unité sortie.
       * Faible rotation : de 1 à 10 unités.
       * Rotation moyenne : de 11 à 50 unités.
       * Forte rotation : plus de 50 unités.

   CONTRÔLE DES DONNÉES :
   Les types de mouvements présents dans StockMovements sont :
       * OUT          : 9 593 mouvements
       * IN           : 9 581 mouvements
       * ADJUSTMENT   : 4 826 mouvements
       * TRANSFER_IN  : 3 000 mouvements
       * TRANSFER_OUT : 3 000 mouvements

   - Le type OUT est bien présent dans les données.
   - Les transferts entre entrepôts sont distingués des sorties
     classiques et ne sont pas inclus dans cette analyse.

   CONCLUSION :
   Cette analyse permet d'identifier les produits ayant peu ou
   pas de sorties enregistrées pendant la période étudiée.
   Ces produits peuvent nécessiter une révision de la politique
   d'approvisionnement ou une action commerciale.


   7. CRÉATION DE LA VUE DE SUIVI DES STOCKS

   Vue créée : dbo.vw_StockOverview

   La vue centralise les informations suivantes :
       * Identifiant et nom du produit.
       * Identifiant et nom de l'entrepôt.
       * Quantité disponible.
       * Seuil de réapprovisionnement.
       * Coût unitaire.
       * Valeur financière du stock.
       * État du stock.
       * Date de dernière mise à jour.

   Trois états sont définis :
       * Rupture
       * Stock faible
       * Stock suffisant

   La vue a été testée avec succès pour retrouver les 5 produits
   en rupture de stock.


   8. CONTRÔLES DE COHÉRENCE DES DONNÉES
   - Aucun doublon n'a été détecté sur les couples ProductID /
     WarehouseID dans la table Inventory.
   - Chaque produit possède donc au maximum un enregistrement
     par entrepôt.
   - Les cinq types de mouvements attendus dans les données
     ont été identifiés.


   BILAN GLOBAL DE LA MISSION 10
  
   La mission a permis de construire une analyse complète
   de la gestion des stocks :

   - Identification des ruptures et des stocks faibles.
   - Calcul de la valeur financière des stocks.
   - Analyse de la répartition des stocks par entrepôt.
   - Identification des produits à faible rotation.
   - Création d'une vue SQL pour faciliter le suivi des stocks.
   - Vérification de la cohérence des données d'inventaire.

   COMPÉTENCES SQL MOBILISÉES :
   SELECT, INNER JOIN, LEFT JOIN, GROUP BY, HAVING,
   COUNT, COUNT DISTINCT, SUM, CASE WHEN, COALESCE,
   CTE, sous-requêtes, DATEADD, fonctions d'agrégation
   et création de vues SQL.

   ===================================================================== */
