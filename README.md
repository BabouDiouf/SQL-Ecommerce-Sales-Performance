# Analyse des performances commerciales d'un site e-commerce

📊 **Présentation PowerPoint :** [Consulter la présentation compléte du projet](./_Pr%C3%A9sentation_du_Projet.pdf)

Un projet de SQL Server et de Business Intelligence consacré à l'analyse des performances commerciales d'un site e-commerce, du comportement des clients, de la rentabilité des produits, des opérations de paiement, de la logistique et de la gestion des stocks.

---

## 1. Présentation du projet

### Contexte métier

Les entreprises du secteur du commerce électronique génèrent d'importants volumes de données transactionnelles couvrant plusieurs domaines opérationnels, notamment les ventes, les clients, les produits, les paiements, la logistique et les stocks.

Sans une approche analytique structurée, l'exploitation de ces données pour en extraire des informations pertinentes peut s'avérer complexe. Les entreprises ont besoin de données fiables pour suivre leurs performances, identifier les tendances, comprendre le comportement des clients, optimiser leurs opérations et soutenir leurs décisions stratégiques.

Ce projet simule un environnement de données e-commerce et utilise **Microsoft SQL Server** pour construire une base de données relationnelle, gérer les données transactionnelles, réaliser des analyses métier avancées et optimiser les requêtes SQL.

### Objectifs du projet

Les principaux objectifs sont les suivants :

- Concevoir et implémenter une base de données relationnelle composée de 16 tables.
- Générer des jeux de données synthétiques réalistes à l'aide de Python.
- Garantir la cohérence des clés primaires et étrangères entre les différents jeux de données.
- Importer et gérer les données dans SQL Server.
- Réaliser des analyses métier à l'aide de SQL.
- Identifier les tendances commerciales, le comportement des clients, les performances des produits et les inefficacités opérationnelles.
- Analyser la fidélisation des clients et leurs habitudes d'achat.
- Évaluer les performances des employés, les opérations de paiement, la logistique et la gestion des stocks.
- Optimiser les performances des requêtes grâce à des stratégies d'indexation adaptées.

---

## 2. Technologies et outils

| Technologie | Utilisation |
|---|---|
| Microsoft SQL Server | Système de gestion de base de données relationnelle |
| SQL Server Management Studio (SSMS) | Administration de la base de données et développement SQL |
| SQL | Extraction, transformation, analyse et optimisation des données |
| Python | Génération et automatisation des données synthétiques |
| Pandas | Manipulation des données et génération des fichiers CSV |
| NumPy | Opérations numériques et génération des données |
| Faker | Génération de données synthétiques réalistes |
| CSV | Échange de données et alimentation de la base |
| Git & GitHub | Gestion de versions et documentation du projet |

---

## 3. Architecture de la base de données

Le projet repose sur une base de données relationnelle nommée **EcommerceAnalyticsDB**, composée de 16 tables.

Cette base modélise les principales activités opérationnelles d'une entreprise de commerce électronique.

### Principaux domaines métier

| Domaine métier | Description |
|---|---|
| Gestion des ventes | Commandes, détails des commandes et transactions commerciales |
| Gestion des clients | Informations clients et historique des achats |
| Gestion des produits | Produits, catégories et promotions |
| Gestion des paiements | Transactions de paiement et opérations financières |
| Gestion des retours | Retours de produits et opérations de remboursement |
| Logistique | Suivi des expéditions et des livraisons |
| Gestion des stocks | Niveaux de stock, opérations d'entrepôt et mouvements de stock |
| Ressources humaines | Informations sur les employés et performances commerciales |
| Analyse temporelle | Dimension calendrier pour les analyses chronologiques |

### Principes de conception de la base de données

La base de données respecte les principes de conception des bases de données relationnelles :

