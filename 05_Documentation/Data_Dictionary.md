# Data Dictionary – EcommerceAnalyticsDB

## 1. Présentation

Ce document présente le dictionnaire des données de la base relationnelle `EcommerceAnalyticsDB`, développée dans le cadre du projet **E-commerce Sales Performance**.

Il décrit les 16 tables de la base de données, leurs colonnes, leurs types SQL Server, leurs contraintes et leurs significations métier.

Le dictionnaire des données constitue une référence technique permettant de :

- Comprendre la structure des différentes tables.
- Identifier le rôle de chaque colonne.
- Comprendre les relations entre les entités.
- Faciliter l'écriture et la maintenance des requêtes SQL.
- Assurer une meilleure compréhension des données utilisées dans les analyses métier.

### Informations générales

| Propriété | Valeur |
|---|---|
| Database | `EcommerceAnalyticsDB` |
| SGBD | Microsoft SQL Server |
| Nombre de tables | 16 |
| Langage | T-SQL |
| Gestion des identifiants | Génération Python |
| Format des données sources | CSV |
| Type de modèle | Base de données relationnelle |

---

## 2. Conventions utilisées

### 2.1. Conventions des clés

| Abréviation | Signification |
|---|---|
| PK | Primary Key – Clé primaire |
| FK | Foreign Key – Clé étrangère |
| UK | Unique Key – Contrainte d'unicité |
| PK, FK | Colonne participant à une clé primaire et à une clé étrangère |

### 2.2. Nullabilité

| Valeur | Signification |
|---|---|
| NOT NULL | La colonne doit obligatoirement contenir une valeur |
| NULL | La colonne peut contenir une valeur NULL |

### 2.3. Types de données SQL Server

| Type | Description |
|---|---|
| INT | Nombre entier sur 4 octets |
| BIGINT | Nombre entier sur 8 octets |
| SMALLINT | Nombre entier sur 2 octets |
| TINYINT | Nombre entier positif de 0 à 255 |
| BIT | Valeur booléenne (0 ou 1) |
| VARCHAR(n) | Chaîne de caractères de longueur variable non Unicode |
| NVARCHAR(n) | Chaîne de caractères Unicode de longueur variable |
| DATE | Date sans composante horaire |
| DATETIME2(7) | Date et heure avec une précision de 100 nanosecondes |
| DECIMAL(p,s) | Nombre décimal exact avec une précision et une échelle définies |

**Convention importante :** les identifiants des clés primaires sont générés directement par Python avant l'exportation des fichiers CSV. Ils ne reposent pas sur le mécanisme `IDENTITY(1,1)` de SQL Server.

---

# 3. Dictionnaire des données par table

## 3.1. Categories

**Description :** Cette table constitue le référentiel des catégories de produits. Elle permet d'organiser le catalogue selon les différentes catégories et les départements auxquels elles appartiennent.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `CategoryID` | INT | NOT NULL | PK | Identifiant unique de la catégorie |
| `CategoryName` | NVARCHAR(100) | NOT NULL | UK | Nom de la catégorie |
| `Department` | NVARCHAR(100) | NOT NULL | - | Département auquel appartient la catégorie |

**Utilisation métier :**
- Analyse des ventes par catégorie.
- Comparaison des performances entre départements.
- Analyse de la contribution des différentes catégories au chiffre d'affaires.

## 3.2. Cities

**Description :** Cette table centralise les informations géographiques relatives aux villes utilisées dans le système.

Elle sert de référentiel géographique pour les clients, les entrepôts et les destinations des commandes.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `CityID` | INT | NOT NULL | PK | Identifiant unique de la ville |
| `CityName` | NVARCHAR(100) | NOT NULL | - | Nom de la ville |
| `Region` | NVARCHAR(100) | NOT NULL | - | Région géographique de la ville |
| `Country` | NVARCHAR(100) | NOT NULL | - | Pays dans lequel se trouve la ville |

