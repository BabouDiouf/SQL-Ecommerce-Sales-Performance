# Data Generation

## 1. Présentation générale

Ce document présente le processus de génération des données synthétiques du projet **E-commerce Sales Performance**.

Les données sont générées avec Python, puis exportées au format CSV afin d'être importées dans la base de données SQL Server `EcommerceAnalyticsDB`.

L'objectif est de constituer un jeu de données cohérent et suffisamment structuré pour réaliser des analyses commerciales, temporelles, clients, produits, financières, logistiques et de gestion des stocks.

Le processus repose sur plusieurs modules Python indépendants, chacun étant responsable d'une partie de la génération.

### Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Python | Langage principal |
| Pandas | Manipulation et export des données |
| NumPy | Opérations numériques |
| Faker | Génération de données synthétiques |
| CSV | Format d'échange des données |
| SQL Server | Stockage et exploitation des données |

## 2. Architecture du générateur

Les scripts de génération sont regroupés dans le dossier `02_Dataset/Generation/`.

```text
02_Dataset/

    CSV/
        Fichiers CSV générés

    Generation/
        config.py
        export_csv.py
        generate_calendar.py
        generate_dimensions.py
        generate_inventory.py
        generate_products.py
        generate_transactions.py
        main.py
        validate_csv.py
```

### Rôle des modules

| Module | Responsabilité |
|---|---|
| `config.py` | Centralisation des paramètres de génération et des chemins utilisés par le projet |
| `generate_calendar.py` | Génération de la dimension temporelle `DimDate` |
| `generate_dimensions.py` | Génération des principales tables de référence et dimensions |
| `generate_products.py` | Génération des données relatives aux produits |
| `generate_transactions.py` | Génération des données transactionnelles, notamment les commandes et leurs opérations associées |
| `generate_inventory.py` | Génération des données relatives aux stocks, entrepôts et mouvements de stock |
| `export_csv.py` | Exportation des données générées au format CSV |
| `validate_csv.py` | Vérification de la qualité et de la cohérence des fichiers CSV |
| `main.py` | Point d'entrée du programme et orchestration du processus de génération |

Cette organisation permet de séparer les responsabilités et de faciliter la maintenance du code. Chaque module peut évoluer indépendamment, sans concentrer toute la logique de génération dans un seul fichier.

## 3. Organisation des données

La base `EcommerceAnalyticsDB` comprend 16 tables réparties entre plusieurs domaines fonctionnels.

| Domaine | Tables |
|---|---|
| Référentiels géographiques | `Cities` |
| Référentiels commerciaux | `Categories`, `Suppliers`, `Promotions` |
| Données clients | `Customers` |
| Ressources humaines | `Employees` |
| Catalogue produits | `Products` |
| Référentiel temporel | `DimDate` |
| Transactions commerciales | `Orders`, `OrderDetails` |
| Opérations financières | `Payments`, `Returns` |
| Logistique | `Warehouses`, `Shipments` |
| Gestion des stocks | `Inventory`, `StockMovements` |

Les données sont générées en tenant compte des relations entre les différentes tables afin de reproduire un environnement e-commerce cohérent.

## 4. Génération des identifiants

### Principe retenu

Tous les identifiants des clés primaires sont générés directement avec Python avant l'exportation des données.

Les colonnes de clés primaires dans SQL Server ne reposent donc pas sur le mécanisme `IDENTITY(1,1)`.

Ce choix permet de contrôler les identifiants dès la génération et de les réutiliser pour construire les relations entre les tables.

### Gestion des clés primaires

Chaque table dispose de son propre identifiant généré en amont.

Exemples :

- `CustomerID` pour identifier les clients.
- `ProductID` pour identifier les produits.
- `OrderID` pour identifier les commandes.
- `PaymentID` pour identifier les paiements.
- `WarehouseID` pour identifier les entrepôts.
- `MovementID` pour identifier les mouvements de stock.

Les identifiants sont ensuite exportés dans les fichiers CSV correspondants.

### Gestion des clés étrangères

Les clés étrangères sont construites à partir des identifiants déjà générés dans les tables référencées.

Par exemple :

- `Orders.CustomerID` utilise un identifiant existant dans `Customers.CustomerID`.
- `OrderDetails.OrderID` utilise un identifiant existant dans `Orders.OrderID`.
- `OrderDetails.ProductID` utilise un identifiant existant dans `Products.ProductID`.
- `Inventory.WarehouseID` utilise un identifiant existant dans `Warehouses.WarehouseID`.
- `StockMovements.ProductID` utilise un identifiant existant dans `Products.ProductID`.

Cette approche garantit que les relations entre les tables peuvent être conservées lors de l'importation dans SQL Server, sous réserve de la validation des références.

## 5. Ordre de génération des données

La génération doit respecter les dépendances entre les tables.

Les tables référencées doivent être générées avant les tables qui utilisent leurs identifiants comme clés étrangères.

L'organisation fonctionnelle du processus suit la logique suivante :

1. Génération des référentiels de base : villes, catégories, fournisseurs et promotions.
2. Génération des données de référence temporelles : calendrier.
3. Génération des dimensions dépendantes : clients, employés, entrepôts et produits.
4. Génération des transactions : commandes et détails de commandes.
5. Génération des opérations associées : paiements, expéditions et retours.
6. Génération des données de gestion des stocks : inventaires et mouvements de stock.
7. Exportation des données au format CSV.
8. Validation des fichiers générés.

