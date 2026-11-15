# Business Analysis

## 1. Présentation générale

Ce document présente les analyses métier réalisées dans le cadre du projet **E-commerce Sales Performance** à l'aide de SQL Server.

L'objectif est d'exploiter les données de la base `EcommerceAnalyticsDB` afin d'évaluer les performances commerciales, comprendre le comportement des clients, mesurer la rentabilité des produits et analyser les opérations financières, logistiques et la gestion des stocks.

Les analyses sont organisées en neuf missions indépendantes, chacune répondant à une problématique métier précise.

### Environnement technique

| Technologie | Utilisation |
|---|---|
| Microsoft SQL Server | Stockage et interrogation des données |
| SQL | Analyse et transformation des données |
| SQL Server Management Studio (SSMS) | Exécution et validation des requêtes |
| Python | Génération des données synthétiques |
| CSV | Importation des données dans SQL Server |

### Base de données

Les analyses reposent sur `EcommerceAnalyticsDB`, composée de 16 tables relationnelles.

Les données ont été générées avec Python, puis importées dans SQL Server. Les relations entre les tables sont assurées par les clés primaires et étrangères définies dans le schéma.

## 2. Organisation des missions

Les neuf missions sont regroupées dans le dossier `03_Business_Analysis/`.

| Mission | Fichier SQL | Domaine d'analyse |
|---|---|---|
| 02 | `Mission_02_Global_Sales.sql` | Performance globale des ventes |
| 03 | `Mission_03_Time_Analysis.sql` | Analyse temporelle |
| 04 | `Mission_04_Product_Analysis.sql` | Performance des produits |
| 05 | `Mission_05_Customer_Segmentation.sql` | Segmentation des clients |
| 06 | `Mission_06_Cohort_Retention.sql` | Rétention et analyse des cohortes |
| 07 | `Mission_07_Employee_Performance.sql` | Performance des employés |
| 08 | `Mission_08_Payments_Refunds.sql` | Paiements et remboursements |
| 09 | `Mission_09_Logistics.sql` | Performance logistique |
| 10 | `Mission_10_Inventory.sql` | Gestion des stocks |

---

## 3. Détail des missions

### Mission 02 : Global Sales Analysis

**Objectif métier**

Évaluer la performance commerciale globale de l'entreprise et mesurer l'évolution du chiffre d'affaires sur l'ensemble de la période étudiée.

#### 1. Indicateurs globaux

| Indicateur | Résultat |
|---|---:|
| Chiffre d'affaires total | 240 335 069,75 |
| Nombre total de commandes | 60 000 |
| Nombre de clients actifs | 14 747 |
| Panier moyen | 4 005,58 |
| Quantités totales vendues | 824 530 |

#### 2. Évolution annuelle du chiffre d'affaires

| Année | Chiffre d'affaires | Évolution annuelle |
|---|---:|---:|
| 2021 | 1 650 942,30 | — |
| 2022 | 6 460 542,85 | +291,32 % |
| 2023 | 14 694 613,55 | +127,45 % |
| 2024 | 28 706 258,56 | +95,35 % |
| 2025 | 56 178 441,37 | +95,70 % |
| 2026 | 132 644 271,14 | +136,11 % |

#### 3. Principaux constats

- Le chiffre d'affaires progresse chaque année sur la période étudiée.
- La croissance est particulièrement forte en 2022, avec une augmentation de 291,32 %.
- L'année 2026 présente le chiffre d'affaires annuel le plus élevé.
- Le nombre de clients actifs est inférieur au nombre total de clients enregistrés dans la base.

#### 4. Règles de calcul retenues

- Le chiffre d'affaires est calculé après application des remises accordées sur les lignes de commande.
- Les remboursements ne sont pas déduits du chiffre d'affaires dans cette analyse.
- Toutes les commandes sont incluses, quel que soit leur statut.
- L'année 2026 est considérée comme une année complète dans le jeu de données synthétique.

#### 5. Compétences SQL mobilisées

- Agrégations : `SUM()`, `COUNT()`, `AVG()`.
- Regroupements : `GROUP BY`.
- Jointures : `INNER JOIN`.
- Expressions conditionnelles : `CASE WHEN`.
- Expressions de table communes : `CTE (WITH)`.
- Fonction de fenêtre : `LAG()`.
- Calcul des variations annuelles en valeur et en pourcentage.

**Valeur métier**

Cette analyse fournit une vision globale de l'activité commerciale. Elle permet de mesurer le niveau des ventes, de suivre la croissance et de comparer les performances d'une année à l'autre.

### Mission 03 : Time Analysis