**Utilisation métier :**
- Analyse géographique des ventes.
- Étude de la répartition des clients.
- Analyse des destinations des commandes.
- Analyse de la répartition des entrepôts.

## 3.3. Customers

**Description :** Cette table contient les informations relatives aux clients de l'entreprise.

Elle permet d'identifier les clients, de connaître certaines caractéristiques démographiques et de suivre leur ancienneté ainsi que leur comportement commercial.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `CustomerID` | INT | NOT NULL | PK | Identifiant unique du client |
| `FirstName` | NVARCHAR(50) | NOT NULL | - | Prénom du client |
| `LastName` | NVARCHAR(50) | NOT NULL | - | Nom de famille du client |
| `Gender` | VARCHAR(20) | NULL | - | Genre du client |
| `BirthDate` | DATE | NULL | - | Date de naissance du client |
| `RegistrationDate` | DATE | NOT NULL | - | Date d'inscription du client |
| `CityID` | INT | NOT NULL | FK | Identifiant de la ville de résidence du client |
| `CustomerSegment` | VARCHAR(30) | NULL | - | Segment commercial auquel appartient le client |

**Utilisation métier :**
- Segmentation des clients.
- Analyse démographique.
- Analyse de la fidélisation.
- Analyse des cohortes.
- Étude du comportement d'achat.
- Analyse géographique de la clientèle.

## 3.4. DimDate

**Description :** Cette table constitue la dimension temporelle du modèle analytique.

Elle contient les attributs calendaires nécessaires aux analyses chronologiques et aux comparaisons de performances entre différentes périodes.

La dimension calendrier couvre la période du 1er janvier 2021 au 31 décembre 2026 et contient 1 461 enregistrements répartis sur neuf colonnes.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `DateKey` | INT | NOT NULL | PK | Identifiant unique de la date |
| `FullDate` | DATE | NOT NULL | UK | Date complète |
| `Day` | TINYINT | NOT NULL | - | Jour du mois |
| `Month` | TINYINT | NOT NULL | - | Numéro du mois |
| `MonthName` | NVARCHAR(20) | NOT NULL | - | Nom du mois |
| `Quarter` | TINYINT | NOT NULL | - | Numéro du trimestre |
| `Year` | SMALLINT | NOT NULL | - | Année |
| `WeekNumber` | TINYINT | NOT NULL | - | Numéro de la semaine |
| `IsWeekend` | BIT | NOT NULL | - | Indique si la date correspond à un samedi ou un dimanche |

**Utilisation métier :**
- Analyse des ventes par année, trimestre et mois.
- Analyse des tendances temporelles.
- Étude de la saisonnalité.
- Comparaison des performances entre périodes.
- Analyse des ventes en semaine et pendant les week-ends.

## 3.5. Employees

**Description :** Cette table contient les informations relatives aux employés de l'entreprise.

Elle permet d'identifier les employés, leur département, leur date d'embauche et leur responsable hiérarchique.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `EmployeeID` | INT | NOT NULL | PK | Identifiant unique de l'employé |
| `EmployeeName` | NVARCHAR(120) | NOT NULL | - | Nom complet de l'employé |
| `Department` | NVARCHAR(100) | NOT NULL | - | Département auquel appartient l'employé |
| `HireDate` | DATE | NOT NULL | - | Date d'embauche |
| `ManagerID` | INT | NULL | FK | Identifiant du responsable hiérarchique |

**Utilisation métier :**
- Analyse des performances commerciales individuelles.
- Comparaison des performances entre employés.
- Analyse par département.
- Étude de la structure hiérarchique.
- Analyse de l'ancienneté des employés.

La colonne `ManagerID` établit une relation auto-référentielle avec `EmployeeID` dans la même table.

Elle peut contenir NULL lorsqu'un employé ne possède pas de responsable hiérarchique renseigné.

## 3.6. Inventory

**Description :** Cette table représente les niveaux de stock des produits dans les différents entrepôts.

