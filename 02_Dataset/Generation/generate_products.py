import random
from itertools import product

import pandas as pd

from datetime import date
from decimal import Decimal

from config import TABLE_SIZES

# ==========================================
# CATALOGUE DES PRODUITS
# ==========================================

PRODUCT_CATALOG = {
    1: {
        "names": [
            "Samsung Galaxy S24",
            "Apple iPhone 15",
            "Google Pixel 9",
            "Samsung Galaxy A55",
            "Xiaomi Redmi Note 13",
            "OnePlus 12"
        ],
        "cost_range": (100, 900)
    },

    2: {
        "names": [
            "HP Pavilion Laptop",
            "Dell Inspiron 15",
            "Lenovo ThinkPad",
            "Apple MacBook Air",
            "Asus VivoBook",
            "Acer Aspire 5"
        ],
        "cost_range": (250, 1500)
    },

    3: {
        "names": [
            "Samsung QLED TV",
            "LG OLED Smart TV",
            "Sony Bravia 4K",
            "TCL Smart TV",
            "Hisense UHD TV"
        ],
        "cost_range": (150, 1200)
    },

    4: {
        "names": [
            "Sony WH-1000XM5",
            "JBL Bluetooth Speaker",
            "Bose Soundbar",
            "Apple AirPods Pro",
            "Sennheiser HD 450BT"
        ],
        "cost_range": (15, 400)
    },

    5: {
        "names": [
            "Nike Sports T-Shirt",
            "Levi's Denim Jeans",
            "Adidas Hoodie",
            "Zara Casual Jacket",
            "Puma Training Shirt"
        ],
        "cost_range": (5, 80)
    },

    6: {
        "names": [
            "Nike Air Max",
            "Adidas Ultraboost",
            "Puma Running Shoes",
            "New Balance 574",
            "Converse Chuck Taylor"
        ],
        "cost_range": (15, 100)
    },

    7: {
        "names": [
            "Leather Backpack",
            "Casio Digital Watch",
            "Ray-Ban Sunglasses",
            "Travel Wallet",
            "Wireless Phone Charger"
        ],
        "cost_range": (3, 100)
    },

    8: {
        "names": [
            "Modern Fabric Sofa",
            "Ergonomic Office Chair",
            "Wooden Dining Table",
            "Queen Size Bed",
            "Modern Bookshelf"
        ],
        "cost_range": (50, 800)
    },

    9: {
        "names": [
            "Philips Air Fryer",
            "Bosch Blender",
            "Samsung Microwave",
            "DeLonghi Coffee Machine",
            "KitchenAid Stand Mixer"
        ],
        "cost_range": (15, 300)
    },

    10: {
        "names": [
            "Decorative Wall Clock",
            "Modern Table Lamp",
            "Decorative Mirror",
            "Ceramic Flower Vase",
            "LED Ceiling Light"
        ],
        "cost_range": (5, 150)
    },

    11: {
        "names": [
            "L'Oreal Foundation",
            "Maybelline Mascara",
            "MAC Lipstick",
            "Fenty Beauty Highlighter",
            "NYX Concealer"
        ],
        "cost_range": (2, 50)
    },

    12: {
        "names": [
            "CeraVe Moisturizing Cream",
            "Nivea Face Cream",
            "The Ordinary Serum",
            "La Roche-Posay Cleanser",
            "Neutrogena Hydro Boost"
        ],
        "cost_range": (3, 60)
    },

    13: {
        "names": [
            "Adjustable Dumbbell Set",
            "Professional Football",
            "Treadmill Machine",
            "Mountain Bike",
            "Boxing Gloves"
        ],
        "cost_range": (10, 500)
    },

    14: {
        "names": [
            "Premium Yoga Mat",
            "Resistance Bands Set",
            "Jump Rope",
            "Fitness Tracker",
            "Foam Roller"
        ],
        "cost_range": (2, 80)
    },

    15: {
        "names": [
            "Python Programming Book",
            "Business Management Book",
            "Data Science Handbook",
            "Financial Analysis Guide",
            "Fiction Novel"
        ],
        "cost_range": (2, 30)
    }
}



# ==========================================
# VARIANTES DES PRODUITS
# ==========================================