**Objectif métier**

Étudier l'évolution de l'activité commerciale selon différentes périodes afin d'identifier les tendances, les variations mensuelles et les périodes les plus performantes.

#### 1. Analyse mensuelle

- Calcul du chiffre d'affaires par année et par mois.
- Identification des périodes les plus et les moins performantes.
- Analyse de la répartition du chiffre d'affaires sur les 72 périodes mensuelles de janvier 2021 à décembre 2026.

#### 2. Évolution du chiffre d'affaires

Deux niveaux de comparaison ont été étudiés :

- **MoM (Month-over-Month)** : comparaison avec le mois précédent.
- **YoY (Year-over-Year)** : comparaison avec le même mois de l'année précédente.

Les variations sont calculées en valeur absolue et en pourcentage.

#### 3. Analyse cumulative

- Calcul du chiffre d'affaires cumulé depuis le début de chaque année (YTD).
- Vérification de la correspondance entre le cumul de décembre et le chiffre d'affaires annuel.

#### 4. Tendance et classement

- Calcul d'une moyenne mobile sur trois mois.
- Classement des 72 périodes mensuelles selon leur chiffre d'affaires.

#### 5. Principaux constats

| Indicateur | Résultat |
|---|---:|
| Meilleure période | Décembre 2026 |
| CA de décembre 2026 | 21 669 558,97 |
| Période la moins performante | Janvier 2021 |
| CA de janvier 2021 | 9 884,77 |
| Croissance MoM en décembre 2026 | +41,20 % |
| Croissance YoY en décembre 2026 | +249,11 % |

- Le chiffre d'affaires mensuel présente une progression globale sur la période 2021-2026.
- Décembre 2026 constitue la période la plus performante.
- Janvier 2021 présente le chiffre d'affaires le plus faible.

#### 6. Compétences SQL mobilisées

- Fonctions temporelles : `YEAR()`, `MONTH()`, `DATENAME()`.
- Agrégations : `SUM()`, `AVG()`.
- Regroupements et tris : `GROUP BY`, `ORDER BY`.
- CTE : `WITH`.
- Fonction de fenêtre : `LAG()`.
- Clauses analytiques : `OVER()`, `PARTITION BY`.
- Fenêtres cumulatives : `ROWS BETWEEN`.
- Classement : `RANK()`.

**Valeur métier**

L'analyse temporelle permet de détecter les tendances, de comparer les performances mensuelles et d'identifier les périodes de forte activité. Elle constitue également une base pour les analyses de saisonnalité et la planification commerciale.

### Mission 04 : Product Analysis

**Objectif métier**

Évaluer les performances commerciales et financières des produits afin d'identifier les références les plus vendues, les plus rentables et les plus retournées.

#### 1. Performance commerciale

- Identification des 10 produits générant le plus de chiffre d'affaires.
- Classement des cinq meilleurs produits dans chaque catégorie.

#### 2. Rentabilité des produits

- Calcul du chiffre d'affaires net des remises.
- Calcul du coût total des produits vendus.
- Calcul du bénéfice brut et du taux de marge.
- Classement des 50 produits les plus rentables.

#### 3. Analyse des retours

- Identification des produits les plus retournés.
- Calcul du nombre d'enregistrements de retour.
- Calcul des quantités retournées.
- Calcul des montants remboursés.

#### 4. Produits sans vente

Aucun produit sans vente n'a été détecté.

Les 3 000 produits ont enregistré au moins une vente.

#### 5. Principaux constats

| Indicateur | Résultat |
|---|---:|
| Produit générant le plus de CA | Acer Aspire 5 |
| CA du produit | 689 723,78 |
| Produit générant le plus de bénéfice brut | Lenovo ThinkPad |
| Bénéfice brut du produit | 231 720,47 |
| Taux de marge du produit | 35,27 % |
| Nombre de produits sans vente | 0 |

- Le Lenovo ThinkPad présente le bénéfice brut le plus élevé, avec un taux de marge de 35,27 %.
- Quatre produits sont à égalité en tête du classement des retours, avec neuf retours chacun.
- Aucun produit ne présente une absence totale de ventes.

#### 6. Compétences SQL mobilisées

- Jointures : `INNER JOIN`.
- Agrégations : `GROUP BY`, `SUM()`, `COUNT()`.
- Limitation des résultats : `TOP`.
- CTE : `WITH`.
- Fonctions de classement : `RANK()`, `DENSE_RANK()`.
- Fonctions de fenêtre : `PARTITION BY`.
- Recherche d'absence de correspondance : `NOT EXISTS`.
- Expressions conditionnelles : `CASE WHEN`.

