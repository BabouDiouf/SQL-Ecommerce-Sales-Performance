
/* ============================================================

		MISSION 1 : EXPLORATION ET AUDIT DE LA BASE DE DONNÉES

   ============================================================ */


/* ============================================================
   1. EXPLORATION DES TABLES
   ============================================================ */

-- 1. Lister les tables

SELECT
    TABLE_SCHEMA AS SchemaName,
    TABLE_NAME AS TableName
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


-- 2. Compter les tables

SELECT
    COUNT(*) AS NombreTables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';


-- 3. Afficher le nombre de lignes de chaque table

SELECT
    t.name AS NomTable,
    SUM(p.rows) AS NombreLignes
FROM sys.tables AS t
INNER JOIN sys.partitions AS p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;



/* ============================================================
   2. IDENTIFICATION DES CLÉS PRIMAIRES ET ÉTRANGÈRES
   ============================================================ */

-- 1. Identifier les clés primaires

SELECT
    t.name AS NomTable,
    c.name AS NomColonne,
    kc.name AS NomClePrimaire
FROM sys.key_constraints AS kc
INNER JOIN sys.tables AS t
    ON kc.parent_object_id = t.object_id
INNER JOIN sys.index_columns AS ic
    ON kc.parent_object_id = ic.object_id
    AND kc.unique_index_id = ic.index_id
INNER JOIN sys.columns AS c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE kc.type = 'PK'
ORDER BY t.name, ic.key_ordinal;


-- .2. Identifier les clés étrangères

SELECT
    fk.name AS NomCleEtrangere,
    OBJECT_NAME(fk.parent_object_id) AS TableEnfant,
    c1.name AS ColonneEnfant,
    OBJECT_NAME(fk.referenced_object_id) AS TableParent,
    c2.name AS ColonneParent
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.columns AS c1
    ON fkc.parent_object_id = c1.object_id
    AND fkc.parent_column_id = c1.column_id
INNER JOIN sys.columns AS c2
    ON fkc.referenced_object_id = c2.object_id
    AND fkc.referenced_column_id = c2.column_id
ORDER BY TableEnfant, NomCleEtrangere;



/* ============================================================
   3. VÉRIFICATION DES RELATIONS
   ============================================================ */

-- 1. Vérifier l'état des clés étrangères

SELECT
    name AS NomContrainte,
    OBJECT_NAME(parent_object_id) AS TableEnfant,
    OBJECT_NAME(referenced_object_id) AS TableParent,
    is_disabled AS ContrainteDesactivee,
    is_not_trusted AS ContrainteNonVerifiee
FROM sys.foreign_keys
ORDER BY TableEnfant, NomContrainte;


-- 2. Détecter les références orphelines

DECLARE @SQL NVARCHAR(MAX) = N'';

SELECT @SQL = @SQL +
    CASE WHEN @SQL = N'' THEN N'' ELSE N'