PRODUCT_VARIANTS = {
    1: ["128GB Black", "256GB Blue", "128GB Silver", "512GB Black"],
    2: ["8GB RAM 256GB SSD", "16GB RAM 512GB SSD", "16GB RAM 1TB SSD"],
    3: ["43 Inch 4K", "50 Inch 4K", "55 Inch 4K", "65 Inch 4K"],
    4: ["Wireless", "Bluetooth", "Noise Cancelling", "Black Edition"],
    5: ["Small", "Medium", "Large", "XL"],
    6: ["Size 40", "Size 41", "Size 42", "Size 43", "Size 44"],
    7: ["Black Edition", "Brown Edition", "Silver Edition", "Premium Edition"],
    8: ["Small", "Medium", "Large", "Premium Edition"],
    9: ["Compact", "Standard", "Digital Edition", "Premium Edition"],
    10: ["Black Edition", "White Edition", "Gold Edition", "Modern Edition"],
    11: ["Light", "Medium", "Dark", "Natural"],
    12: ["50ml", "100ml", "150ml", "200ml"],
    13: ["Standard", "Professional", "Premium", "Advanced"],
    14: ["Small", "Medium", "Large", "Professional"],
    15: ["Paperback", "Hardcover", "Illustrated Edition", "Revised Edition"]
}


# ==========================================
# CARACTÉRISTIQUES SUPPLÉMENTAIRES
# ==========================================

PRODUCT_ATTRIBUTES = {
    1: {  # Smartphones
        "colors": ["Black", "Blue", "Silver", "White", "Green"],
        "editions": ["Dual SIM", "Global Version", "5G Version"]
    },
    2: {  # Computers
        "processors": ["Intel Core i5", "Intel Core i7", "AMD Ryzen 5", "AMD Ryzen 7"],
        "colors": ["Silver", "Black", "Grey"]
    },
    3: {  # Televisions
        "technologies": ["LED", "QLED", "OLED", "Crystal UHD"],
        "sizes": ["43 Inch", "50 Inch", "55 Inch", "65 Inch", "75 Inch"]
    },
    4: {  # Audio Equipment
        "colors": ["Black", "White", "Silver", "Blue"],
        "editions": ["Standard", "Premium", "Wireless"]
    },
    5: {  # Clothing
        "colors": ["Black", "White", "Blue", "Grey", "Red", "Green"],
        "materials": ["Cotton", "Polyester", "Cotton Blend"]
    },
    6: {  # Shoes
        "colors": ["Black", "White", "Blue", "Grey", "Red"],
        "materials": ["Leather", "Mesh", "Synthetic"]
    },
    7: {  # Accessories
        "colors": ["Black", "Brown", "Silver", "Gold", "Blue"],
        "materials": ["Leather", "Metal", "Plastic"]
    },
    8: {  # Home Furniture
        "materials": ["Wood", "Metal", "Fabric", "Leather"],
        "colors": ["Black", "White", "Brown", "Grey"]
    },
    9: {  # Kitchen Appliances
        "colors": ["Black", "White", "Silver", "Stainless Steel"],
        "editions": ["Standard", "Digital", "Premium"]
    },
    10: {  # Home Decoration
        "materials": ["Wood", "Ceramic", "Glass", "Metal"],
        "colors": ["Black", "White", "Gold", "Silver"]
    },
    11: {  # Beauty Products
        "shades": ["Light", "Medium", "Dark", "Natural", "Warm"],
        "sizes": ["30ml", "50ml", "100ml"]
    },
    12: {  # Skincare
        "sizes": ["30ml", "50ml", "100ml", "200ml"],
        "formulations": ["Hydrating", "Sensitive Skin", "Daily Care"]
    },
   13: {  # Sports Equipment
        "levels": [
            "Beginner",
            "Intermediate",
            "Professional",
            "Advanced"
        ],
        "editions": [
            "Standard",
            "Advanced",
            "Premium",
            "Competition",
            "Training"
        ]
    },
    14: {  # Fitness Accessories
        "colors": ["Black", "Blue", "Pink", "Grey", "Green"],
        "levels": ["Beginner", "Professional", "Premium"]
    },
    15: {  # Books
        "editions": [
            "Paperback",
            "Hardcover",
            "Revised Edition",
            "Illustrated Edition",
            "Student Edition"
        ],
        "languages": [
            "English",
            "French",
            "Bilingual"
        ]
    }
}


