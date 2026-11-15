
from pathlib import Path

import pandas as pd

from config import TABLE_SIZES


# Clés primaires des 16 tables
PRIMARY_KEYS = {
    "Cities": "CityID",
    "Customers": "CustomerID",
    "Categories": "CategoryID",
    "Suppliers": "SupplierID",
    "Products": "ProductID",
    "Employees": "EmployeeID",
    "Promotions": "PromotionID",
    "Warehouses": "WarehouseID",
    "Orders": "OrderID",
    "OrderDetails": "OrderDetailID",
    "Payments": "PaymentID",
    "Shipments": "ShipmentID",
    "Returns": "ReturnID",
    "Inventory": "InventoryID",
    "StockMovements": "MovementID",
    "DimDate": "DateKey"
}


def validate_csv_files(input_dir):
    """Contrôler les fichiers CSV avant leur importation."""

    input_dir = Path(input_dir)

    errors = []
    total_rows = 0

    print("\n========== CONTRÔLE DES FICHIERS CSV ==========\n")

    for table_name, expected_rows in TABLE_SIZES.items():

        file_path = input_dir / f"{table_name}.csv"

        print(f"--- {table_name} ---")

        # Vérifier la présence du fichier
        if not file_path.exists():
            errors.append(f"{table_name} : fichier introuvable.")
            print("ERREUR : fichier introuvable.\n")
            continue

        # Charger le fichier
        try:
            df = pd.read_csv(file_path, encoding="utf-8-sig")
        except Exception as error:
            errors.append(
                f"{table_name} : erreur de lecture ({error})."
            )
            print(f"ERREUR DE LECTURE : {error}\n")
            continue

        # Vérifier le volume
        actual_rows = len(df)
        total_rows += actual_rows

        if actual_rows != expected_rows:
            errors.append(
                f"{table_name} : {actual_rows} lignes au lieu de "
                f"{expected_rows}."
            )
            print(
                f"ERREUR : {actual_rows} lignes au lieu de "
                f"{expected_rows}."
            )
        else:
            print(f"Volume : {actual_rows} lignes - OK")

        # Vérifier les colonnes
        if df.columns.duplicated().any():
            errors.append(
                f"{table_name} : des noms de colonnes sont en double."
            )
            print("ERREUR : colonnes en double.")

        if df.empty:
            errors.append(f"{table_name} : fichier vide.")
            print("ERREUR : fichier vide.")
            continue

        # Vérifier la clé primaire
        primary_key = PRIMARY_KEYS[table_name]

        if primary_key not in df.columns:
            errors.append(
                f"{table_name} : colonne {primary_key} absente."
            )
            print(f"ERREUR : clé primaire {primary_key} absente.")
        else:
            if df[primary_key].isnull().any():
                errors.append(
                    f"{table_name} : valeurs NULL dans {primary_key}."
                )
                print(f"ERREUR : valeurs NULL dans {primary_key}.")

            if df[primary_key].duplicated().any():
                errors.append(
                    f"{table_name} : doublons dans {primary_key}."
                )
                print(f"ERREUR : doublons dans {primary_key}.")

        # Afficher les colonnes contenant des valeurs manquantes
        missing_values = df.isnull().sum()
        missing_values = missing_values[missing_values > 0]

        if not missing_values.empty:
            print("Valeurs manquantes :")
            print(missing_values.to_string())
        else:
            print("Valeurs manquantes : aucune")

        print()

    # Calculer le volume total attendu
    expected_total_rows = sum(TABLE_SIZES.values())

    # Résultat global
    print("========== BILAN GLOBAL ==========")
    print(f"Nombre de fichiers attendus : {len(TABLE_SIZES)}")

    print(f"Nombre total de lignes attendues : {expected_total_rows}")
    print(f"Nombre total de lignes lues : {total_rows}")

    if total_rows == expected_total_rows:
        print("Volume global : OK")
    else:
        print("ERREUR : le volume global ne correspond pas.")

    if errors:
        print(f"\nAnomalies détectées : {len(errors)}")

        for error in errors:
            print(f"- {error}")
    else:
        print("\nTous les contrôles effectués sont réussis.")


if __name__ == "__main__":

    # Chemin vers le dossier CSV
    csv_dir = Path(__file__).resolve().parent.parent / "CSV"

    validate_csv_files(csv_dir)