**Valeur métier**

Cette analyse permet de distinguer les produits qui contribuent le plus au chiffre d'affaires de ceux qui génèrent le plus de bénéfice. Elle aide également à surveiller les retours et à identifier les références nécessitant une attention particulière.

### Mission 05 : Customer Segmentation

**Objectif métier**

Analyser le comportement des clients, segmenter la clientèle selon la fréquence d'achat et identifier les profils présentant des caractéristiques commerciales différentes.

#### 1. Segmentation de la clientèle

Les clients ont été classés selon leur nombre de commandes.

| Segment | Règle |
|---|---|
| VIP | 10 commandes ou plus |
| Premium | Entre 4 et 9 commandes |
| Regular | Entre 1 et 3 commandes |
| New | Aucun achat |

#### 2. Répartition des segments

| Segment | Nombre de clients | Part de la clientèle |
|---|---:|---:|
| Premium | 8 399 | 55,99 % |
| Regular | 6 235 | 41,57 % |
| New | 253 | 1,69 % |
| VIP | 113 | 0,75 % |
| **Total** | **15 000** | **100 %** |

Le segment Premium représente la majorité de la clientèle, tandis que les clients VIP constituent une proportion plus faible de la base.

#### 3. Analyse RFM

Une analyse RFM a été réalisée à partir de trois dimensions :

- **Recency** : délai depuis le dernier achat.
- **Frequency** : nombre de commandes effectuées.
- **Monetary** : montant total dépensé.

Des scores de 1 à 5 ont été attribués à l'aide de `NTILE()` afin de construire un score RFM permettant de distinguer différents profils clients.

#### 4. Identification des clients à risque

Les clients à risque ont été identifiés selon les critères suivants :

- Au moins deux commandes effectuées.
- Aucune commande depuis plus de 90 jours.

Cette analyse permet de repérer les clients dont l'activité commerciale a diminué.

#### 5. Classement des clients

- Classement des clients selon leur chiffre d'affaires.
- Calcul du nombre de commandes avec `COUNT(DISTINCT OrderID)`.
- Analyse des contributions individuelles à l'activité commerciale.

#### 6. Observations métier

- Le segment Premium représente la majorité de la clientèle.
- Les clients VIP constituent une cible importante pour les actions de fidélisation.
- Les clients sans commande peuvent faire l'objet de campagnes d'activation.
- L'analyse RFM permet d'affiner la connaissance des comportements d'achat.
- L'identification des clients à risque peut aider à mettre en place des campagnes de réactivation.

#### 7. Compétences SQL mobilisées

- Agrégations et regroupements.
- `COUNT(DISTINCT ...)`.
- `CASE WHEN`.
- Fonctions de fenêtre.
- `NTILE()`.
- Classement des clients.
- Calcul de récence, fréquence et montant dépensé.

**Valeur métier**

La segmentation permet d'adapter les actions commerciales aux différents profils de clients, de mieux cibler les campagnes marketing et de renforcer les stratégies de fidélisation.

### Mission 06 : Cohort Retention Analysis

**Objectif métier**

Mesurer la capacité de l'entreprise à conserver ses clients dans le temps et à comprendre l'évolution de leur activité après leur première commande.

#### 1. Identification des cohortes

- Identification du premier mois de commande de chaque client.
- Regroupement des clients selon leur mois d'acquisition.
- Analyse des cohortes de janvier 2021 à décembre 2026.

#### 2. Activité mensuelle des clients

- Calcul du nombre de clients actifs chaque mois.
- Identification des clients actifs après leur mois d'acquisition.
- Suivi de l'évolution de l'activité client dans le temps.

#### 3. Analyse de la rétention

- Calcul du nombre de clients actifs par cohorte et par mois suivant leur acquisition.
- Calcul du taux de rétention de chaque cohorte.
- Comparaison des performances de rétention entre cohortes.

#### 4. Classement des cohortes

- Classement des cohortes selon leur taux de rétention au premier mois suivant l'acquisition.
- Identification des cohortes présentant les meilleurs taux de retour.

#### 5. Comportement d'achat

- Calcul du délai entre deux commandes successives pour chaque client.
- Calcul du délai moyen, minimal et maximal entre les commandes.
- Identification des différences de fréquence d'achat entre les clients.

#### 6. Principales observations

- Les cohortes couvrent la période de janvier 2021 à décembre 2026.
- Le nombre de nouveaux clients acquis chaque mois augmente globalement au fil des années.
- La cohorte de décembre 2026 compte 379 clients.
- Les taux de rétention permettent de comparer le comportement des différentes cohortes.
- Les cohortes récentes disposent d'un recul temporel plus limité que les cohortes anciennes.

