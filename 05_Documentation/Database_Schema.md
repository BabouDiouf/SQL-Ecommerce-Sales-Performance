# Database Schema – EcommerceAnalyticsDB

## 1. Présentation générale

La base de données `EcommerceAnalyticsDB` constitue le socle technique du projet **E-commerce Sales Performance**.

Elle a été conçue avec Microsoft SQL Server afin de représenter les principales opérations d'une entreprise de commerce électronique : gestion des clients, produits, commandes, paiements, livraisons, retours et stocks.

La base repose sur une architecture relationnelle composée de **16 tables interconnectées**, organisées autour des différentes entités métier.

L'objectif de cette conception est de garantir :

- La cohérence et l'intégrité des données.
- La réduction des redondances.
- La traçabilité des opérations commerciales.
- La fiabilité des relations entre les différentes entités.
- La disponibilité des données nécessaires aux analyses SQL.

### Informations générales

| Propriété | Valeur |
|---|---|
| Database Name | `EcommerceAnalyticsDB` |
| Database Engine | Microsoft SQL Server |
| Query Language | T-SQL |
| Number of Tables | 16 |
| Database Type | Relational Database |
| Primary Key Management | Python-generated identifiers |
| Referential Integrity | Primary Keys and Foreign Keys |

---

## 2. Architecture de la base de données

Les 16 tables sont réparties en plusieurs domaines fonctionnels.

| Domaine | Tables | Description |
|---|---|---|
| Geographic Management | `Cities` | Gestion des villes |
| Customer Management | `Customers` | Informations et localisation des clients |
| Product Management | `Categories`, `Suppliers`, `Products` | Organisation et gestion du catalogue de produits |
| Human Resources | `Employees` | Gestion des employés et de la hiérarchie |
| Marketing | `Promotions` | Gestion des promotions commerciales |
| Warehouse Management | `Warehouses` | Gestion des entrepôts |
| Sales Management | `Orders`, `OrderDetails` | Gestion des commandes et de leurs lignes |
| Financial Operations | `Payments` | Gestion des paiements |
| Logistics | `Shipments` | Gestion des expéditions |
| Returns Management | `Returns` | Gestion des retours de produits |
| Inventory Management | `Inventory`, `StockMovements` | Gestion des stocks et suivi des mouvements |
| Time Intelligence | `DimDate` | Dimension calendrier pour les analyses temporelles |

### Vue d'ensemble des relations

Le modèle relationnel repose sur les principales relations suivantes :

- Une ville peut être associée à plusieurs clients.
- Une catégorie peut regrouper plusieurs produits.
- Un fournisseur peut fournir plusieurs produits.
- Un employé peut superviser plusieurs autres employés.
- Une ville peut accueillir plusieurs entrepôts.
- Un client peut effectuer plusieurs commandes.
- Un employé peut être responsable de plusieurs commandes.
- Une ville peut être associée à plusieurs commandes.
- Une promotion peut être utilisée dans plusieurs commandes.
- Une commande peut contenir plusieurs lignes de commande.
- Un produit peut apparaître dans plusieurs lignes de commande.
- Une commande peut être associée à plusieurs paiements.
- Une commande peut être associée à plusieurs expéditions.
- Une ligne de commande peut faire l'objet de plusieurs retours.
- Un produit peut être stocké dans plusieurs entrepôts.
- Un entrepôt peut stocker plusieurs produits.
- Un produit peut faire l'objet de plusieurs mouvements de stock.
- Un entrepôt peut enregistrer plusieurs mouvements de stock.

---

## 3. Description des tables

Cette section présente le rôle fonctionnel des 16 tables et leur contribution au modèle de données.

### 3.1. Geographic Management

**Cities**

Cette table centralise les informations relatives aux villes présentes dans le système.

Elle sert de référentiel géographique pour plusieurs entités métier.

Principales utilisations :
- Localisation des clients.
- Localisation des entrepôts.
- Identification des destinations des commandes.

**Customers**

Cette table contient les informations relatives aux clients de l'entreprise.

