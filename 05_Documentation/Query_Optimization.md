# Query Optimization

## 1. Présentation générale

Ce document présente les stratégies d'optimisation appliquées à la base de données SQL Server `EcommerceAnalyticsDB`.

L'objectif est d'améliorer l'efficacité des requêtes SQL, notamment celles utilisées dans les neuf missions d'analyse métier du projet.

L'optimisation porte principalement sur :

- La création d'index adaptés aux requêtes.
- L'amélioration des opérations de jointure.
- L'optimisation des filtres et des regroupements.
- L'analyse des plans d'exécution.
- La réduction des lectures inutiles.
- Le suivi et la maintenance des index.

Les optimisations doivent permettre de faciliter l'exploitation de la base, particulièrement lorsque les requêtes impliquent plusieurs tables et des volumes importants de données.

## 2. Environnement technique

| Élément | Description |
|---|---|
| SGBD | Microsoft SQL Server |
| Base de données | `EcommerceAnalyticsDB` |
| Outil d'administration | SQL Server Management Studio (SSMS) |
| Langage | T-SQL |
| Optimisation principale | Indexation et amélioration des requêtes |

## 3. Stratégie d'indexation

### 3.1. Pourquoi utiliser des index ?

Un index est une structure de données permettant à SQL Server de retrouver plus efficacement les enregistrements correspondant à une recherche.

Sans index adapté, le moteur peut devoir parcourir une grande partie, voire la totalité, d'une table pour retrouver les lignes recherchées.

Un index bien conçu peut notamment améliorer :

- Les recherches avec `WHERE`.
- Les opérations de jointure avec `JOIN`.
- Les tris avec `ORDER BY`.
- Les regroupements avec `GROUP BY`.
- Certaines opérations de classement et d'analyse.

Cependant, les index ne sont pas systématiquement bénéfiques. Leur création consomme de l'espace disque et peut augmenter le coût des opérations d'insertion, de modification et de suppression.

### 3.2. Index non clusterisés

Les index non clusterisés constituent une structure distincte des données de la table.

Ils contiennent les valeurs des colonnes indexées ainsi qu'une référence permettant de retrouver les lignes correspondantes.

Ils sont particulièrement intéressants pour les colonnes régulièrement utilisées dans :

- Les conditions de filtrage.
- Les jointures.
- Les recherches ciblées.
- Les tris.

**Implémentation dans le projet**

16 index non clusterisés ont été créés dans le cadre de l'optimisation de la base.

Leur objectif est de faciliter l'accès aux données utilisées par les requêtes analytiques des différentes missions.

### 3.3. Index composites

Un index composite repose sur plusieurs colonnes d'une même table.

Il est particulièrement utile lorsque les requêtes filtrent ou recherchent des données à partir de plusieurs critères.

Exemple :

```sql
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_OrderDate
ON dbo.Orders (CustomerID, OrderDate);
```

Cet index peut être pertinent pour une requête qui recherche les commandes d'un client sur une période donnée.

**Importance de l'ordre des colonnes**

Dans un index composite, l'ordre des colonnes est important.

Pour un index :

```sql
ON dbo.Orders (CustomerID, OrderDate)
```

SQL Server peut notamment exploiter efficacement la première colonne, `CustomerID`, ainsi que les deux colonnes ensemble.

En revanche, une recherche portant uniquement sur `OrderDate` ne bénéficie pas nécessairement de cet index de manière optimale.

L'ordre des colonnes doit donc être déterminé en fonction des requêtes réellement exécutées.

**Implémentation dans le projet**

6 index composites ont également été créés afin d'améliorer les recherches impliquant plusieurs critères.

## 4. Organisation des index dans le projet

Les optimisations concernent principalement les tables utilisées dans les analyses commerciales et opérationnelles.

| Domaine | Tables concernées |
|---|---|
| Ventes | `Orders`, `OrderDetails` |
| Clients | `Customers` |
| Produits | `Products`, `Categories` |
| Ressources humaines | `Employees` |
| Paiements | `Payments` |
| Logistique | `Shipments` |
| Retours | `Returns` |
| Gestion des stocks | `Inventory`, `StockMovements` |
| Référentiels | `Cities`, `Warehouses`, autres dimensions |

Les colonnes sélectionnées pour l'indexation doivent correspondre aux besoins des requêtes SQL et aux relations définies dans le schéma.

Les définitions exactes des index sont conservées dans les scripts SQL d'optimisation du projet.

## 5. Optimisation des requêtes SQL

En complément de l'indexation, plusieurs bonnes pratiques permettent d'améliorer la qualité des requêtes.

### 5.1. Limiter les colonnes sélectionnées

Il est préférable de sélectionner uniquement les colonnes nécessaires plutôt que d'utiliser systématiquement `SELECT *`.

Exemple :

```sql
-- À éviter
SELECT *
FROM Orders;

-- À privilégier
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    OrderStatus
FROM Orders;
```

Cette approche réduit la quantité de données manipulées et facilite la lecture du code.

### 5.2. Optimiser les conditions de filtrage