#### 7. Points de vigilance

- Les cohortes récentes ne doivent pas être comparées aux anciennes sur des périodes de rétention qu'elles n'ont pas encore atteintes.
- Un délai de zéro jour entre deux commandes signifie que les commandes ont été enregistrées à des dates calendaires identiques.
- Le délai calculé avec `DATEDIFF(DAY)` représente un nombre de jours calendaires, et non une durée exacte en heures.

#### 8. Compétences SQL mobilisées

- CTE.
- Agrégations et regroupements temporels.
- `MIN()` pour identifier le premier achat.
- `COUNT(DISTINCT ...)`.
- Fonctions de date.
- Fonctions de fenêtre.
- Calcul de taux de rétention.

**Valeur métier**

L'analyse par cohortes permet de mesurer la fidélisation, de comparer les comportements des clients acquis à différentes périodes et d'identifier les évolutions de la rétention.

### Mission 07 : Employee Performance

**Objectif métier**

Analyser les commandes et le chiffre d'affaires attribués aux employés, comparer leurs résultats et étudier la répartition de l'activité par département.

#### 1. Classement des employés par chiffre d'affaires

- 100 employés analysés.
- Margot du Lopez (`EmployeeID = 47`) arrive en première position avec un chiffre d'affaires de 2 716 116,7455 FCFA.
- Elle est associée à 659 commandes et 9 133 unités vendues.

#### 2. Clients et commandes par employé

- Calcul du nombre de clients distincts et du nombre de commandes pour chaque employé.
- Margot du Lopez arrive en tête avec 652 clients distincts et 659 commandes.
- Un même client peut être associé à plusieurs employés.

#### 3. Comparaison avec le chiffre d'affaires moyen

| Indicateur | Résultat |
|---|---:|
| CA moyen par employé | 2 403 350,697545 FCFA |
| Employés au-dessus de la moyenne | 52 |
| Employés en dessous de la moyenne | 48 |

#### 4. Analyse par département

Les huit départements ont été analysés.

| Indicateur | Département | Résultat |
|---|---|---:|
| CA le plus élevé | Finance | 38 431 041,5995 FCFA |
| CA le plus faible | Sales | 21 997 641,887 FCFA |

Ces montants correspondent au chiffre d'affaires attribué aux employés de chaque département.

#### 5. Analyse hiérarchique avec ROLLUP

Le chiffre d'affaires a été agrégé à trois niveaux :

- Par employé.
- Par département.
- Au niveau global.

Le chiffre d'affaires global obtenu est de 240 335 069,7545 FCFA.

Ce montant correspond au résultat de la mission 02, ce qui confirme la cohérence des calculs entre les deux analyses.

#### 6. Classement au sein des départements

- Classement des employés par chiffre d'affaires dans leur département avec `DENSE_RANK()`.
- Calcul de la contribution de chaque employé au chiffre d'affaires de son département.
- La contribution la plus élevée observée est celle de Margot du Lopez dans le département Sales, avec 12,35 %.

#### 7. Contrôle de la répartition des commandes

- 100 employés répartis dans huit départements.
- Les 100 employés ont au moins une commande attribuée.
- Les 60 000 commandes sont réparties entre les employés selon leur département.

#### 8. Observations et limites

La colonne `Orders.EmployeeID` permet d'attribuer les commandes aux employés.

Cependant, la signification métier exacte de cette attribution n'est pas établie. Elle peut représenter l'employé ayant enregistré la commande, un responsable commercial ou une attribution générée lors de la création des données synthétiques.

Les résultats doivent donc être interprétés comme une analyse des commandes et du chiffre d'affaires attribués aux employés, et non comme une mesure certaine de leur performance commerciale réelle.

#### 9. Compétences SQL mobilisées

- Jointures entre employés et commandes.
- Agrégations par employé et département.
- `COUNT(DISTINCT ...)`.
- Fonctions de classement : `DENSE_RANK()`.
- Fonctions de fenêtre : `OVER()` et `PARTITION BY`.
- Agrégations hiérarchiques avec `ROLLUP`.

**Valeur métier**

Cette analyse permet de comparer les contributions commerciales attribuées aux employés, d'étudier les différences entre départements et de construire des indicateurs de suivi des équipes.

### Mission 08 : Payments & Refunds

**Objectif métier**

Analyser les moyens de paiement, les échecs de transaction, les montants encaissés, les commandes insuffisamment payées et les remboursements.