Elle permet notamment :
- D'identifier les clients.
- De suivre leur historique d'achat.
- D'analyser leur comportement commercial.
- De réaliser des segmentations et des analyses de fidélisation.

Relation principale :

`Customers.CityID` → `Cities.CityID`

### 3.2. Product Management

**Categories**

Cette table organise les produits selon leurs catégories respectives.

Elle permet d'analyser les performances commerciales à différents niveaux de classification.

**Suppliers**

Cette table contient les informations relatives aux fournisseurs.

Elle permet d'identifier les partenaires qui approvisionnent l'entreprise en produits.

**Products**

Cette table centralise les informations relatives aux produits commercialisés.

Elle constitue une table de référence essentielle pour :
- L'analyse des ventes par produit.
- L'analyse des performances par catégorie.
- L'évaluation de la rentabilité.
- Le suivi des stocks.

Relations principales :

- `Products.CategoryID` → `Categories.CategoryID`
- `Products.SupplierID` → `Suppliers.SupplierID`

### 3.3. Human Resources

**Employees**

Cette table contient les informations relatives aux employés.

Elle permet notamment d'analyser les performances commerciales individuelles et de représenter la hiérarchie interne de l'entreprise.

Une relation auto-référentielle permet de représenter les liens hiérarchiques entre les employés.

Relation principale :

`Employees.ManagerID` → `Employees.EmployeeID`

La colonne `ManagerID` permet d'identifier le responsable hiérarchique d'un employé.

### 3.4. Marketing

**Promotions**

Cette table centralise les informations relatives aux promotions commerciales.

Elle permet d'étudier l'utilisation des promotions et leur influence sur les ventes.

Relation principale :

`Orders.PromotionID` → `Promotions.PromotionID`

### 3.5. Warehouse Management

**Warehouses**

Cette table contient les informations relatives aux différents entrepôts de l'entreprise.

Elle permet de suivre la répartition géographique des stocks et les opérations logistiques.

Relation principale :

`Warehouses.CityID` → `Cities.CityID`

### 3.6. Sales Management

**Orders**

Cette table représente les commandes passées par les clients.

Elle constitue l'une des principales tables transactionnelles de la base.

Elle permet d'étudier :
- Le volume des commandes.
- L'évolution des ventes.
- La répartition des commandes dans le temps.
- Les performances commerciales.
- Les commandes associées aux clients et aux employés.

Relations principales :

- `Orders.CustomerID` → `Customers.CustomerID`
- `Orders.EmployeeID` → `Employees.EmployeeID`
- `Orders.ShippingCityID` → `Cities.CityID`
- `Orders.PromotionID` → `Promotions.PromotionID`

**OrderDetails**

Cette table contient les différentes lignes de chaque commande.

Elle permet de connaître les produits commandés, les quantités et les conditions tarifaires appliquées.

Elle joue un rôle essentiel dans l'analyse détaillée des ventes et de la rentabilité des produits.

Relations principales :

- `OrderDetails.OrderID` → `Orders.OrderID`
- `OrderDetails.ProductID` → `Products.ProductID`

### 3.7. Financial Operations

**Payments**

Cette table enregistre les opérations de paiement associées aux commandes.

Elle permet d'analyser :
- Les méthodes de paiement.
- Les montants des transactions.
- Les statuts des paiements.
- Les opérations financières associées aux commandes.

Relation principale :

`Payments.OrderID` → `Orders.OrderID`

### 3.8. Logistics

**Shipments**

Cette table centralise les informations relatives aux expéditions des commandes.

Elle permet de suivre les opérations logistiques et d'évaluer les performances de livraison.

Relation principale :

`Shipments.OrderID` → `Orders.OrderID`

### 3.9. Returns Management

**Returns**

Cette table enregistre les retours de produits effectués par les clients.

Elle permet d'étudier :
- Le volume des retours.
- Les produits les plus retournés.
- Les opérations de remboursement associées.
- Les éventuelles problématiques liées aux produits.