- Les clés primaires garantissent l'identification unique des enregistrements.
- Les clés étrangères assurent l'intégrité référentielle entre les tables liées.
- Les relations relient les tables transactionnelles aux dimensions métier correspondantes.
- Les types de données et les contraintes garantissent la cohérence des données.
- Les index non clusterisés et composites contribuent à améliorer les performances des requêtes.

**Décision technique importante :** tous les identifiants des clés primaires sont générés directement avec Python avant l'exportation des fichiers CSV. SQL Server ne génère donc pas ces identifiants à l'aide de `IDENTITY(1,1)`. Les identifiants générés sont également utilisés pour garantir la cohérence des clés étrangères entre les différents jeux de données.

Pour une présentation détaillée de la structure de la base de données, des relations et des contraintes, consultez la [documentation du schéma de la base de données](05_Documentation/Database_Schema.md).

---

## 4. Génération et préparation des données

Les jeux de données sont générés automatiquement à l'aide de Python.

Cette approche permet de créer un environnement e-commerce synthétique, cohérent et reproductible, sans dépendre de données commerciales confidentielles ou contenant des informations personnelles identifiables.

### Processus de génération des données

Le processus de génération suit les principales étapes suivantes :

1. Configurer les paramètres de génération et les paramètres des jeux de données.
2. Générer les jeux de données de référence et les dimensions.
3. Générer les données du calendrier et les informations temporelles.
4. Générer les produits et les données relatives aux stocks.
5. Générer les jeux de données transactionnels.
6. Garantir la cohérence des clés primaires et étrangères.
7. Exporter les jeux de données au format CSV.
8. Valider les fichiers générés avant leur chargement dans la base de données.

### Modules Python

Le processus de génération est organisé en plusieurs modules Python réutilisables :

| Module | Responsabilité |
|---|---|
| `config.py` | Centralisation de la configuration de génération |
| `generate_calendar.py` | Génération du calendrier |
| `generate_dimensions.py` | Génération des dimensions et des données de référence |
| `generate_products.py` | Génération des données relatives aux produits |
| `generate_inventory.py` | Génération des données relatives aux stocks et aux mouvements de stock |
| `generate_transactions.py` | Génération des données transactionnelles |
| `export_csv.py` | Automatisation de l'exportation des fichiers CSV |
| `validate_csv.py` | Validation des jeux de données |
| `main.py` | Script principal d'exécution du processus de génération |

### Contrôles de qualité des données

Le processus de validation porte principalement sur :

- Les valeurs manquantes.
- Les enregistrements en double.
- L'unicité des clés primaires.
- La cohérence des clés étrangères.
- La structure des données et les colonnes attendues.
- L'intégrité des fichiers CSV exportés.

Les jeux de données générés sont stockés dans `02_Dataset/CSV/`.

Pour plus de détails, consultez la [documentation sur la génération des données](05_Documentation/Data_Generation.md).

---

## 5. Analyses métier

La partie analytique est divisée en neuf missions SQL orientées métier, couvrant différents aspects des performances d'une entreprise e-commerce.

Une première étape d'exploration de la base de données permet de comprendre sa structure et le contenu des tables avant de réaliser les analyses.

### Missions d'analyse

| Mission | Domaine d'analyse | Objectif métier |
|---|---|---|
| Mission 02 | Analyse globale des ventes | Évaluer les performances commerciales globales et les principaux indicateurs métier. |
| Mission 03 | Analyse temporelle | Analyser les tendances des ventes, la saisonnalité et les performances dans le temps. |
| Mission 04 | Analyse des produits | Identifier les produits les plus performants et évaluer leur rentabilité. |
| Mission 05 | Segmentation des clients | Comprendre le comportement d'achat des clients et identifier différents groupes de clients. |
| Mission 06 | Analyse des cohortes et de la fidélisation | Mesurer la fidélisation des clients et analyser leur comportement d'achat dans le temps. |
| Mission 07 | Performance des employés | Évaluer les performances des employés à l'aide d'indicateurs métier pertinents. |
| Mission 08 | Paiements et remboursements | Analyser les moyens de paiement, les performances des transactions et les opérations de remboursement. |
| Mission 09 | Analyse logistique | Évaluer les performances des expéditions et des livraisons. |
| Mission 10 | Analyse des stocks | Surveiller les niveaux de stock, identifier les risques de rupture et analyser les mouvements de stock. |