#### 1. Répartition des paiements par moyen de paiement

| Moyen de paiement | Nombre de paiements | Part |
|---|---:|---:|
| Card | 16 378 | 25,20 % |
| MobileMoney | 16 336 | 25,13 % |
| BankTransfer | 16 146 | 24,84 % |
| Cash | 16 140 | 24,83 % |

Les quatre moyens de paiement sont utilisés de manière relativement équilibrée.

#### 2. Analyse des paiements échoués

| Indicateur | Résultat |
|---|---:|
| Nombre de tentatives de paiement | 65 000 |
| Paiements échoués | 3 313 |
| Taux d'échec | 5,10 % |

Le taux d'échec est calculé sur le nombre total de tentatives de paiement, et non sur le nombre de commandes.

#### 3. Répartition des statuts de paiement

| Statut | Nombre de paiements |
|---|---:|
| Completed | 51 918 |
| Pending | 4 541 |
| Failed | 3 313 |
| Refunded | 3 176 |
| PartiallyRefunded | 2 052 |
| **Total** | **65 000** |

Les paiements `Completed` représentent environ 79,87 % des tentatives.

Seuls les paiements `Completed` sont considérés comme des paiements validés dans les comparaisons entre montants commandés et montants payés.

#### 4. Commandes partiellement payées

La comparaison entre le montant de chaque commande et les paiements `Completed` permet d'identifier les commandes ayant reçu un paiement supérieur à zéro, mais inférieur au montant de la commande.

Des écarts de 0,01 FCFA ont été observés dans certains résultats. Ils proviennent de différences de précision décimale entre les montants calculés et les montants enregistrés.

Une comparaison à deux décimales permet d'éviter de considérer ces écarts comme de véritables soldes impayés.

#### 5. Commandes sans paiement valide

Les commandes ne possédant aucun paiement au statut `Completed` sont identifiées à l'aide de `NOT EXISTS`.

Elles peuvent avoir des tentatives de paiement échouées, en attente ou ne posséder aucun enregistrement de paiement.

#### 6. Analyse des remboursements

| Indicateur | Résultat |
|---|---:|
| Nombre de retours | 8 000 |
| Montant total remboursé | 7 576 513,74 FCFA |
| Montant moyen remboursé par retour | 947,06 FCFA |

#### 7. Remboursements par motif

- Changement d'avis : montant remboursé le plus élevé, avec 1 132 091,92 FCFA.
- Produit défectueux : nombre de retours le plus élevé, avec 1 184 retours.

Les motifs de retour présentent des volumes et des montants relativement proches.

#### 8. Comparaison entre montants commandés et paiements validés

Sur les 60 000 commandes analysées :

| Classification | Nombre de commandes | Part |
|---|---:|---:|
| Paiement conforme | 46 376 | 77,29 % |
| Paiement insuffisant | 13 624 | 22,71 % |
| Paiement excédentaire | 0 | 0 % |
| **Total** | **60 000** | **100 %** |

Cette classification repose uniquement sur les paiements `Completed` et sur une comparaison des montants arrondis à deux décimales.

#### 9. Conclusion et points de vigilance

L'analyse met en évidence un taux d'échec des paiements de 5,10 % et 13 624 commandes dont le montant payé validé est inférieur au montant calculé de la commande.

Ces commandes ne correspondent pas nécessairement à des impayés définitifs. Certaines peuvent avoir des paiements en attente ou échoués.

Les remboursements représentent un montant total de 7 576 513,74 FCFA pour 8 000 retours.

Il faut également distinguer les paiements au statut `Refunded` ou `PartiallyRefunded` des remboursements enregistrés dans la table `Returns`, afin d'éviter de comptabiliser deux fois une même opération financière.

#### 10. Compétences SQL mobilisées

- Jointures entre commandes, paiements et retours.
- Agrégations financières.
- `GROUP BY`.
- `CASE WHEN`.
- `NOT EXISTS`.
- Comparaisons numériques et arrondis.
- Calcul de taux et de montants moyens.

**Valeur métier**

Cette analyse permet de suivre les flux financiers, de repérer les échecs de paiement, d'identifier les commandes insuffisamment payées et de surveiller les remboursements.

### Mission 09 : Logistics Analysis

**Objectif métier**

Évaluer les performances logistiques des transporteurs à travers les délais de livraison, les coûts d'expédition, les taux de livraison et les retours clients.

#### 1. Délais moyens de livraison

- Analyse des délais moyens, minimums et maximums par transporteur.
- Africa Global Logistics présente le délai moyen le plus faible avec environ 5,43 jours.
- La Poste présente le délai moyen le plus élevé avec environ 5,56 jours.
- L'écart entre les transporteurs reste relativement faible.