Relation principale :

`Returns.OrderDetailID` → `OrderDetails.OrderDetailID`

### 3.10. Inventory Management

**Inventory**

Cette table représente les niveaux de stock des différents produits dans les entrepôts.

Elle permet de surveiller les quantités disponibles et d'identifier les besoins de réapprovisionnement.

Elle constitue une source importante pour l'analyse et le suivi des stocks.

Relations principales :

- `Inventory.ProductID` → `Products.ProductID`
- `Inventory.WarehouseID` → `Warehouses.WarehouseID`

Une contrainte d'unicité sur la combinaison `ProductID` et `WarehouseID` garantit qu'un même produit ne possède qu'un seul enregistrement de stock par entrepôt.

**StockMovements**

Cette table assure le suivi des mouvements de stock.

Elle permet de conserver une trace des opérations qui modifient les quantités disponibles dans les entrepôts.

Elle contribue notamment à :
- L'analyse des entrées et sorties de stock.
- Le suivi des mouvements par produit.
- Le suivi des mouvements par entrepôt.
- L'analyse historique des variations de stock.

Relations principales :

- `StockMovements.ProductID` → `Products.ProductID`
- `StockMovements.WarehouseID` → `Warehouses.WarehouseID`

### 3.11. Time Intelligence

**DimDate**

Cette table représente la dimension temporelle du modèle.

Elle contient les informations nécessaires aux analyses chronologiques.

Elle permet notamment :
- L'analyse des ventes par année.
- L'analyse des ventes par trimestre.
- L'analyse mensuelle et quotidienne.
- L'identification des tendances saisonnières.
- La comparaison des performances entre différentes périodes.

La dimension calendrier couvre la période du **1er janvier 2021 au 31 décembre 2026**.

Elle contient neuf colonnes, dont `DateKey` et `FullDate`.

La colonne `FullDate` possède une contrainte d'unicité.

---

## 4. Diagramme relationnel

Le diagramme ci-dessous présente les principales dépendances entre les tables et les relations de clés étrangères identifiées dans la base de données.

```mermaid
flowchart TB

    Cities --> Customers
    Cities --> Warehouses
    Cities --> Orders

    Categories --> Products
    Suppliers --> Products

    Employees --> Orders
    Employees --> Employees

    Promotions --> Orders

    Customers --> Orders

    Orders --> OrderDetails
    Products --> OrderDetails

    Orders --> Payments
    Orders --> Shipments

    OrderDetails --> Returns

    Products --> Inventory
    Warehouses --> Inventory

    Products --> StockMovements
    Warehouses --> StockMovements

    DimDate -.-> Orders
    DimDate -.-> Payments
    DimDate -.-> Shipments
    DimDate -.-> StockMovements
```

*Note : les liens en pointillés représentent les associations temporelles utilisées pour les analyses. Ils ne constituent pas une affirmation de l'existence de contraintes de clés étrangères physiques vers `DimDate`.*

---

## 5. Relations et cardinalités

Les relations entre les tables sont principalement de type un-à-plusieurs (1:N).

| Table parent | Table enfant | Clé de liaison | Cardinalité |
|---|---|---|---|
| Cities | Customers | CityID | 1:N |
| Categories | Products | CategoryID | 1:N |
| Suppliers | Products | SupplierID | 1:N |
| Employees | Employees | ManagerID | 1:N |
| Cities | Warehouses | CityID | 1:N |
| Customers | Orders | CustomerID | 1:N |
| Employees | Orders | EmployeeID | 1:N |
| Cities | Orders | ShippingCityID | 1:N |
| Promotions | Orders | PromotionID | 1:N |
| Orders | OrderDetails | OrderID | 1:N |
| Products | OrderDetails | ProductID | 1:N |
| Orders | Payments | OrderID | 1:N |
| Orders | Shipments | OrderID | 1:N |
| OrderDetails | Returns | OrderDetailID | 1:N |
| Products | Inventory | ProductID | 1:N |
| Warehouses | Inventory | WarehouseID | 1:N |
| Products | StockMovements | ProductID | 1:N |
| Warehouses | StockMovements | WarehouseID | 1:N |