Les conditions de filtrage doivent être formulées de manière à permettre au moteur d'exploiter les index disponibles.

Exemple :

```sql
-- Formulation potentiellement moins performante
SELECT *
FROM Orders
WHERE YEAR(OrderDate) = 2026;

-- Formulation préférable pour exploiter un index sur OrderDate
SELECT
    OrderID,
    CustomerID,
    OrderDate
FROM Orders
WHERE OrderDate >= '20260101'
  AND OrderDate < '20270101';
```

La deuxième formulation évite d'appliquer une fonction à la colonne filtrée et permet une recherche par plage de dates plus facilement exploitable par un index.

Cette propriété est appelée *SARGability*.

### 5.3. Optimiser les jointures

Les jointures représentent une partie importante des requêtes analytiques du projet.

Les colonnes utilisées pour relier les tables doivent être correctement identifiées et indexées lorsque cela est pertinent.

Exemple :

```sql
SELECT
    o.OrderID,
    o.OrderDate,
    c.CustomerID,
    c.FirstName,
    c.LastName
FROM Orders AS o
INNER JOIN Customers AS c
    ON o.CustomerID = c.CustomerID;
```

L'existence d'index adaptés sur les colonnes de jointure peut réduire le coût de certaines opérations.

Il faut toutefois tenir compte du volume des données et du plan d'exécution choisi par SQL Server.

### 5.4. Éviter les calculs inutiles

Les calculs répétitifs peuvent augmenter le travail effectué par le moteur SQL.

Lorsque plusieurs étapes d'analyse utilisent les mêmes résultats intermédiaires, les CTE ou les tables temporaires peuvent améliorer la lisibilité et faciliter la structuration des requêtes.

Exemple :

```sql
WITH MonthlySales AS (
    SELECT
        YEAR(o.OrderDate) AS SalesYear,
        MONTH(o.OrderDate) AS SalesMonth,
        SUM(
            od.Quantity * od.UnitPrice * (1 - od.Discount / 100.0)
        ) AS Revenue
    FROM Orders AS o
    INNER JOIN OrderDetails AS od
        ON o.OrderID = od.OrderID
    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
)
SELECT
    SalesYear,
    SalesMonth,
    Revenue
FROM MonthlySales
ORDER BY
    SalesYear,
    SalesMonth;
```

Une CTE améliore la structuration d'une requête, mais ne garantit pas à elle seule une amélioration des performances.

### 5.5. Attention aux fonctions sur les colonnes filtrées

L'utilisation de fonctions dans les conditions `WHERE` peut empêcher une recherche directe dans un index.

Il est donc préférable, lorsque cela est possible, de transformer la condition pour comparer directement la colonne à une valeur ou à une plage de valeurs.

Cette règle est particulièrement importante pour les colonnes temporelles et numériques.

## 6. Analyse des plans d'exécution

Le plan d'exécution permet de comprendre comment SQL Server prévoit ou réalise une requête.

Il constitue un outil essentiel pour identifier les opérations coûteuses.

Dans SQL Server Management Studio, le plan d'exécution réel peut être activé avec :

`Ctrl + M`

Il est également possible de consulter les statistiques d'exécution :

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Requête à analyser
SELECT
    OrderID,
    CustomerID,
    OrderDate
FROM Orders
WHERE CustomerID = 100;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
```

### 6.1. Principales opérations à surveiller

| Opération | Signification |
|---|---|
| Table Scan | Parcours de la table |
| Index Scan | Parcours d'un index |
| Index Seek | Recherche ciblée dans un index |
| Key Lookup | Récupération de colonnes supplémentaires dans la table |
| Nested Loops | Jointure utilisant des boucles imbriquées |
| Hash Match | Opération de jointure ou d'agrégation utilisant une table de hachage |
| Sort | Tri des données |

Ces opérations ne sont pas systématiquement bonnes ou mauvaises.

Par exemple, un `Table Scan` peut être parfaitement adapté lorsqu'une requête doit lire une grande partie d'une petite table.

L'objectif est de comprendre pourquoi SQL Server choisit une opération et de vérifier si ce choix est cohérent avec le volume de données et les besoins de la requête.

### 6.2. Indicateurs de performance

Lors de l'analyse d'une requête, plusieurs éléments doivent être examinés :

- Le nombre de lectures logiques.
- Le temps CPU.
- Le temps d'exécution.
- Le nombre de lignes estimées et réellement retournées.
- Les opérations dominantes dans le plan d'exécution.
- Les éventuels avertissements du moteur SQL.

Les lectures logiques sont particulièrement utiles pour comparer les accès aux pages de données en mémoire.

## 7. Bonnes pratiques de maintenance des index

La création des index ne constitue pas une opération ponctuelle.

Leur utilisation et leur état doivent être surveillés au fil du temps.

### 7.1. Identifier les index utilisés

SQL Server fournit des vues système permettant de consulter les statistiques d'utilisation des index.

Exemple :

```sql
SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    COALESCE(s.user_seeks, 0) AS UserSeeks,
    COALESCE(s.user_scans, 0) AS UserScans,
    COALESCE(s.user_lookups, 0) AS UserLookups,
    COALESCE(s.user_updates, 0) AS UserUpdates