#### 2. Identification des livraisons longues

- Identification des expéditions dont le délai de livraison dépasse strictement cinq jours.
- Classification des livraisons selon le respect du seuil de cinq jours.
- Identification individuelle des expéditions présentant des délais importants.

#### 3. Performance globale des transporteurs

- Analyse du volume total des expéditions.
- Analyse des livraisons effectuées, des expéditions annulées et des expéditions en cours.
- Identification du statut `Preparing`, initialement absent de la classification des expéditions en cours.
- Correction de la requête pour intégrer les statuts `Preparing`, `Shipped`, `InTransit` et `Delayed`.

Africa Global Logistics présente initialement le taux de livraison le plus élevé, avec 65,62 %.

Le taux de livraison observé varie entre 64,26 % et 65,62 % selon le transporteur.

#### 4. Répartition globale des statuts

| Statut | Nombre d'expéditions |
|---|---:|
| Delivered | 38 893 |
| InTransit | 6 045 |
| Shipped | 6 001 |
| Delayed | 4 311 |
| Preparing | 2 957 |
| Cancelled | 1 793 |
| **Total** | **60 000** |

Cette répartition montre que les expéditions livrées représentent la majorité des enregistrements.

#### 5. Analyse des coûts de livraison

- Calcul des coûts totaux, moyens, minimums et maximums par transporteur.
- UPS présente le coût moyen le plus faible avec environ 7 702,19 unités monétaires.
- Aramex présente le coût moyen le plus élevé avec environ 7 836,24 unités monétaires.

#### 6. Analyse des retours par transporteur

- Analyse du nombre de retours, des quantités retournées et des montants remboursés par transporteur.
- Vérification de la cardinalité entre `Orders` et `Shipments`.
- Aucune commande ne possède plusieurs expéditions dans le jeu de données actuel.
- Les jointures utilisées ne provoquent donc pas de duplication liée à plusieurs expéditions par commande.

#### 7. Répartition des motifs de retour

- Analyse des différents motifs de retour par transporteur.
- Identification des volumes de retours et des montants remboursés associés à chaque motif.
- Distinction entre les retours potentiellement liés à un problème logistique et ceux relevant d'autres causes, comme le changement d'avis du client.

#### 8. Contrôles de qualité effectués

- Vérification de l'existence de plusieurs expéditions pour une même commande.
- Vérification de l'ensemble des statuts présents dans la table `Shipments`.
- Identification du statut `Preparing`, responsable de l'écart initial dans la classification des expéditions en cours.
- Détection de dates de livraison futures dans certaines expéditions marquées `Delivered`.

Ces dernières dates doivent être examinées avant de considérer les délais calculés comme des mesures opérationnelles réelles.

#### 9. Compétences SQL mobilisées

- Jointures entre `Orders`, `Shipments` et `Returns`.
- Calculs de durées avec les fonctions de date.
- Agrégations avec `AVG()`, `SUM()` et `COUNT()`.
- `CASE WHEN` pour analyser les statuts.
- Comparaison des transporteurs.
- Regroupements par transporteur et statut.

**Valeur métier**

Cette analyse permet de comparer les transporteurs, de surveiller les délais et les coûts d'expédition et d'identifier les points d'amélioration du processus logistique.

### Mission 10 : Inventory Analysis

**Objectif métier**

Analyser les niveaux de stock, identifier les ruptures, évaluer la valeur financière des stocks et étudier la rotation des produits.

#### 1. Identification des produits en rupture

- Cinq produits ont été identifiés avec un stock nul.
- Ces produits sont répartis dans plusieurs entrepôts.
- Leurs seuils de réapprovisionnement permettent de mesurer les besoins de réapprovisionnement.

Ces produits nécessitent une intervention prioritaire afin d'éviter les indisponibilités prolongées.

#### 2. Identification des stocks inférieurs au seuil de réapprovisionnement

- Identification des produits dont le stock est inférieur au `ReorderLevel`.
- Calcul de la quantité à réapprovisionner avec la formule :

`ReorderLevel - StockQuantity`

- Classification métier pour distinguer les ruptures, les réapprovisionnements urgents et les stocks suffisamment approvisionnés.

Le suivi du seuil de réapprovisionnement permet d'anticiper les ruptures et de mieux organiser les commandes fournisseurs.

#### 3. Évaluation de la valeur financière du stock par produit

La valeur du stock a été calculée à partir de la quantité disponible multipliée par le coût unitaire du produit.

**Formule :**

