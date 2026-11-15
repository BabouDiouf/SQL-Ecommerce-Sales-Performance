
from generate_dimensions import (
    generate_categories,
    generate_suppliers,
    generate_cities,
    generate_customers,
    generate_warehouses,
    generate_employees,
    generate_promotions
)

from generate_transactions import (
    generate_orders,
    generate_order_details,
    generate_payments,
    generate_shipments,
    generate_returns
)

from generate_products import generate_products
from generate_inventory import (
    generate_inventory,
    generate_stock_movements
)

from generate_calendar import generate_dim_date
from export_csv import export_dataframes_to_csv

from datetime import date
import pandas as pd
import random
from config import TABLE_SIZES


from pathlib import Path
from decimal import Decimal, ROUND_HALF_UP



if __name__ == "__main__":

    # Générer les villes
    df_cities = generate_cities()
    
    # Générer les catégories
    df_categories = generate_categories()

    # Générer les fournisseurs
    df_suppliers = generate_suppliers()

    # Générer les produits
    df_products = generate_products(
        df_categories,
        df_suppliers
    )
    
    # Générer les entrepôts
    df_warehouses = generate_warehouses(df_cities)
    
    # Générer les stocks
    df_inventory = generate_inventory(
        df_products,
        df_warehouses
    )
    
    # Générer les mouvements de stock
    df_stock_movements = generate_stock_movements(
        df_products,
        df_warehouses
    )

    # Générer les clients
    df_customers = generate_customers(df_cities)

    # Générer les employés
    df_employees = generate_employees()

    # Générer les promotions
    df_promotions = generate_promotions()

    # Générer les commandes
    df_orders = generate_orders(
        df_customers,
        df_employees,
        df_cities,
        df_promotions
    )

    # Générer les lignes détaillées des commandes
    df_order_details = generate_order_details(
        df_orders,
        df_products
    )

   # Générer les paiements
    df_payments = generate_payments(
        df_orders,
        df_order_details
    )


    # Générer les expéditions
    df_shipments = generate_shipments(df_orders)


    # Générer les retours
    df_returns = generate_returns(
        df_orders,
        df_order_details
    )

    # Générer la dimension calendrier
    df_dim_date = generate_dim_date()


    # Regrouper les DataFrames à exporter
    dataframes = {
        "Cities": df_cities,
        "Customers": df_customers,
        "Categories": df_categories,
        "Suppliers": df_suppliers,
        "Products": df_products,
        "Employees": df_employees,
        "Promotions": df_promotions,
        "Warehouses": df_warehouses,
        "Orders": df_orders,
        "OrderDetails": df_order_details,
        "Payments": df_payments,
        "Shipments": df_shipments,
        "Returns": df_returns,
        "Inventory": df_inventory,
        "StockMovements": df_stock_movements,
        "DimDate": df_dim_date
    }

    # Exporter les fichiers CSV
    output_dir = Path(__file__).resolve().parent.parent / "CSV"

    export_dataframes_to_csv(dataframes, output_dir)