FROM sys.indexes AS i
LEFT JOIN sys.dm_db_index_usage_stats AS s
    ON i.object_id = s.object_id
    AND i.index_id = s.index_id
    AND s.database_id = DB_ID()
WHERE
    i.object_id > 0
    AND i.name IS NOT NULL
ORDER BY
    COALESCE(s.user_seeks, 0)
    + COALESCE(s.user_scans, 0)
    + COALESCE(s.user_lookups, 0) DESC;
```

Cette requête permet notamment de repérer les index peu utilisés ou dont le coût de maintenance pourrait être important.

Les statistiques d'utilisation sont réinitialisées dans certaines circonstances, notamment après un redémarrage du service SQL Server. Elles doivent donc être interprétées sur une période d'observation connue.

### 7.2. Surveiller la fragmentation

La fragmentation peut affecter l'efficacité de certains accès aux données, notamment les lectures séquentielles.

SQL Server permet de consulter le niveau de fragmentation avec `sys.dm_db_index_physical_stats`.

Exemple :

```sql
SELECT
    OBJECT_NAME(ips.object_id) AS TableName,
    i.name AS IndexName,
    ips.avg_fragmentation_in_percent AS FragmentationPercent,
    ips.page_count AS PageCount
FROM sys.dm_db_index_physical_stats(
    DB_ID(),
    NULL,
    NULL,
    NULL,
    'LIMITED'
) AS ips
INNER JOIN sys.indexes AS i
    ON ips.object_id = i.object_id
    AND ips.index_id = i.index_id
WHERE
    i.name IS NOT NULL
ORDER BY
    ips.avg_fragmentation_in_percent DESC;
```

La fragmentation doit être interprétée en tenant compte du nombre de pages et du type d'index.

Une fragmentation élevée sur un index très petit ne justifie pas nécessairement une opération de maintenance.

### 7.3. Maintenir les statistiques

Les statistiques permettent à l'optimiseur SQL Server d'estimer le nombre de lignes retournées par les différentes opérations.

Des statistiques obsolètes peuvent conduire à des choix de plans d'exécution moins adaptés.

La commande suivante permet de mettre à jour les statistiques d'une table :

```sql
UPDATE STATISTICS dbo.Orders;
```

Cette opération doit être intégrée à une stratégie de maintenance adaptée à l'activité de la base.

## 8. Problèmes rencontrés et enseignements

Pendant la préparation de l'optimisation, une tentative de création d'index sur la colonne `TotalAmount` a généré une erreur, car cette colonne n'existait pas dans la table concernée.

Cet incident souligne l'importance de vérifier la structure réelle des tables avant de créer un index.

La vérification des colonnes peut notamment être réalisée avec :

```sql
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Orders'
ORDER BY ORDINAL_POSITION;
```

Cette vérification permet d'éviter les erreurs liées à des colonnes inexistantes ou à une mauvaise compréhension du schéma.

**Enseignement retenu :** toute stratégie d'indexation doit partir de la structure réelle de la base et des requêtes effectivement exécutées.

## 9. Bilan de l'optimisation

Les travaux d'optimisation réalisés dans le projet comprennent :

| Élément | Réalisation |
|---|---|
| Index non clusterisés | 16 créés |
| Index composites | 6 créés |
| Analyse des requêtes | Prise en compte des filtres, jointures et agrégations |
| Vérification du schéma | Identification d'une tentative d'indexation sur une colonne inexistante |
| Maintenance | Documentation des méthodes de suivi des index et des statistiques |

Les index créés visent à améliorer les accès aux données et à accompagner les requêtes analytiques du projet.

Les gains de performance réels doivent être mesurés en comparant les mêmes requêtes avant et après optimisation, dans des conditions d'exécution comparables.

Aucun gain chiffré n'est avancé dans cette documentation en l'absence de mesures de référence validées.

## 10. Conclusion

L'optimisation des requêtes SQL constitue une étape importante dans la conception et l'exploitation d'une base de données analytique.

Dans ce projet, les travaux réalisés ont permis de mettre en pratique plusieurs notions :

- Création d'index non clusterisés.
- Création d'index composites.
- Compréhension de l'ordre des colonnes dans un index.
- Optimisation des conditions de filtrage.
- Amélioration des jointures.
- Analyse des plans d'exécution.
- Utilisation des statistiques d'E/S et de temps.
- Surveillance de l'utilisation et de la fragmentation des index.

Ces pratiques permettent de construire une base SQL Server mieux adaptée aux besoins d'analyse et de faciliter son évolution.

---

## Documents associés

- [README.md](../README.md)
- [Database_Schema.md](Database_Schema.md)
- [Data_Dictionary.md](Data_Dictionary.md)
- [Data_Generation.md](Data_Generation.md)
- [Business_Analysis.md](Business_Analysis.md)