### Questions métier étudiées

Le projet cherche notamment à répondre aux questions suivantes :

- Quelles sont les performances de l'entreprise en matière de chiffre d'affaires et de ventes ?
- Comment les ventes évoluent-elles dans le temps ?
- Quels produits et quelles catégories génèrent les meilleures performances ?
- Quels segments de clients contribuent le plus à l'activité commerciale ?
- Dans quelle mesure l'entreprise parvient-elle à fidéliser ses clients ?
- Comment évaluer les performances des employés ?
- Quels sont les moyens de paiement les plus utilisés ?
- Avec quelle efficacité les commandes sont-elles livrées ?
- Quels produits nécessitent un réapprovisionnement des stocks ?

Les scripts SQL sont disponibles dans le dossier `03_Business_Analysis/`.

Pour une vue d'ensemble des travaux analytiques, consultez la [documentation des analyses métier](05_Documentation/Business_Analysis.md).

---

## 6. Compétences et techniques SQL

Ce projet démontre l'application pratique de notions SQL utilisées dans les environnements professionnels de l'analyse de données et de la Business Intelligence.

### Extraction et transformation des données

- SELECT, WHERE, ORDER BY
- GROUP BY et HAVING
- DISTINCT
- CASE WHEN
- Fonctions d'agrégation : SUM, AVG, COUNT, MIN, MAX
- Gestion des valeurs NULL et expressions conditionnelles

### Analyse des données relationnelles

- INNER JOIN
- LEFT JOIN
- Jointures multi-tables
- Auto-jointures (Self JOIN)
- Exploration des données à partir des relations entre les tables

### SQL avancé

- Expressions de tables communes (CTE)
- Sous-requêtes et sous-requêtes corrélées
- Fonctions de fenêtre
- Fonctions de classement : ROW_NUMBER, RANK, DENSE_RANK
- Fonctions analytiques : LAG, LEAD
- Totaux cumulés et calculs progressifs
- Calculs avec partitionnement
- Fonctions de date et d'heure
- Agrégations conditionnelles

### Business Intelligence et méthodes analytiques

- Calcul des KPI
- Analyse des tendances commerciales
- Segmentation des clients
- Analyse des cohortes
- Analyse de la fidélisation des clients
- Analyse des performances des produits
- Analyse de la rentabilité
- Analyse des paiements et des remboursements
- Analyse des performances logistiques
- Suivi et surveillance des stocks

Ces techniques sont appliquées à des problématiques métier concrètes plutôt que d'être présentées uniquement sous forme d'exercices SQL isolés.

---

## 7. Optimisation des requêtes

Au-delà des analyses SQL, ce projet comprend une phase entièrement consacrée à l'optimisation des requêtes.

L'objectif est d'améliorer les performances des requêtes de la base de données et de comprendre l'influence des stratégies d'indexation sur leur exécution dans SQL Server.

### Travaux d'optimisation

La phase d'optimisation comprend :

- L'analyse des modèles d'accès aux données des requêtes.
- La création d'index non clusterisés.
- La mise en place d'index composites.
- La prise en compte des colonnes utilisées pour les filtres et les jointures.
- L'évaluation des plans d'exécution des requêtes.
- La comparaison des performances avant et après l'optimisation.

### Indexation mise en place

| Type d'index | Nombre implémenté |
|---|---:|
| Index non clusterisés | 16 |
| Index composites | 6 |
| **Total** | **22** |

Les index sont conçus pour répondre aux besoins des analyses réalisées dans le projet.