L'ordre exact d'exécution est défini par l'orchestration du programme dans `main.py` et doit respecter les dépendances réelles du schéma relationnel.

## 6. Exportation des données au format CSV

Une fois les données générées, elles sont exportées dans le dossier `02_Dataset/CSV/`.

Chaque table possède son propre fichier CSV.

Cette séparation facilite :

- L'importation individuelle des tables dans SQL Server.
- La vérification des données avant chargement.
- La correction d'un fichier sans devoir régénérer l'ensemble du jeu de données.
- La réutilisation des données dans d'autres outils d'analyse.

Les fichiers CSV constituent ainsi l'interface entre le processus de génération Python et la base de données SQL Server.

## 7. Validation des données

La validation est une étape importante du processus. Elle permet de détecter les problèmes susceptibles de compromettre l'importation ou les analyses.

Le module `validate_csv.py` est consacré aux contrôles des fichiers générés.

Les principaux contrôles à effectuer sont les suivants :

| Contrôle | Objectif |
|---|---|
| Existence des fichiers | Vérifier que tous les fichiers attendus ont été générés |
| Structure des colonnes | Vérifier la présence des colonnes attendues |
| Valeurs manquantes | Identifier les données absentes dans les colonnes concernées |
| Doublons | Détecter les identifiants dupliqués |
| Unicité des PK | Vérifier l'unicité des clés primaires |
| Intégrité référentielle | Vérifier que les clés étrangères correspondent à des identifiants existants |
| Types de données | Contrôler la compatibilité des valeurs avec les types SQL Server |
| Cohérence métier | Identifier les incohérences entre les différentes données |

### Contrôles spécifiques à certaines tables

Certains contrôles dépendent directement des règles métier du projet.

**Commandes et détails de commandes**

- Chaque détail de commande doit être associé à une commande existante.
- Chaque produit référencé dans un détail de commande doit exister dans `Products`.
- Les quantités doivent respecter les règles de gestion définies.

**Paiements et remboursements**

- Chaque paiement doit être associé à une commande existante.
- Chaque retour doit référencer un détail de commande existant.
- Les montants doivent respecter les contraintes définies dans le schéma.

**Gestion des stocks**

- Chaque enregistrement d'inventaire doit référencer un produit et un entrepôt existants.
- La combinaison `ProductID` et `WarehouseID` doit être unique dans `Inventory`.
- Chaque mouvement de stock doit référencer un produit et un entrepôt existants.

Ces vérifications permettent de limiter les erreurs avant l'intégration des données dans SQL Server.

## 8. Importation dans SQL Server

Après validation, les fichiers CSV sont destinés à être importés dans `EcommerceAnalyticsDB`.

L'importation doit respecter les dépendances entre les tables afin d'éviter les erreurs liées aux contraintes de clés étrangères.

Le processus général est le suivant :

1. Vérifier la disponibilité des fichiers CSV.
2. Vérifier leur structure et leur contenu.
3. Importer les tables de référence.
4. Importer les dimensions dépendantes.
5. Importer les tables transactionnelles.
6. Importer les tables financières, logistiques et de gestion des stocks.
7. Vérifier le nombre de lignes importées.
8. Contrôler l'intégrité référentielle dans SQL Server.

Les identifiants étant déjà générés dans Python, SQL Server conserve les valeurs présentes dans les fichiers CSV.

## 9. Reproductibilité et maintenance

La séparation du code en modules permet de faire évoluer le générateur plus facilement.

Pour maintenir la qualité du projet, plusieurs bonnes pratiques sont retenues :

- Centraliser les paramètres dans `config.py`.
- Éviter de dupliquer les fonctions de génération.
- Conserver une responsabilité claire pour chaque module.
- Utiliser des identifiants cohérents entre les différentes tables.
- Valider les fichiers avant leur importation.
- Éviter de modifier manuellement les identifiants dans les CSV.
- Documenter toute modification des règles de génération.

La reproductibilité des données dépend également de la gestion des paramètres aléatoires. Si une graine aléatoire (`random seed`) est configurée, elle doit être conservée pour pouvoir reproduire un jeu de données identique dans les mêmes conditions.

## 10. Résultat attendu

Le processus de génération permet de produire un ensemble de fichiers CSV structurés, cohérents et compatibles avec le schéma relationnel de `EcommerceAnalyticsDB`.

Ces données constituent la base des différentes missions d'analyse SQL du projet :

- Analyse globale des ventes.
- Analyse temporelle.
- Analyse des produits.
- Segmentation des clients.
- Analyse de la rétention et des cohortes.
- Analyse des performances des employés.
- Analyse des paiements et remboursements.
- Analyse des performances logistiques.
- Analyse de la gestion des stocks.

L'ensemble du processus assure la transition entre la génération de données avec Python et leur exploitation analytique dans SQL Server.

---

## Documents associés

- [README.md](../README.md)
- [Database_Schema.md](Database_Schema.md)
- [Data_Dictionary.md](Data_Dictionary.md)
- [Business_Analysis.md](Business_Analysis.md)
- [Query_Optimization.md](Query_Optimization.md)