### Relation particulière : Inventory

La table `Inventory` possède une contrainte d'unicité sur la combinaison :

`(ProductID, WarehouseID)`

Cette règle garantit l'unicité du stock d'un produit dans un entrepôt donné.

Elle permet de représenter une relation plusieurs-à-plusieurs entre `Products` et `Warehouses` à travers la table `Inventory`.

---

## 6. Gestion des clés primaires et étrangères

### Primary Keys (PK)

Chaque table possède une clé primaire qui garantit l'identification unique de ses enregistrements.

Les identifiants sont générés en amont avec Python.

Cette approche permet de contrôler entièrement la génération des identifiants avant l'importation dans SQL Server.

### Foreign Keys (FK)

Les clés étrangères assurent la cohérence des relations entre les différentes tables.

Elles permettent notamment de :
- Garantir l'existence des enregistrements référencés.
- Éviter les références vers des identifiants inexistants.
- Maintenir la cohérence entre les données transactionnelles et les données de référence.
- Préserver l'intégrité référentielle de la base.

### Particularité de l'implémentation

Contrairement à une approche classique utilisant `IDENTITY(1,1)`, les identifiants sont générés directement par Python.

Les fichiers CSV contiennent donc déjà les identifiants nécessaires à l'identification des enregistrements et à la construction des relations entre les tables.

SQL Server intervient ensuite pour appliquer les contraintes d'intégrité définies dans le schéma.

---

## 7. Contraintes d'intégrité

La conception de la base de données s'appuie sur plusieurs types de contraintes SQL Server.

| Contrainte | Rôle |
|---|---|
| PRIMARY KEY | Garantir l'identification unique des enregistrements |
| FOREIGN KEY | Maintenir l'intégrité référentielle |
| UNIQUE | Empêcher les doublons sur certaines colonnes ou combinaisons |
| NOT NULL | Garantir la présence des valeurs obligatoires |
| DEFAULT | Définir des valeurs par défaut lorsque cela est prévu |
| CHECK | Contrôler la validité des valeurs selon des règles métier |

Des contraintes `CHECK` ont notamment été prévues pour contrôler la validité de certaines valeurs relatives aux produits, promotions, commandes, paiements, expéditions, retours et stocks.

Ces contraintes permettent de renforcer la qualité des données directement au niveau de la base de données.

---

## 8. Dimensionnement et modèle analytique

La base `EcommerceAnalyticsDB` repose sur un modèle relationnel permettant de gérer les opérations commerciales et de réaliser des analyses transversales.

Les principales tables transactionnelles sont :

- `Orders`
- `OrderDetails`
- `Payments`
- `Shipments`
- `Returns`
- `StockMovements`

Les tables de référence et de gestion sont :

- `Customers`
- `Products`
- `Categories`
- `Suppliers`
- `Employees`
- `Cities`
- `Promotions`
- `Warehouses`
- `Inventory`

La table `DimDate` fournit une dimension temporelle destinée aux analyses chronologiques.

Cette organisation permet de croiser les informations commerciales, financières, logistiques et opérationnelles afin de produire des indicateurs métier pertinents.

---

## 9. Conclusion

La base de données `EcommerceAnalyticsDB` constitue le socle du projet E-commerce Sales Performance.

Sa structure relationnelle permet de représenter les principales opérations d'une entreprise e-commerce tout en assurant la cohérence des données.

La séparation des différentes entités métier facilite les analyses SQL, la segmentation des clients, l'évaluation des performances commerciales et le suivi des opérations logistiques et des stocks.

Cette architecture fournit également une base solide pour les travaux d'optimisation SQL et les éventuelles extensions analytiques avec Power BI.

---

**Document associé :**
- [Data Dictionary](Data_Dictionary.md) – Description détaillée des colonnes et des types de données.
- [Data Generation](Data_Generation.md) – Processus de génération et de validation des données.