Leur efficacité doit être évaluée à l'aide des plans d'exécution réels et des statistiques d'exécution, car les index peuvent également entraîner des coûts supplémentaires en matière de stockage et de modification des données.

Pour plus d'informations, consultez la [documentation sur l'optimisation des requêtes](05_Documentation/Query_Optimization.md).

---

## 8. Structure du repository

Le repository est organisé en cinq sections principales afin de séparer la configuration de la base de données, la génération des données, les analyses métier, l'optimisation et la documentation.

```text
SQL-Ecommerce-Sales-Performance/

    01_Database_Setup/
        01_Create_Database.sql
        02_Create_Tables.sql
        03_Create_Constraints.sql
        04_Create_Indexes.sql
        05_Load_Data_From_CSV.sql
        Contrôle_Global_Database.sql
        Vider_lignes.sql
        
    2_Dataset/
        CSV/
            16 fichiers CSV
            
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
            
    03_Business_Analysis/
        01_Database_Exploration.sql
        02_Global_Sales_Analysis.sql
        03_Time_Analysis.sql
        04_Product_Analysis.sql
        05_Customer_Segmentation.sql
        06_Cohort_Retention_Analysis.sql
        07_Employee_Performance.sql
        08_Payments_Refunds_Analysis.sql
        09_Logistics_Analysis.sql
        10_Inventory_Analysis.sql
        
    04_Query_Optimization/
        01_Query_Optimization.sql
        
    05_Documentation/
        Business_Analysis.md
        Data_Dictionary.md
        Data_Generation.md
        Data_Model.png
        Database_Schema.md
        Query_Optimization.md
        
    .gitignore
    README.md
```

---

## 9. Comment reproduire le projet

Les étapes suivantes décrivent le processus général permettant de reproduire le projet en environnement local.

### Prérequis

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Python 3.x.
- Git.
- Un environnement virtuel Python.

### Étape 1 : Cloner le repository

```bash
git clone https://github.com/BabouDiouf/SQL-Ecommerce-Sales-Performance.git

cd SQL-Ecommerce-Sales-Performance
```

### Étape 2 : Configurer l'environnement Python

Créer un environnement virtuel :

```bash
python -m venv venv
```

Activer l'environnement sous Windows :

```powershell
.\venv\Scripts\Activate.ps1
```

Installer les dépendances Python nécessaires :

```bash
pip install pandas numpy faker
```

### Étape 3 : Générer les jeux de données

Accéder au dossier de génération Python :

```bash
cd 02_Dataset/Generation
```

Exécuter le script principal de génération :

```bash
python main.py
```

Les jeux de données seront exportés au format CSV dans le dossier `02_Dataset/CSV/`.

### Étape 4 : Créer et configurer la base de données SQL Server

Ouvrir SQL Server Management Studio et exécuter les scripts de création disponibles dans :

```text
01_Database_Setup/
```

Respecter l'ordre logique des scripts :

1. `01_Create_Database.sql`
2. `02_Create_Tables.sql`
3. `03_Create_Constraints.sql`
4. `04_Create_Indexes.sql`

La base de données créée porte le nom :

```sql
EcommerceAnalyticsDB
```

### Étape 5 : Charger les fichiers CSV

Exécuter le script :

```text
01_Database_Setup/05_Load_Data_From_CSV.sql
```

Vérifier les chemins d'accès aux fichiers CSV dans le script et les adapter à l'emplacement local du repository si nécessaire.

Respecter l'ordre de chargement défini dans le script afin de tenir compte des dépendances entre les clés étrangères des différentes tables.

### Étape 6 : Exécuter les scripts d'analyse métier

Ouvrir les scripts SQL disponibles dans :

```text
03_Business_Analysis/
```

Commencer par l'exploration de la base, puis exécuter les différentes missions analytiques sur `EcommerceAnalyticsDB`.