Elle permet de surveiller les quantités disponibles et d'identifier les produits nécessitant un réapprovisionnement.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `InventoryID` | INT | NOT NULL | PK | Identifiant unique de l'enregistrement de stock |
| `ProductID` | INT | NOT NULL | FK, UK | Identifiant du produit concerné |
| `WarehouseID` | INT | NOT NULL | FK, UK | Identifiant de l'entrepôt concerné |
| `StockQuantity` | INT | NOT NULL | - | Quantité actuellement disponible en stock |
| `ReorderLevel` | INT | NOT NULL | - | Seuil de stock déclenchant un besoin de réapprovisionnement |
| `LastUpdated` | DATETIME2(7) | NOT NULL | - | Date et heure de la dernière mise à jour du stock |

**Contrainte d'unicité :**

La combinaison suivante est unique :

`(ProductID, WarehouseID)`

Elle garantit qu'un même produit ne possède qu'un seul enregistrement de stock dans un entrepôt donné.

**Utilisation métier :**
- Suivi des niveaux de stock.
- Identification des risques de rupture.
- Détection des besoins de réapprovisionnement.
- Analyse des stocks par produit et par entrepôt.

## 3.7. OrderDetails

**Description :** Cette table contient le détail des produits composant chaque commande.

Chaque enregistrement représente une ligne de commande associant un produit à une commande, avec sa quantité, son prix unitaire et sa remise éventuelle.

| Colonne | Type SQL Server | Nullabilité | Clé | Valeur par défaut | Description |
|---|---|---|---|---|---|
| `OrderDetailID` | INT | NOT NULL | PK | - | Identifiant unique de la ligne de commande |
| `OrderID` | INT | NOT NULL | FK | - | Identifiant de la commande associée |
| `ProductID` | INT | NOT NULL | FK | - | Identifiant du produit commandé |
| `Quantity` | INT | NOT NULL | - | Quantité commandée |
| `UnitPrice` | DECIMAL(12,2) | NOT NULL | - | Prix unitaire appliqué au produit |
| `Discount` | DECIMAL(5,2) | NOT NULL | - | Remise appliquée à la ligne de commande | 0 |

**Utilisation métier :**
- Calcul du chiffre d'affaires.
- Analyse des quantités vendues.
- Analyse des ventes par produit.
- Analyse des remises.
- Calcul des montants commerciaux.
- Analyse de la rentabilité des produits.

**Remarque :** la colonne `Discount` possède une valeur par défaut de 0 lorsque aucune remise n'est spécifiée.

## 3.8. Orders

**Description :** Cette table enregistre les commandes passées par les clients.

Elle constitue une table transactionnelle centrale pour l'analyse des performances commerciales.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `OrderID` | INT | NOT NULL | PK | Identifiant unique de la commande |
| `CustomerID` | INT | NOT NULL | FK | Identifiant du client ayant effectué la commande |
| `EmployeeID` | INT | NOT NULL | FK | Identifiant de l'employé associé à la commande |
| `OrderDate` | DATETIME2(7) | NOT NULL | - | Date et heure de création de la commande |
| `OrderStatus` | VARCHAR(30) | NOT NULL | - | Statut de la commande |
| `ShippingCityID` | INT | NOT NULL | FK | Identifiant de la ville de destination |
| `PromotionID` | INT | NULL | FK | Identifiant de la promotion éventuellement associée à la commande |

**Utilisation métier :**
- Analyse globale des ventes.
- Suivi du volume des commandes.
- Analyse de l'évolution des commandes dans le temps.
- Analyse des performances commerciales.
- Analyse des ventes par client, employé et destination.
- Étude de l'utilisation des promotions.

## 3.9. Payments

**Description :** Cette table enregistre les opérations de paiement associées aux commandes.