UNION ALL
' END +
    N'SELECT ' +
    N'''' + fk.name + N''' AS NomCleEtrangere, ' +
    N'''' + OBJECT_NAME(fk.parent_object_id) + N''' AS TableEnfant, ' +
    N'''' + OBJECT_NAME(fk.referenced_object_id) + N''' AS TableParent, ' +
    N'COUNT(*) AS NombreReferencesOrphelines ' +
    N'FROM ' + QUOTENAME(SCHEMA_NAME(pt.schema_id)) +
    N'.' + QUOTENAME(pt.name) + N' AS enfant ' +
    N'WHERE ' + (
        SELECT STUFF((
            SELECT
                N' AND enfant.' + QUOTENAME(pc.name) + N' IS NOT NULL'
            FROM sys.foreign_key_columns AS fkc2
            INNER JOIN sys.columns AS pc
                ON fkc2.parent_object_id = pc.object_id
                AND fkc2.parent_column_id = pc.column_id
            WHERE fkc2.constraint_object_id = fk.object_id
            ORDER BY fkc2.constraint_column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 5, N'')
    ) +
    N' AND NOT EXISTS (SELECT 1 FROM ' +
    QUOTENAME(SCHEMA_NAME(rt.schema_id)) + N'.' +
    QUOTENAME(rt.name) + N' AS parent WHERE ' +
    (
        SELECT STUFF((
            SELECT
                N' AND parent.' + QUOTENAME(rc.name) +
                N' = enfant.' + QUOTENAME(pc.name)
            FROM sys.foreign_key_columns AS fkc3
            INNER JOIN sys.columns AS pc
                ON fkc3.parent_object_id = pc.object_id
                AND fkc3.parent_column_id = pc.column_id
            INNER JOIN sys.columns AS rc
                ON fkc3.referenced_object_id = rc.object_id
                AND fkc3.referenced_column_id = rc.column_id
            WHERE fkc3.constraint_object_id = fk.object_id
            ORDER BY fkc3.constraint_column_id
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 5, N'')
    ) +
    N')'

FROM sys.foreign_keys AS fk
INNER JOIN sys.tables AS pt
    ON fk.parent_object_id = pt.object_id
INNER JOIN sys.tables AS rt
    ON fk.referenced_object_id = rt.object_id;

IF @SQL <> N''
BEGIN
    EXEC sp_executesql @SQL;
END;



/* ============================================================
   4. DÉTECTION DES VALEURS NULL
   ============================================================ */

DECLARE @SQL_NULL NVARCHAR(MAX) = N'';

SELECT @SQL_NULL = @SQL_NULL +
    CASE WHEN @SQL_NULL = N'' THEN N'' ELSE N'
UNION ALL
' END +
    N'SELECT ' +
    N'''' + t.name + N''' AS NomTable, ' +
    N'''' + c.name + N''' AS NomColonne, ' +
    N'COUNT(*) AS NombreValeursNULL ' +
    N'FROM ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) +
    N'.' + QUOTENAME(t.name) +
    N' WHERE ' + QUOTENAME(c.name) + N' IS NULL'
FROM sys.tables AS t
INNER JOIN sys.columns AS c
    ON t.object_id = c.object_id ; 

IF @SQL_NULL <> N''
BEGIN
    EXEC sp_executesql @SQL_NULL;
END;


 -- 2. Affiche uniquement les colonnes contenant des NULL.
 
GO
DECLARE @SQL NVARCHAR(MAX) = N'';

SELECT @SQL = @SQL +
    CASE WHEN @SQL = N'' THEN N'' ELSE N'
    UNION ALL
    ' END +
    N'SELECT
        N''' + s.name + N'.' + t.name + N''' AS TableName,
        N''' + c.name + N''' AS ColumnName,
        COUNT(*) AS Nombre_NULL
    FROM ' + QUOTENAME(s.name) + N'.' + QUOTENAME(t.name) + N'
    WHERE ' + QUOTENAME(c.name) + N' IS NULL
    HAVING COUNT(*) > 0'
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
INNER JOIN sys.columns AS c
    ON t.object_id = c.object_id
WHERE t.is_ms_shipped = 0;

IF @SQL <> N''
BEGIN
    SET @SQL = N'
        SELECT TableName, ColumnName, Nombre_NULL
        FROM (' + @SQL + N') AS Resultats
        ORDER BY TableName, ColumnName;';

    EXEC sp_executesql @SQL;
END;


/* ============================================================
   5. DÉTECTION DES DOUBLONS SUR LES CLES PRIMAIRES
   ============================================================ */

DECLARE @SQL_PK NVARCHAR(MAX) = N'';

SELECT @SQL_PK = @SQL_PK +
    CASE WHEN @SQL_PK = N'' THEN N'' ELSE N'
UNION ALL
' END +
    N'SELECT ' +
    N'''' + t.name + N''' AS NomTable, ' +
    N'''' + kc.name + N''' AS ClePrimaire, ' +
    N'COUNT(*) AS NombreDoublons ' +
    N'FROM ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) +
    N'.' + QUOTENAME(t.name) +
    N' GROUP BY ' +
    (
        SELECT STUFF((
            SELECT N', ' + QUOTENAME(c.name)
            FROM sys.index_columns AS ic
            INNER JOIN sys.columns AS c
                ON ic.object_id = c.object_id
                AND ic.column_id = c.column_id
            WHERE ic.object_id = kc.parent_object_id
              AND ic.index_id = kc.unique_index_id
            ORDER BY ic.key_ordinal
            FOR XML PATH(''), TYPE
        ).value('.', 'NVARCHAR(MAX)'), 1, 2, N'')
    ) +
    N' HAVING COUNT(*) > 1'
FROM sys.key_constraints AS kc
INNER JOIN sys.tables AS t
    ON kc.parent_object_id = t.object_id
WHERE kc.type = 'PK';

IF @SQL_PK <> N''
BEGIN
    EXEC sp_executesql @SQL_PK;
END;


/* ============================================================
   6. DÉTECTION DES INCOHÉRENCES ENTRE LES TABLES
   ============================================================ */

-- 1. Commandes sans détail

SELECT
    o.OrderID
FROM Orders AS o
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.OrderDetails AS od
    WHERE od.OrderID = o.OrderID
);


-- 2. Clients sans commande

SELECT
    c.CustomerID
FROM dbo.Customers AS c
LEFT JOIN Orders AS o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;


-- 3. Produits sans mouvement de stock

SELECT
    p.ProductID,
    p.ProductName
FROM dbo.Products AS p
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.StockMovements AS sm
    WHERE sm.ProductID = p.ProductID
);


/* ============================================================
        BILAN DE L'EXPLORATION ET DE L'AUDIT DE LA BASE
   ============================================================

   1. STRUCTURE
      - 16 tables
      - 398 656 lignes au total

   2. CLÉS
      - 16 clés primaires
      - 18 clés étrangères
      - Toutes les contraintes sont actives et fiables

   3. INTÉGRITÉ RÉFÉRENTIELLE
      - 0 référence orpheline
      - 0 commande sans détail
      - 0 produit sans mouvement de stock

   4. QUALITÉ DES DONNÉES
      - Valeurs NULL présentes dans 8 colonnes
      - Aucun doublon de clé primaire détecté
      - 300 clients sans commande

   5. OBSERVATIONS
      - Les NULL sont majoritairement cohérents avec les règles métier.
      - Les références des mouvements de stock restent à documenter.
      - Les clients sans commande pourront faire l'objet d'une analyse
        commerciale ultérieure.

   ============================================================ */