### Étape 7 : Appliquer l'optimisation des requêtes

Exécuter le script disponible dans :

```text
04_Query_Optimization/01_Query_Optimization.sql
```

Évaluer les plans d'exécution des requêtes et les statistiques de performance avant et après la mise en place des stratégies d'indexation.

---

## 10. Principaux livrables du projet

Le projet produit plusieurs livrables techniques et analytiques :

| Livrable | Description |
|---|---|
| Base de données relationnelle | Une base SQL Server composée de 16 tables |
| Jeux de données synthétiques | 16 fichiers CSV générés avec Python |
| Validation des données | Contrôles automatisés des jeux de données générés |
| Analyses métier | Neuf missions d'analyse SQL, précédées d'une exploration de la base |
| Optimisation SQL | 22 index implémentés |
| Documentation technique | Schéma de la base de données, dictionnaire des données et documentation du projet |

---

## 11. Documentation du projet

La documentation technique détaillée est disponible dans le dossier `05_Documentation/`.

### Modèle relationnel de la base de données

![Modèle relationnel de la base EcommerceAnalyticsDB](05_Documentation/Data_Model.png)

| Document | Description |
|---|---|
| [Schéma de la base de données](05_Documentation/Database_Schema.md) | Architecture de la base, tables et relations |
| [Modèle relationnel](05_Documentation/Data_Model.png) | Représentation visuelle des 16 tables et de leurs relations |
| [Dictionnaire des données](05_Documentation/Data_Dictionary.md) | Définition des colonnes, types de données et significations métier |
| [Génération des données](05_Documentation/Data_Generation.md) | Processus de génération Python et validation des données |
| [Analyses métier](05_Documentation/Business_Analysis.md) | Missions analytiques et enseignements métier |
| [Optimisation des requêtes](05_Documentation/Query_Optimization.md) | Stratégies d'indexation et évaluation des performances des requêtes |

---

## 12. Compétences démontrées

À travers ce projet, les compétences suivantes sont mises en pratique.

**SQL et gestion des bases de données**

- Conception de bases de données relationnelles.
- Administration de bases de données SQL Server.
- Requêtes SQL complexes.
- SQL analytique avancé.
- Optimisation des requêtes et indexation.

**Analyse de données**

- Analyse exploratoire des données.
- Développement de KPI.
- Suivi des performances métier.
- Analyse du comportement des clients.
- Analyse commerciale et opérationnelle.

**Python et ingénierie des données**

- Génération automatisée de données synthétiques.
- Programmation Python modulaire.
- Traitement des données CSV.
- Validation de la qualité des données.
- Gestion de l'intégrité référentielle.

**Pratiques professionnelles**

- Organisation structurée des projets.
- Scripts réutilisables.
- Documentation technique.
- Gestion de versions avec Git et GitHub.

---

## 13. Améliorations futures

Les évolutions possibles du projet comprennent :

- Développer un tableau de bord interactif avec Power BI.
- Construire des processus ETL automatisés.
- Mettre en place des actualisations planifiées des données.
- Intégrer des KPI métier supplémentaires.
- Enrichir la couche analytique avec des méthodes statistiques plus avancées.
- Surveiller les performances de la base de données lorsque les volumes de données augmentent.

---

## 14. Auteur

**Babou Diouf**

Data Analyst en devenir | Business Intelligence

Centres d'intérêt techniques :

- SQL Server
- Python
- Power BI
- Analyse de données
- Business Intelligence

**LinkedIn :** [linkedin.com/in/baboudiouf](https://linkedin.com/in/baboudiouf)

**GitHub :** [github.com/BabouDiouf](https://github.com/BabouDiouf)

---

*Ce projet est développé dans le cadre d'un portfolio professionnel en Analyse de données et Business Intelligence, avec un accent particulier sur la gestion des bases de données SQL Server, l'analyse métier et l'optimisation des requêtes.*