Elle permet d'analyser les méthodes de paiement utilisées, les montants des transactions et leurs différents statuts.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `PaymentID` | INT | NOT NULL | PK | Identifiant unique du paiement |
| `OrderID` | INT | NOT NULL | FK | Identifiant de la commande associée |
| `PaymentDate` | DATETIME2(7) | NOT NULL | - | Date et heure du paiement |
| `PaymentMethod` | VARCHAR(30) | NOT NULL | - | Moyen de paiement utilisé |
| `PaymentAmount` | DECIMAL(12,2) | NOT NULL | - | Montant du paiement |
| `PaymentStatus` | VARCHAR(30) | NOT NULL | - | Statut du paiement |

**Utilisation métier :**
- Analyse des moyens de paiement.
- Suivi des transactions financières.
- Analyse des paiements selon leur statut.
- Analyse des montants encaissés.
- Comparaison des méthodes de paiement.

## 3.10. Products

**Description :** Cette table centralise les informations relatives aux produits commercialisés par l'entreprise.

Elle contient les informations descriptives, commerciales et tarifaires nécessaires aux analyses de ventes, de rentabilité et de gestion des stocks.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `ProductID` | INT | NOT NULL | PK | Identifiant unique du produit |
| `ProductName` | NVARCHAR(150) | NOT NULL | - | Nom du produit |
| `CategoryID` | INT | NOT NULL | FK | Identifiant de la catégorie du produit |
| `SupplierID` | INT | NOT NULL | FK | Identifiant du fournisseur du produit |
| `UnitCost` | DECIMAL(10,2) | NOT NULL | - | Coût unitaire d'acquisition du produit |
| `UnitPrice` | DECIMAL(10,2) | NOT NULL | - | Prix de vente unitaire du produit |
| `LaunchDate` | DATE | NOT NULL | - | Date de lancement du produit |
| `IsActive` | BIT | NOT NULL | - | Indique si le produit est actif dans le catalogue |
| `StockQuantity` | INT | NOT NULL | - | Quantité de stock associée au produit |
| `ReorderLevel` | INT | NOT NULL | - | Seuil de réapprovisionnement du produit |

**Utilisation métier :**
- Analyse des ventes par produit.
- Analyse des performances par catégorie.
- Calcul des marges commerciales.
- Identification des produits les plus rentables.
- Analyse du cycle de vie des produits.
- Suivi des niveaux de stock.

## 3.11. Promotions

**Description :** Cette table centralise les informations relatives aux promotions commerciales proposées par l'entreprise.

Elle permet d'identifier les promotions, leurs taux de remise et leurs périodes de validité.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `PromotionID` | INT | NOT NULL | PK | Identifiant unique de la promotion |
| `PromotionName` | NVARCHAR(120) | NOT NULL | - | Nom de la promotion |
| `DiscountRate` | DECIMAL(5,2) | NOT NULL | - | Taux de remise associé à la promotion |
| `StartDate` | DATE | NOT NULL | - | Date de début de la promotion |
| `EndDate` | DATE | NOT NULL | - | Date de fin de la promotion |

**Utilisation métier :**
- Analyse de l'utilisation des promotions.
- Étude des périodes promotionnelles.
- Comparaison des performances commerciales.
- Analyse de l'influence des remises sur les ventes.

## 3.12. Returns

**Description :** Cette table enregistre les retours de produits effectués par les clients.

Elle permet de suivre les retours, leurs quantités, leurs motifs et les montants remboursés.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `ReturnID` | INT | NOT NULL | PK | Identifiant unique du retour |
| `OrderDetailID` | INT | NOT NULL | FK | Identifiant de la ligne de commande concernée |
| `ReturnDate` | DATE | NOT NULL | - | Date du retour |
| `ReturnQuantity` | INT | NOT NULL | - | Quantité de produits retournés |
| `ReturnReason` | NVARCHAR(150) | NOT NULL | - | Motif du retour |
| `RefundAmount` | DECIMAL(12,2) | NOT NULL | - | Montant remboursé au client |