`Valeur du stock = StockQuantity × UnitCost`

L'analyse présente la valeur du stock par couple produit-entrepôt. Une agrégation complémentaire par produit permet d'obtenir une valeur consolidée sur l'ensemble des entrepôts.

#### 4. Valeur financière totale du stock

<text>**Valeur totale du stock : 276 005 175,97**</text>

Cette valeur représente le coût total du stock disponible, calculé sur l'ensemble des produits et des entrepôts.

Cet indicateur permet d'évaluer le capital immobilisé dans les stocks et de suivre son évolution financière.

#### 5. Analyse de la répartition des stocks par entrepôt

- 20 entrepôts ont été analysés.
- Calcul du nombre de produits distincts, de la quantité totale en stock et de la valeur financière du stock pour chaque entrepôt.
- Classement des entrepôts selon la valeur financière de leurs stocks.

#### 6. Identification des produits à faible rotation

Les mouvements de type `OUT` ont été utilisés pour mesurer les sorties de stock sur une période de 12 mois.

La période est calculée à partir de la date maximale enregistrée dans `StockMovements`.

Les produits actifs ont été classés selon leur volume de sorties :

| Catégorie | Quantité sortie |
|---|---:|
| Aucune sortie | 0 unité |
| Faible rotation | De 1 à 10 unités |
| Rotation moyenne | De 11 à 50 unités |
| Forte rotation | Plus de 50 unités |

**Répartition des mouvements de stock**

| Type de mouvement | Nombre d'opérations |
|---|---:|
| OUT | 9 593 |
| IN | 9 581 |
| ADJUSTMENT | 4 826 |
| TRANSFER_IN | 3 000 |
| TRANSFER_OUT | 3 000 |

Les transferts entre entrepôts sont distingués des sorties classiques et ne sont pas inclus dans cette analyse de rotation.

Cette analyse permet d'identifier les produits ayant peu ou pas de sorties enregistrées pendant la période étudiée. Ces produits peuvent nécessiter une révision de la politique d'approvisionnement ou une action commerciale.

#### 7. Création de la vue de suivi des stocks

**Vue créée :** `dbo.vw_StockOverview`

La vue centralise les informations suivantes :

- Identifiant et nom du produit.
- Identifiant et nom de l'entrepôt.
- Quantité disponible.
- Seuil de réapprovisionnement.
- Coût unitaire.
- Valeur financière du stock.
- État du stock.
- Date de dernière mise à jour.

Trois états sont définis :

- `Rupture`
- `Stock faible`
- `Stock suffisant`

La vue a été testée avec succès pour retrouver les cinq produits en rupture de stock.

#### 8. Contrôles de cohérence des données

- Aucun doublon n'a été détecté sur les couples `ProductID` / `WarehouseID` dans la table `Inventory`.
- Chaque produit possède donc au maximum un enregistrement par entrepôt.
- Les cinq types de mouvements attendus dans les données ont été identifiés.

#### 9. Compétences SQL mobilisées

- `SELECT`, `INNER JOIN`, `LEFT JOIN`.
- `GROUP BY` et `HAVING`.
- `COUNT()` et `COUNT(DISTINCT ...)`.
- `SUM()`.
- `CASE WHEN`.
- `COALESCE()`.
- CTE et sous-requêtes.
- `DATEADD()`.
- Fonctions d'agrégation.
- Création de vues SQL avec `CREATE VIEW`.

**Valeur métier**

Cette analyse permet de surveiller les niveaux de stock, de détecter les risques de rupture, d'évaluer le capital immobilisé et d'améliorer le suivi des mouvements de marchandises.

---

## 4. Synthèse des résultats

Les résultats des neuf missions permettent d'obtenir une vue d'ensemble de l'activité commerciale et opérationnelle de l'entreprise.

| Domaine | Principaux résultats |
|---|---|
| Ventes | 240 335 069,75 de chiffre d'affaires |
| Commandes | 60 000 commandes |
| Clients | 14 747 clients actifs |
| Produits | 3 000 produits ayant tous enregistré au moins une vente |
| Segmentation | 8 399 clients Premium et 113 clients VIP |
| Cohortes | Analyse de janvier 2021 à décembre 2026 |
| Employés | 100 employés répartis dans 8 départements |
| Paiements | 5,10 % de paiements échoués |
| Remboursements | 7 576 513,74 FCFA pour 8 000 retours |
| Logistique | 60 000 expéditions analysées |
| Stocks | 5 produits en rupture |
| Entrepôts | 20 entrepôts analysés |
| Valeur du stock | 276 005 175,97 |

