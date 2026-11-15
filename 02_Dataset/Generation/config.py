
from pathlib import Path

# ==========================================
# CHEMINS DU PROJET
# ==========================================

# Dossier principal de génération
BASE_DIR = Path(__file__).resolve().parent

# Dossier de stockage des fichiers CSV
CSV_DIR = BASE_DIR.parent / "CSV"

# Créer le dossier CSV s'il n'existe pas
CSV_DIR.mkdir(parents=True, exist_ok=True)


# ==========================================
# PARAMÈTRES GÉNÉRAUX
# ==========================================

# Période couverte par le dataset
START_DATE = "2021-01-01"
END_DATE = "2026-12-31"

# Graine aléatoire pour obtenir des résultats reproductibles
RANDOM_SEED = 42

# Devise utilisée dans les données commerciales
CURRENCY = "FCFA"


# ==========================================
# VOLUMES CIBLES
# ==========================================

TABLE_SIZES = {
    "Cities": 100,
    "Customers": 15_000,
    "Categories": 15,
    "Suppliers": 200,
    "Products": 3_000,
    "Employees": 100,
    "Promotions": 30,
    "Warehouses": 20,
    "Orders": 60_000,
    "OrderDetails": 150_000,
    "Payments": 65_000,
    "Shipments": 60_000,
    "Returns": 8_000,
    "Inventory": 5_000,
    "StockMovements": 30_000,
    "DimDate": 2_191,
}