**Utilisation métier :**
- Analyse du volume des retours.
- Identification des produits les plus retournés.
- Analyse des motifs de retour.
- Suivi des remboursements.
- Évaluation de l'impact financier des retours.

## 3.13. Shipments

**Description :** Cette table centralise les informations relatives aux expéditions des commandes.

Elle permet de suivre les opérations logistiques, les transporteurs, les coûts d'expédition et les dates de livraison.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `ShipmentID` | INT | NOT NULL | PK | Identifiant unique de l'expédition |
| `OrderID` | INT | NOT NULL | FK | Identifiant de la commande associée |
| `ShippingDate` | DATE | NULL | - | Date d'expédition de la commande |
| `DeliveryDate` | DATE | NULL | - | Date de livraison de la commande |
| `Carrier` | NVARCHAR(100) | NOT NULL | - | Nom du transporteur |
| `ShippingCost` | DECIMAL(12,2) | NOT NULL | - | Coût de l'expédition |
| `ShipmentStatus` | VARCHAR(30) | NOT NULL | - | Statut de l'expédition |

**Utilisation métier :**
- Analyse des délais de livraison.
- Évaluation des performances des transporteurs.
- Analyse des coûts logistiques.
- Suivi des statuts d'expédition.
- Identification des éventuels retards de livraison.

**Remarque :** les colonnes `ShippingDate` et `DeliveryDate` peuvent être NULL, notamment lorsqu'une expédition ou une livraison n'a pas encore eu lieu.

## 3.14. StockMovements

**Description :** Cette table conserve l'historique des mouvements de stock effectués dans les différents entrepôts.

Elle permet de suivre les entrées et les sorties de produits ainsi que les variations de stock au fil du temps.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `MovementID` | BIGINT | NOT NULL | PK | Identifiant unique du mouvement de stock |
| `ProductID` | INT | NOT NULL | FK | Identifiant du produit concerné |
| `WarehouseID` | INT | NOT NULL | FK | Identifiant de l'entrepôt concerné |
| `MovementDate` | DATETIME2(7) | NOT NULL | - | Date et heure du mouvement |
| `MovementType` | VARCHAR(20) | NOT NULL | - | Type de mouvement de stock |
| `Quantity` | INT | NOT NULL | - | Quantité concernée par le mouvement |
| `ReferenceID` | INT | NULL | - | Identifiant de référence associé au mouvement, lorsqu'il existe |

**Utilisation métier :**
- Analyse des entrées et sorties de stock.
- Suivi des mouvements par produit.
- Suivi des mouvements par entrepôt.
- Analyse historique des variations de stock.
- Identification des principales causes de variation des stocks.

**Remarque :** `MovementID` utilise le type `BIGINT`, contrairement à la majorité des autres identifiants de la base.

## 3.15. Suppliers

**Description :** Cette table centralise les informations relatives aux fournisseurs qui approvisionnent l'entreprise en produits.

Elle permet d'identifier les partenaires commerciaux et de connaître leur pays d'origine ainsi que leurs coordonnées de contact.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `SupplierID` | INT | NOT NULL | PK | Identifiant unique du fournisseur |
| `SupplierName` | NVARCHAR(150) | NOT NULL | - | Nom du fournisseur |
| `Country` | NVARCHAR(100) | NOT NULL | - | Pays d'origine du fournisseur |
| `ContactEmail` | NVARCHAR(150) | NULL | - | Adresse e-mail de contact du fournisseur |

**Utilisation métier :**
- Analyse des fournisseurs.
- Répartition géographique des fournisseurs.
- Analyse des produits par fournisseur.
- Identification des partenaires commerciaux.

## 3.16. Warehouses

**Description :** Cette table contient les informations relatives aux différents entrepôts utilisés pour le stockage des produits.

Elle permet de localiser les infrastructures logistiques et de connaître leur capacité de stockage.