*Les indicateurs sont calculés selon les règles et les périmètres propres à chaque mission. Ils ne doivent pas être additionnés ou comparés sans tenir compte de leurs définitions.*

## 5. Compétences SQL mobilisées

Les neuf missions permettent de mettre en pratique des notions SQL allant des requêtes d'agrégation aux fonctions analytiques.

| Compétence | Utilisation |
|---|---|
| `SELECT`, `WHERE`, `ORDER BY` | Extraction et filtrage des données |
| `GROUP BY`, `HAVING` | Agrégation et filtrage des groupes |
| `INNER JOIN`, `LEFT JOIN` | Analyse de données réparties entre plusieurs tables |
| `SUM()`, `AVG()`, `COUNT()` | Calcul des indicateurs métier |
| `COUNT(DISTINCT ...)` | Comptage des entités uniques |
| `CASE WHEN` | Classification et segmentation |
| `LAG()` | Comparaison avec une période précédente |
| `RANK()`, `DENSE_RANK()` | Classement des résultats |
| `NTILE()` | Attribution de scores et segmentation |
| `OVER()` et `PARTITION BY` | Calculs analytiques |
| `ROWS BETWEEN` | Fenêtres de calcul cumulatives et mobiles |
| `ROLLUP` | Agrégation hiérarchique |
| `NOT EXISTS` | Identification des absences de correspondance |
| CTE (`WITH`) | Structuration des requêtes complexes |
| Sous-requêtes | Calculs intermédiaires |
| Fonctions de date | Analyses temporelles et calcul des délais |
| `CREATE VIEW` | Création de vues SQL réutilisables |

## 6. Apport métier du projet

Les analyses couvrent plusieurs dimensions essentielles de la gestion d'une activité e-commerce.

| Domaine | Apport de l'analyse |
|---|---|
| Ventes | Suivre l'évolution du chiffre d'affaires et du volume commercial |
| Temps | Identifier les tendances et variations temporelles |
| Produits | Comprendre la contribution des produits et des catégories |
| Clients | Analyser les comportements et les profils d'achat |
| Fidélisation | Mesurer la rétention des clients |
| Ressources humaines | Comparer les performances attribuées aux employés |
| Finance | Suivre les paiements et les remboursements |
| Logistique | Évaluer les délais, les coûts et les performances des transporteurs |
| Stocks | Surveiller les niveaux de stock et les mouvements de marchandises |

## 7. Limites et précautions d'interprétation

Les données utilisées dans ce projet sont synthétiques. Elles permettent de reproduire des situations d'analyse réalistes, mais les résultats ne représentent pas les performances réelles d'une entreprise.

Certaines précautions sont également nécessaires :

- L'année 2026 est considérée comme complète dans le jeu de données, même si elle ne correspond pas à une année civile entièrement écoulée.
- Les performances des employés mesurent les commandes qui leur sont attribuées, sans garantir que cette attribution représente leur contribution commerciale réelle.
- Les commandes insuffisamment payées ne sont pas nécessairement des impayés définitifs.
- Les statuts des paiements et les enregistrements de retours doivent être distingués pour éviter les doubles comptabilisations.
- Les dates de livraison futures associées à certaines expéditions `Delivered` doivent être examinées.
- Les indicateurs de rotation des stocks reposent sur les mouvements de type `OUT` et excluent les transferts entre entrepôts.

Ces limites doivent être prises en compte lors de toute interprétation ou utilisation des résultats.

## 8. Conclusion

Le projet **E-commerce Sales Performance** met en pratique SQL Server dans un contexte d'analyse de données e-commerce.

À travers neuf missions, il couvre les principales dimensions de la performance commerciale et opérationnelle d'une entreprise.

Il permet notamment de travailler sur :

- La préparation et l'exploitation de données relationnelles.
- La construction d'indicateurs métier.
- Les analyses temporelles et comparatives.
- La segmentation et la rétention des clients.
- L'analyse de la rentabilité des produits.
- Le suivi des paiements et des remboursements.
- L'évaluation des performances logistiques.
- L'analyse des stocks et des mouvements de marchandises.
- L'utilisation de fonctions SQL avancées.
- La création de vues destinées au suivi opérationnel.

L'ensemble des analyses constitue une base pour produire des rapports décisionnels et alimenter des outils de visualisation tels que Power BI.

---

## Documents associés

- [README.md](../README.md)
- [Database_Schema.md](Database_Schema.md)
- [Data_Dictionary.md](Data_Dictionary.md)
- [Data_Generation.md](Data_Generation.md)
- [Query_Optimization.md](Query_Optimization.md)