def generate_unique_product_names(category_id, quantity=200):
    """
    Génère des noms de produits uniques à partir de toutes
    les combinaisons possibles d'une catégorie.
    """

    category = PRODUCT_CATALOG[category_id]

    base_names = category["names"]
    variants = PRODUCT_VARIANTS[category_id]
    attributes = PRODUCT_ATTRIBUTES[category_id]

    # Récupérer les différentes caractéristiques
    attribute_values = list(attributes.values())

    # Construire toutes les combinaisons possibles
    all_combinations = product(
        base_names,
        variants,
        *attribute_values
    )

    # Construire les noms et éliminer les doublons
    unique_names = {
        " ".join(combination)
        for combination in all_combinations
    }

    # Vérifier le nombre de combinaisons disponibles
    if len(unique_names) < quantity:
        raise ValueError(
            f"Catégorie {category_id} : "
            f"{len(unique_names)} noms uniques disponibles, "
            f"mais {quantity} demandés."
        )

    # Mélanger les noms pour varier la sélection
    selected_names = list(unique_names)
    random.shuffle(selected_names)

    return selected_names[:quantity]


def generate_products(df_categories, df_suppliers):
    """Générer les produits et leurs caractéristiques."""

    target_size = TABLE_SIZES["Products"]
    target_per_category = target_size // len(df_categories)

    # Vérifier que la répartition est uniforme
    if target_size % len(df_categories) != 0:
        raise ValueError(
            "Le nombre de produits ne permet pas "
            "une répartition uniforme entre les catégories."
        )

    # Vérifier la présence des colonnes nécessaires
    if "CategoryID" not in df_categories.columns:
        raise ValueError("La colonne CategoryID est absente.")

    if "SupplierID" not in df_suppliers.columns:
        raise ValueError("La colonne SupplierID est absente.")

    # Récupérer les identifiants existants
    category_ids = df_categories["CategoryID"].tolist()
    supplier_ids = df_suppliers["SupplierID"].tolist()

    # Vérifier que les référentiels ne sont pas vides
    if not category_ids:
        raise ValueError("Aucune catégorie disponible.")

    if not supplier_ids:
        raise ValueError("Aucun fournisseur disponible.")

    products_data = []

    # Parcourir chaque catégorie
    for category_id in category_ids:

        category = PRODUCT_CATALOG.get(category_id)

        # Vérifier que la catégorie possède un catalogue
        if category is None:
            raise ValueError(
                f"Aucun catalogue défini pour la catégorie {category_id}."
            )

        # Générer 200 noms uniques pour cette catégorie
        product_names = generate_unique_product_names(
            category_id,
            target_per_category
        )

        # Récupérer la fourchette du coût d'achat
        min_cost, max_cost = category["cost_range"]

        # Générer les produits
        for product_name in product_names:

            # Générer le coût d'achat
            unit_cost = round(
                random.uniform(min_cost, max_cost),
                2
            )

            # Générer une marge commerciale entre 10 % et 60 %
            margin_rate = random.uniform(0.10, 0.60)

            # Calculer le prix de vente à partir du coût
            unit_price = round(
                unit_cost * (1 + margin_rate),
                2
            )

            # Générer les caractéristiques du produit
            products_data.append({
                "ProductName": product_name,
                "CategoryID": category_id,
                "SupplierID": random.choice(supplier_ids),
                "UnitCost": unit_cost,
                "UnitPrice": unit_price,
                "LaunchDate": date(
                    random.randint(2021, 2026),
                    random.randint(1, 12),
                    1
                ),
                #"IsActive": random.random() < 0.90,
                "IsActive": int(random.random() < 0.90), # remplace la ligne d'en haut
                "StockQuantity": random.randint(0, 1000),
                "ReorderLevel": random.randint(10, 150)
            })


    # Créer le DataFrame des produits
    df_products = pd.DataFrame(products_data)

    # Générer les identifiants ProductID
    df_products.insert(
        0,
        "ProductID",
        range(1, len(df_products) + 1)
    )

    # Réorganiser les colonnes selon la structure SQL Server
    expected_columns = [
        "ProductID",
        "ProductName",
        "CategoryID",
        "SupplierID",
        "UnitCost",
        "UnitPrice",
        "LaunchDate",
        "IsActive",
        "StockQuantity",
        "ReorderLevel"
    ]

    df_products = df_products[expected_columns]


    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le nombre de produits générés
    if len(df_products) != target_size:
        raise ValueError(
            f"Nombre de produits incorrect : "
            f"{len(df_products)} au lieu de {target_size}."
        )

    # Vérifier les colonnes attendues
    if df_products.columns.tolist() != expected_columns:
        raise ValueError(
            "Les colonnes générées ne correspondent pas à la structure attendue."
        )

    # Vérifier les valeurs obligatoires
    if df_products.isnull().any().any():
        raise ValueError("Des valeurs NULL ont été détectées.")

    # Vérifier l'unicité des ProductID
    if df_products["ProductID"].duplicated().any():
        raise ValueError("Des ProductID en double ont été détectés.")

    # Vérifier l'unicité des noms de produits
    if df_products["ProductName"].duplicated().any():
        raise ValueError("Des noms de produits en double ont été détectés.")

    # Vérifier les longueurs maximales
    if df_products["ProductName"].str.len().gt(150).any():
        raise ValueError(
            "Un nom de produit dépasse 150 caractères."
        )


    # Vérifier les clés étrangères CategoryID
    valid_category_ids = set(df_categories["CategoryID"])

    if not df_products["CategoryID"].isin(valid_category_ids).all():
        raise ValueError(
            "Certains CategoryID ne correspondent à aucune catégorie existante."
        )

    # Vérifier les clés étrangères SupplierID
    valid_supplier_ids = set(df_suppliers["SupplierID"])

    if not df_products["SupplierID"].isin(valid_supplier_ids).all():
        raise ValueError(
            "Certains SupplierID ne correspondent à aucun fournisseur existant."
        )

    # Vérifier la répartition des produits par catégorie
    products_per_category = df_products["CategoryID"].value_counts()

    if not products_per_category.eq(target_per_category).all():
        raise ValueError(
            "La répartition des produits entre les catégories est incorrecte."
        )

    # Vérifier les coûts d'achat
    if not df_products["UnitCost"].ge(0).all():
        raise ValueError("Un coût d'achat négatif a été détecté.")

    # Vérifier les prix de vente
    if not df_products["UnitPrice"].ge(0).all():
        raise ValueError("Un prix de vente négatif a été détecté.")

    # Vérifier que le prix de vente couvre le coût d'achat
    if not df_products["UnitPrice"].ge(df_products["UnitCost"]).all():
        raise ValueError(
            "Un prix de vente est inférieur au coût d'achat."
        )

    # Vérifier les quantités en stock
    if not df_products["StockQuantity"].ge(0).all():
        raise ValueError("Une quantité en stock négative a été détectée.")

    # Vérifier les seuils de réapprovisionnement
    if not df_products["ReorderLevel"].ge(0).all():
        raise ValueError(
            "Un seuil de réapprovisionnement négatif a été détecté."
        )

    # Vérifier les types de données
    # if not df_products["IsActive"].isin([True, False]).all():
        #raise ValueError("Des valeurs IsActive invalides ont été détectées.")
    
    # Vérifier les valeurs de la colonne IsActive (remplace le bloc d'en haut)
    if not df_products["IsActive"].isin([0, 1]).all():
        raise ValueError(
            "La colonne IsActive contient des valeurs autres que 0 et 1."
        )

        # Vérifier les types de données
    if not df_products["IsActive"].isin([True, False]).all():
        raise ValueError("Des valeurs IsActive invalides ont été détectées.")

    # ==========================================
    # CONTRÔLES COMPLÉMENTAIRES
    # ==========================================

    # Vérifier la précision des coûts et des prix
    for column in ["UnitCost", "UnitPrice"]:

        for value in df_products[column]:

            decimal_value = Decimal(str(value))

            if decimal_value != decimal_value.quantize(Decimal("0.01")):
                raise ValueError(
                    f"La colonne {column} contient une valeur "
                    "avec plus de deux décimales."
                )

    # Vérifier la cohérence des dates de lancement
    if not df_products["LaunchDate"].between(
        date(2021, 1, 1),
        date(2026, 12, 31)
    ).all():
        raise ValueError(
            "Une date de lancement est en dehors de la période autorisée."
        )

    # Vérifier les identifiants ProductID
    expected_ids = list(range(1, target_size + 1))

    if df_products["ProductID"].tolist() != expected_ids:
        raise ValueError(
            "Les ProductID ne respectent pas la séquence attendue."
        )

    # Retourner le DataFrame final
    return df_products




if __name__ == "__main__":

    print("=" * 60)
    print("TEST DE GÉNÉRATION DES NOMS DE PRODUITS")
    print("=" * 60)

    total_products = 0

    for category_id in PRODUCT_CATALOG:

        names = generate_unique_product_names(category_id, 200)

        print(
            f"Catégorie {category_id} : "
            f"{len(names)} produits uniques"
        )

        total_products += len(names)

    print("-" * 60)
    print(f"TOTAL : {total_products} produits uniques")