| Colonne | Type SQL Server | Nullabilité | Clé | Description |
|---|---|---|---|---|
| `WarehouseID` | INT | NOT NULL | PK | Identifiant unique de l'entrepôt |
| `WarehouseName` | NVARCHAR(120) | NOT NULL | - | Nom de l'entrepôt |
| `CityID` | INT | NOT NULL | FK | Identifiant de la ville dans laquelle se trouve l'entrepôt |
| `Capacity` | INT | NOT NULL | - | Capacité de stockage de l'entrepôt |

**Utilisation métier :**
- Analyse de la répartition géographique des entrepôts.
- Suivi des capacités de stockage.
- Analyse des stocks par entrepôt.
- Gestion des opérations logistiques.

---

# 4. Synthèse des clés primaires et étrangères

## 4.1. Clés primaires (Primary Keys)

Chaque table possède une clé primaire garantissant l'identification unique de ses enregistrements.

| Table | Clé primaire | Type SQL Server |
|---|---|---|
| Categories | `CategoryID` | INT |
| Cities | `CityID` | INT |
| Customers | `CustomerID` | INT |
| DimDate | `DateKey` | INT |
| Employees | `EmployeeID` | INT |
| Inventory | `InventoryID` | INT |
| OrderDetails | `OrderDetailID` | INT |
| Orders | `OrderID` | INT |
| Payments | `PaymentID` | INT |
| Products | `ProductID` | INT |
| Promotions | `PromotionID` | INT |
| Returns | `ReturnID` | INT |
| Shipments | `ShipmentID` | INT |
| StockMovements | `MovementID` | BIGINT |
| Suppliers | `SupplierID` | INT |
| Warehouses | `WarehouseID` | INT |

## 4.2. Clés étrangères (Foreign Keys)

Les clés étrangères assurent la cohérence des relations entre les différentes tables.

| Table enfant | Colonne FK | Table parent | Colonne référencée |
|---|---|---|---|
| Customers | `CityID` | Cities | `CityID` |
| Products | `CategoryID` | Categories | `CategoryID` |
| Products | `SupplierID` | Suppliers | `SupplierID` |
| Employees | `ManagerID` | Employees | `EmployeeID` |
| Warehouses | `CityID` | Cities | `CityID` |
| Orders | `CustomerID` | Customers | `CustomerID` |
| Orders | `EmployeeID` | Employees | `EmployeeID` |
| Orders | `ShippingCityID` | Cities | `CityID` |
| Orders | `PromotionID` | Promotions | `PromotionID` |
| OrderDetails | `OrderID` | Orders | `OrderID` |
| OrderDetails | `ProductID` | Products | `ProductID` |
| Payments | `OrderID` | Orders | `OrderID` |
| Shipments | `OrderID` | Orders | `OrderID` |
| Returns | `OrderDetailID` | OrderDetails | `OrderDetailID` |
| Inventory | `ProductID` | Products | `ProductID` |
| Inventory | `WarehouseID` | Warehouses | `WarehouseID` |
| StockMovements | `ProductID` | Products | `ProductID` |
| StockMovements | `WarehouseID` | Warehouses | `WarehouseID` |

---

# 5. Contraintes d'unicité et valeurs par défaut

## 5.1. Contraintes d'unicité

Les contraintes d'unicité permettent d'éviter les doublons sur certaines colonnes ou combinaisons de colonnes.

| Table | Colonne(s) | Règle métier |
|---|---|---|
| Categories | `CategoryName` | Chaque nom de catégorie doit être unique |
| DimDate | `FullDate` | Chaque date complète doit être unique |
| Inventory | `ProductID`, `WarehouseID` | Un seul enregistrement de stock par produit et par entrepôt |

**Remarque technique :** dans `Inventory`, l'unicité porte sur la combinaison des deux colonnes et non sur chacune individuellement.

## 5.2. Valeurs par défaut

