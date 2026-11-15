import random
import pandas as pd

from datetime import datetime, timedelta
from config import TABLE_SIZES




def generate_inventory(df_products, df_warehouses):
    """Générer les stocks des produits dans les entrepôts."""

    target_size = TABLE_SIZES["Inventory"]

    # Vérifier les DataFrames nécessaires
    required_dataframes = {
        "Products": (df_products, ["ProductID"]),
        "Warehouses": (df_warehouses, ["WarehouseID"])
    }

    for table_name, (df, required_columns) in required_dataframes.items():

        if df.empty:
            raise ValueError(f"La table {table_name} est vide.")

        missing_columns = [
            column for column in required_columns
            if column not in df.columns
        ]

        if missing_columns:
            raise ValueError(
                f"Colonnes manquantes dans {table_name} : {missing_columns}"
            )

    # Vérifier l'unicité des identifiants
    if df_products["ProductID"].duplicated().any():
        raise ValueError("Des ProductID en double ont été détectés.")

    if df_warehouses["WarehouseID"].duplicated().any():
        raise ValueError("Des WarehouseID en double ont été détectés.")

    # Construire les associations possibles entre produits et entrepôts
    combinations = [
        (product_id, warehouse_id)
        for product_id in df_products["ProductID"]
        for warehouse_id in df_warehouses["WarehouseID"]
    ]

    if target_size > len(combinations):
        raise ValueError(
            "Le nombre de stocks demandé dépasse les combinaisons possibles."
        )

    # Sélectionner des associations uniques
    selected_combinations = random.sample(
        combinations,
        target_size
    )

    # Définir la période de mise à jour
    start_date = datetime(2026, 1, 1)
    end_date = datetime.now().replace(
        hour=0,
        minute=0,
        second=0,
        microsecond=0
    )

    if end_date < start_date:
        raise ValueError(
            "La date actuelle est antérieure au début de la période."
        )

    total_days = (end_date - start_date).days

    inventory_data = []

    for inventory_id, (product_id, warehouse_id) in enumerate(
        selected_combinations,
        start=1
    ):

        stock_quantity = random.randint(0, 500)
        reorder_level = random.randint(10, 100)

        last_updated = (
            start_date
            + timedelta(days=random.randint(0, total_days))
        )

        inventory_data.append({
            "InventoryID": inventory_id,
            "ProductID": product_id,
            "WarehouseID": warehouse_id,
            "StockQuantity": stock_quantity,
            "ReorderLevel": reorder_level,
            "LastUpdated": last_updated
        })

    df_inventory = pd.DataFrame(inventory_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume
    if len(df_inventory) != target_size:
        raise ValueError("Le nombre de lignes Inventory est incorrect.")

    # Vérifier les colonnes
    expected_columns = [
        "InventoryID",
        "ProductID",
        "WarehouseID",
        "StockQuantity",
        "ReorderLevel",
        "LastUpdated"
    ]

    if df_inventory.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier les valeurs manquantes
    if df_inventory.isnull().any().any():
        raise ValueError("Des valeurs manquantes ont été détectées.")

    # Vérifier les identifiants
    if df_inventory["InventoryID"].duplicated().any():
        raise ValueError("Des InventoryID en double ont été détectés.")

    if df_inventory["InventoryID"].tolist() != list(
        range(1, target_size + 1)
    ):
        raise ValueError("Les InventoryID ne respectent pas la séquence.")

    # Vérifier les types des colonnes numériques
    numeric_columns = [
        "InventoryID",
        "ProductID",
        "WarehouseID",
        "StockQuantity",
        "ReorderLevel"
    ]

    for column in numeric_columns:
        if not pd.api.types.is_integer_dtype(df_inventory[column]):
            raise ValueError(
                f"Le type de la colonne {column} est incorrect."
            )

    # Vérifier les clés étrangères
    if not df_inventory["ProductID"].isin(
        df_products["ProductID"]
    ).all():
        raise ValueError("Un ProductID invalide a été détecté.")

    if not df_inventory["WarehouseID"].isin(
        df_warehouses["WarehouseID"]
    ).all():
        raise ValueError("Un WarehouseID invalide a été détecté.")


    # Vérifier l'unicité des associations produit-entrepôt
    if df_inventory.duplicated(
        subset=["ProductID", "WarehouseID"]
    ).any():
        raise ValueError(
            "Une association ProductID-WarehouseID est répétée."
        )

    # Vérifier que les identifiants sources sont exploitables
    if df_products["ProductID"].isnull().any():
        raise ValueError("Des ProductID manquants ont été détectés.")
    
    if df_warehouses["WarehouseID"].isnull().any():
        raise ValueError("Des WarehouseID manquants ont été détectés.")

    # Vérifier les quantités en stock
    if (
        (df_inventory["StockQuantity"] < 0)
        | (df_inventory["StockQuantity"] > 500)
    ).any():
        raise ValueError("Une quantité en stock est invalide.")

    # Vérifier les seuils de réapprovisionnement
    if (
        (df_inventory["ReorderLevel"] < 10)
        | (df_inventory["ReorderLevel"] > 100)
    ).any():
        raise ValueError("Un seuil de réapprovisionnement est invalide.")

    # Vérifier les dates de mise à jour
    if (
        (df_inventory["LastUpdated"] < start_date)
        | (df_inventory["LastUpdated"] > end_date)
    ).any():
        raise ValueError("Une date de mise à jour est invalide.")

    return df_inventory



def generate_stock_movements(df_products, df_warehouses):
    """Générer les mouvements de stock des produits dans les entrepôts."""

    target_size = TABLE_SIZES["StockMovements"]

    # Vérifier les DataFrames sources
    required_dataframes = {
        "Products": (df_products, ["ProductID"]),
        "Warehouses": (df_warehouses, ["WarehouseID"])
    }

    for table_name, (df, required_columns) in required_dataframes.items():
        if df.empty:
            raise ValueError(f"La table {table_name} est vide.")

        missing_columns = [
            column for column in required_columns
            if column not in df.columns
        ]

        if missing_columns:
            raise ValueError(
                f"Colonnes manquantes dans {table_name} : {missing_columns}"
            )

    # Vérifier les identifiants sources
    if df_products["ProductID"].isnull().any():
        raise ValueError("Des ProductID manquants ont été détectés.")

    if df_warehouses["WarehouseID"].isnull().any():
        raise ValueError("Des WarehouseID manquants ont été détectés.")

    if df_products["ProductID"].duplicated().any():
        raise ValueError("Des ProductID en double ont été détectés.")

    if df_warehouses["WarehouseID"].duplicated().any():
        raise ValueError("Des WarehouseID en double ont été détectés.")

    product_ids = df_products["ProductID"].tolist()
    warehouse_ids = df_warehouses["WarehouseID"].tolist()

    if len(warehouse_ids) < 2:
        raise ValueError(
            "Au moins deux entrepôts sont nécessaires pour les transferts."
        )

    # Paramètres de génération
    start_date = datetime(2026, 1, 1)
    end_date = datetime.now()

    if end_date < start_date:
        raise ValueError(
            "La date actuelle est antérieure au début de la période."
        )

    total_seconds = int((end_date - start_date).total_seconds())

    movement_types = [
        "IN",
        "OUT",
        "ADJUSTMENT"
    ]

    movement_data = []
    movement_id = 1
    reference_id = 1

    # Générer 24 000 mouvements classiques
    regular_movements = target_size - 6_000

    for _ in range(regular_movements):
        movement_type = random.choices(
            movement_types,
            weights=[0.40, 0.40, 0.20],
            k=1
        )[0]

        movement_date = (
            start_date
            + timedelta(seconds=random.randint(0, total_seconds))
        )

        movement_data.append({
            "MovementID": movement_id,
            "ProductID": random.choice(product_ids),
            "WarehouseID": random.choice(warehouse_ids),
            "MovementDate": movement_date,
            "MovementType": movement_type,
            "Quantity": random.randint(1, 200),
            "ReferenceID": None
        })

        movement_id += 1

    # Générer 3 000 transferts, chacun composé de deux mouvements
    for _ in range(3_000):
        product_id = random.choice(product_ids)

        source_warehouse, destination_warehouse = random.sample(
            warehouse_ids, 2
        )

        quantity = random.randint(1, 200)

        movement_date = (
            start_date
            + timedelta(seconds=random.randint(0, total_seconds))
        )

        # Sortie du stock de l'entrepôt source
        movement_data.append({
            "MovementID": movement_id,
            "ProductID": product_id,
            "WarehouseID": source_warehouse,
            "MovementDate": movement_date,
            "MovementType": "TRANSFER_OUT",
            "Quantity": quantity,
            "ReferenceID": reference_id
        })

        movement_id += 1

        # Entrée du stock dans l'entrepôt destinataire
        movement_data.append({
            "MovementID": movement_id,
            "ProductID": product_id,
            "WarehouseID": destination_warehouse,
            "MovementDate": movement_date,
            "MovementType": "TRANSFER_IN",
            "Quantity": quantity,
            "ReferenceID": reference_id
        })

        movement_id += 1
        reference_id += 1

    # Créer le DataFrame
    df_movements = pd.DataFrame(movement_data)

    # Convertir ReferenceID en entier nullable pour conserver les valeurs NULL
    df_movements["ReferenceID"] = df_movements["ReferenceID"].astype("Int64")

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Contrôles qualité
    expected_columns = [
        "MovementID",
        "ProductID",
        "WarehouseID",
        "MovementDate",
        "MovementType",
        "Quantity",
        "ReferenceID"
    ]

    if len(df_movements) != target_size:
        raise ValueError("Le nombre de mouvements générés est incorrect.")

    if list(df_movements.columns) != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    if df_movements.isnull().any().any():
        # ReferenceID est la seule colonne autorisée à contenir des NULL
        if df_movements.drop(columns=["ReferenceID"]).isnull().any().any():
            raise ValueError("Des valeurs manquantes ont été détectées.")

    if df_movements["MovementID"].duplicated().any():
        raise ValueError("Des MovementID en double ont été détectés.")

    if df_movements["MovementID"].tolist() != list(
        range(1, target_size + 1)
    ):
        raise ValueError("La séquence des MovementID est incorrecte.")

    numeric_columns = [
        "MovementID",
        "ProductID",
        "WarehouseID",
        "Quantity"
    ]

    for column in numeric_columns:
        if not pd.api.types.is_integer_dtype(df_movements[column]):
            raise ValueError(f"Le type de la colonne {column} est incorrect.")

    if not df_movements["ProductID"].isin(product_ids).all():
        raise ValueError("Des ProductID inconnus ont été détectés.")

    if not df_movements["WarehouseID"].isin(warehouse_ids).all():
        raise ValueError("Des WarehouseID inconnus ont été détectés.")

    allowed_types = [
        "IN",
        "OUT",
        "ADJUSTMENT",
        "TRANSFER_IN",
        "TRANSFER_OUT"
    ]

    if not df_movements["MovementType"].isin(allowed_types).all():
        raise ValueError("Des types de mouvements non autorisés ont été détectés.")

    if not df_movements["Quantity"].between(1, 200).all():
        raise ValueError("Des quantités hors limites ont été détectées.")

    if not df_movements["MovementDate"].between(
        start_date, end_date
    ).all():
        raise ValueError("Des dates de mouvements hors période ont été détectées.")

    # Vérifier la cohérence des transferts
    transfers = df_movements[
        df_movements["MovementType"].isin(
            ["TRANSFER_IN", "TRANSFER_OUT"]
        )
    ]


    # Vérifier le type entier nullable de ReferenceID
    if str(df_movements["ReferenceID"].dtype) != "Int64":
        raise ValueError(
            "La colonne ReferenceID doit utiliser le type entier nullable Int64."
        )
    
    # Vérifier les références des mouvements
    regular_movements_df = df_movements[
        df_movements["MovementType"].isin(
            ["IN", "OUT", "ADJUSTMENT"]
        )
    ]

    if transfers["ReferenceID"].isnull().any():
        raise ValueError(
            "Un mouvement de transfert ne possède pas de ReferenceID."
        )

    if regular_movements_df["ReferenceID"].notna().any():
        raise ValueError(
            "Un mouvement classique possède un ReferenceID inattendu."
        )

    if transfers["ReferenceID"].nunique() != 3_000:
        raise ValueError(
            "Le nombre de références de transfert est incorrect."
        )

    for ref_id, group in transfers.groupby("ReferenceID"):
        if len(group) != 2:
            raise ValueError(
                f"Le transfert {ref_id} ne comporte pas deux mouvements."
            )

        if set(group["MovementType"]) != {
            "TRANSFER_IN", "TRANSFER_OUT"
        }:
            raise ValueError(
                f"Le transfert {ref_id} est incohérent."
            )

        if group["ProductID"].nunique() != 1:
            raise ValueError(
                f"Le transfert {ref_id} concerne plusieurs produits."
            )

        if group["WarehouseID"].nunique() != 2:
            raise ValueError(
                f"Le transfert {ref_id} doit concerner deux entrepôts."
            )

        if group["Quantity"].nunique() != 1:
            raise ValueError(
                f"Les quantités du transfert {ref_id} sont différentes."
            )

        if group["MovementDate"].nunique() != 1:
            raise ValueError(
                f"Les dates du transfert {ref_id} sont différentes."
            )

    return df_movements