| Table | Colonne | Valeur par défaut | Signification |
|---|---|---|---|
| OrderDetails | `Discount` | 0 | Aucune remise lorsqu'aucune valeur n'est fournie |

---

# 6. Règles de gestion et contraintes d'intégrité

La base de données utilise plusieurs mécanismes de contrôle afin de garantir la cohérence des informations enregistrées.

| Contrainte | Objectif |
|---|---|
| PRIMARY KEY | Garantir l'unicité des identifiants |
| FOREIGN KEY | Maintenir l'intégrité référentielle |
| UNIQUE | Empêcher les doublons |
| NOT NULL | Imposer la présence des informations obligatoires |
| DEFAULT | Définir des valeurs par défaut |
| CHECK | Appliquer des règles de validation métier |

Les contraintes `CHECK` sont notamment utilisées pour contrôler la validité de certaines valeurs relatives aux produits, promotions, entrepôts, commandes, lignes de commande, paiements, expéditions, retours, stocks, mouvements de stock et dates.

Les définitions SQL exactes de ces contraintes sont disponibles dans le script `03_Create_Constraints.sql`.

---

# 7. Gestion des identifiants

Les identifiants des 16 tables sont générés directement dans Python.

Cette approche permet de maîtriser la création des identifiants et de garantir la cohérence des relations entre les fichiers CSV avant leur importation dans SQL Server.

Le processus repose sur les étapes suivantes :

1. Génération des identifiants uniques dans Python.
2. Réutilisation des identifiants générés pour construire les clés étrangères.
3. Exportation des données dans des fichiers CSV.
4. Vérification de la cohérence des relations entre les fichiers.
5. Importation des données dans SQL Server.
6. Application des contraintes d'intégrité référentielle.

Aucune génération automatique des clés primaires par `IDENTITY(1,1)` n'est utilisée.

Une particularité concerne `StockMovements`, dont la clé primaire `MovementID` est de type `BIGINT`, tandis que les identifiants principaux des autres tables sont de type `INT`.

---

# 8. Organisation fonctionnelle des données

Les 16 tables peuvent être regroupées selon les principaux domaines fonctionnels du système.

| Domaine | Tables | Rôle |
|---|---|---|
| Géographie | Cities | Référentiel géographique |
| Clients | Customers | Gestion et segmentation des clients |
| Catalogue produits | Categories, Products, Suppliers | Organisation et gestion des produits |
| Ressources humaines | Employees | Gestion des employés et hiérarchie |
| Marketing | Promotions | Gestion des promotions |
| Ventes | Orders, OrderDetails | Gestion des commandes et des ventes |
| Finance | Payments, Returns | Paiements et remboursements |
| Logistique | Warehouses, Shipments | Gestion des entrepôts et des expéditions |
| Stocks | Inventory, StockMovements | Suivi des quantités et des mouvements |
| Analyse temporelle | DimDate | Référentiel calendaire |

Cette organisation facilite l'exploitation des données selon plusieurs axes d'analyse : commercial, financier, géographique, logistique et opérationnel.

---

# 9. Conclusion

Le dictionnaire des données de `EcommerceAnalyticsDB` fournit une description détaillée des 16 tables et de leurs colonnes.

Il constitue une référence technique pour comprendre les données, les relations entre les entités et les règles de gestion appliquées dans la base.

Cette documentation facilite également la réalisation des analyses SQL, la maintenance de la base et l'évolution future du projet.

---

## Documentation complémentaire

| Document | Description |
|---|---|
| [Database Schema](Database_Schema.md) | Architecture relationnelle et relations entre les tables |
| [Data Generation](Data_Generation.md) | Génération des données et contrôles qualité |
| [Business Analysis](Business_Analysis.md) | Analyses métier réalisées avec SQL |
| [Query Optimization](Query_Optimization.md) | Indexation et optimisation des requêtes |

---

**Projet :** E-commerce Sales Performance

**Base de données :** `EcommerceAnalyticsDB`

**SGBD :** Microsoft SQL Server