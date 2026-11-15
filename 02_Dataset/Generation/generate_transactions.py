import random
import pandas as pd

from faker import Faker
from datetime import date, datetime, time, timedelta

from config import TABLE_SIZES, RANDOM_SEED
from decimal import Decimal, ROUND_HALF_UP


# Initialiser Faker
fake = Faker("fr_FR")
fake.seed_instance(RANDOM_SEED)


def generate_orders(
    df_customers,
    df_employees,
    df_cities,
    df_promotions
    ):
    """Générer les commandes du dataset."""

    target_size = TABLE_SIZES["Orders"]

    # Vérifier les DataFrames nécessaires
    required_dataframes = {
        "Customers": (df_customers, ["CustomerID", "RegistrationDate"]),
        "Employees": (df_employees, ["EmployeeID", "HireDate"]),
        "Cities": (df_cities, ["CityID"]),
        "Promotions": (df_promotions, ["PromotionID"])
    }

    for table_name, (df, required_columns) in required_dataframes.items():

        if df.empty:
            raise ValueError(
                f"La table {table_name} est vide."
            )

        missing_columns = [
            column for column in required_columns
            if column not in df.columns
        ]

        if missing_columns:
            raise ValueError(
                f"Colonnes manquantes dans {table_name} : {missing_columns}"
            )

    # Préparer les données de référence
    customer_records = df_customers[
        ["CustomerID", "RegistrationDate"]
    ].to_dict("records")

    employee_records = df_employees[
        ["EmployeeID", "HireDate"]
    ].to_dict("records")

    city_ids = df_cities["CityID"].tolist()
    promotion_ids = df_promotions["PromotionID"].tolist()

    if not customer_records:
        raise ValueError("Aucun client disponible.")

    if not employee_records:
        raise ValueError("Aucun employé disponible.")
    
    if not city_ids:
        raise ValueError("Aucune ville disponible.")

    # Définir la période de génération
    order_start = date(2021, 1, 1)
    order_end = date(2026, 12, 31)

    # Définir les statuts et leurs proportions
    order_statuses = [
        "Delivered",
        "Shipped",
        "Processing",
        "Pending",
        "Cancelled",
        "Returned"
    ]

    status_weights = [
        55,
        15,
        10,
        8,
        7,
        5
    ]

    # Définir la proportion de commandes avec promotion
    promotion_probability = 0.30

    # Préparer la liste des commandes
    orders_data = []

    # Générer les commandes
    for order_id in range(1, target_size + 1):

        # Sélectionner un client
        customer = random.choice(customer_records)

        customer_id = customer["CustomerID"]
        registration_date = pd.to_datetime(
            customer["RegistrationDate"]
        ).date()

        # Sélectionner un employé
        employee = random.choice(employee_records)
        
        employee_id = employee["EmployeeID"]
        
        hire_date = pd.to_datetime(
            employee["HireDate"]
        ).date()

        # Déterminer la date minimale de commande
        min_order_date = max(   
            registration_date,
            hire_date,
            order_start
        )

        # Générer une date de commande
        order_date = fake.date_time_between(
            start_date=datetime.combine(min_order_date, time.min),
            end_date=datetime.combine(order_end, time.max)
        )

        
        # Sélectionner une ville de livraison
        shipping_city_id = random.choice(city_ids)

        # Sélectionner le statut de la commande
        order_status = random.choices(
            order_statuses,
            weights=status_weights,
            k=1
        )[0]

        # Attribuer éventuellement une promotion
        promotion_id = None

        if random.random() < promotion_probability:
            promotion_id = random.choice(promotion_ids)

        # Ajouter la commande
        orders_data.append({
            "OrderID": order_id,
            "CustomerID": customer_id,
            "EmployeeID": employee_id,
            "OrderDate": order_date,
            "OrderStatus": order_status,
            "ShippingCityID": shipping_city_id,
            "PromotionID": promotion_id
        })

    # Créer le DataFrame
    df_orders = pd.DataFrame(orders_data)

    # Convertir PromotionID en entier nullable pour conserver les valeurs NULL
    df_orders["PromotionID"] = df_orders["PromotionID"].astype("Int64")

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df_orders) != target_size:
        raise ValueError("Le nombre de commandes générées est incorrect.")

    # Vérifier les colonnes attendues
    expected_columns = [
        "OrderID",
        "CustomerID",
        "EmployeeID",
        "OrderDate",
        "OrderStatus",
        "ShippingCityID",
        "PromotionID"
    ]

    if df_orders.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier le type entier nullable de PromotionID
    if str(df_orders["PromotionID"].dtype) != "Int64":
        raise ValueError(
            "La colonne PromotionID doit utiliser le type entier nullable Int64."
        )

    # Vérifier les champs obligatoires
    required_columns = [
        "OrderID",
        "CustomerID",
        "EmployeeID",
        "OrderDate",
        "OrderStatus",
        "ShippingCityID"
    ]

    if df_orders[required_columns].isnull().any().any():
        raise ValueError("Des valeurs obligatoires sont manquantes.")

    # Vérifier l'unicité des identifiants
    if df_orders["OrderID"].duplicated().any():
        raise ValueError("Des OrderID en double ont été détectés.")

    # Vérifier la séquence des OrderID
    expected_ids = list(range(1, target_size + 1))

    if df_orders["OrderID"].tolist() != expected_ids:
        raise ValueError("Les OrderID ne respectent pas la séquence attendue.")

    # Vérifier les statuts autorisés
    valid_statuses = [
        "Pending",
        "Processing",
        "Shipped",
        "Delivered",
        "Cancelled",
        "Returned"
    ]

    if not df_orders["OrderStatus"].isin(valid_statuses).all():
        raise ValueError("Un statut de commande invalide a été détecté.")

    # Vérifier les clés étrangères
    if not df_orders["CustomerID"].isin(df_customers["CustomerID"]).all():
        raise ValueError("Un CustomerID invalide a été détecté.")

    if not df_orders["EmployeeID"].isin(df_employees["EmployeeID"]).all():
        raise ValueError("Un EmployeeID invalide a été détecté.")

    if not df_orders["ShippingCityID"].isin(df_cities["CityID"]).all():
        raise ValueError("Un ShippingCityID invalide a été détecté.")

    valid_promotion_ids = set(df_promotions["PromotionID"])

    invalid_promotions = (
        df_orders["PromotionID"].notna()
        & ~df_orders["PromotionID"].isin(valid_promotion_ids)
    )

    if invalid_promotions.any():
        raise ValueError("Un PromotionID invalide a été détecté.")

    # Vérifier la période des commandes
    if not df_orders["OrderDate"].between(
        datetime.combine(order_start, time.min),
        datetime.combine(order_end, time.max)
    ).all():
        raise ValueError("Une date de commande est hors période.")

    # Vérifier la cohérence entre inscription et commande
    registration_dates = df_customers.set_index(
        "CustomerID"
    )["RegistrationDate"]

    customer_registration_dates = pd.to_datetime(
        df_orders["CustomerID"].map(registration_dates)
    )

    order_dates = pd.to_datetime(df_orders["OrderDate"])

    if (order_dates.dt.date < customer_registration_dates.dt.date).any():
        raise ValueError(
            "Une commande précède la date d'inscription du client."
        )

    # Vérifier la cohérence entre embauche et commande
    employee_hire_dates = df_employees.set_index(
        "EmployeeID"
    )["HireDate"]

    assigned_hire_dates = pd.to_datetime(
        df_orders["EmployeeID"].map(employee_hire_dates)
    )

    if (order_dates.dt.date < assigned_hire_dates.dt.date).any():
        raise ValueError(
            "Une commande précède la date d'embauche de l'employé."
        )

    # Vérifier la proportion de promotions
    promotion_rate = df_orders["PromotionID"].notna().mean()

    if not 0.28 <= promotion_rate <= 0.32:
        raise ValueError("La proportion de commandes avec promotion est incorrecte.")

    return df_orders



def generate_order_details(df_orders, df_products):
    """Générer les lignes détaillées des commandes."""

    target_size = TABLE_SIZES["OrderDetails"]

    # Vérifier les DataFrames nécessaires
    required_dataframes = {
        "Orders": (df_orders, ["OrderID"]),
        "Products": (df_products, ["ProductID", "UnitPrice"])
    }

    for table_name, (df, required_columns) in required_dataframes.items():

        if df.empty:
            raise ValueError(
                f"La table {table_name} est vide."
            )

        missing_columns = [
            column for column in required_columns
            if column not in df.columns
        ]

        if missing_columns:
            raise ValueError(
                f"Colonnes manquantes dans {table_name} : {missing_columns}"
            )


    # Préparer les données de référence
    order_ids = df_orders["OrderID"].tolist()

    product_records = df_products[
        ["ProductID", "UnitPrice"]
    ].to_dict("records")

    if not order_ids:
        raise ValueError("Aucune commande disponible.")

    if not product_records:
        raise ValueError("Aucun produit disponible.")
    

    # Définir la quantité minimale et maximale
    min_quantity = 1
    max_quantity = 10

    # Définir la probabilité d'une remise
    discount_probability = 0.30

    # Définir les taux de remise possibles
    discount_rates = [5, 10, 15, 20, 25, 30]

    # Préparer la liste des lignes de commande
    order_details_data = []

    # Définir le nombre de produits par commande
    products_per_order = {
        order_id: 2 for order_id in order_ids
    }

    # Sélectionner les commandes qui recevront un troisième produit
    orders_with_extra_product = random.sample(
        order_ids,
        target_size - (len(order_ids) * 2)
    )

    for order_id in orders_with_extra_product:
        products_per_order[order_id] += 1

    # Générer les lignes de commande
    order_detail_id = 1

    for order_id in order_ids:

        # Déterminer le nombre de produits pour cette commande
        number_of_products = products_per_order[order_id]

        # Sélectionner des produits différents
        selected_products = random.sample(
            product_records,
            number_of_products
        )

        for product in selected_products:

            product_id = product["ProductID"]
            unit_price = product["UnitPrice"]

            # Générer la quantité
            quantity = random.randint(
                min_quantity,
                max_quantity
            )

            # Attribuer éventuellement une remise
            discount = 0

            if random.random() < discount_probability:
                discount = random.choice(discount_rates)

            # Ajouter la ligne de commande
            order_details_data.append({
                "OrderDetailID": order_detail_id,
                "OrderID": order_id,
                "ProductID": product_id,
                "Quantity": quantity,
                "UnitPrice": unit_price,
                "Discount": discount
            })

            order_detail_id += 1

    # Créer le DataFrame
    df_order_details = pd.DataFrame(order_details_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df_order_details) != target_size:
        raise ValueError(
            "Le nombre de lignes de commande générées est incorrect."
        )

    # Vérifier les colonnes attendues
    expected_columns = [
        "OrderDetailID",
        "OrderID",
        "ProductID",
        "Quantity",
        "UnitPrice",
        "Discount"
    ]

    if df_order_details.columns.tolist() != expected_columns:
        raise ValueError(
            "Les colonnes générées sont incorrectes."
        )

    # Vérifier les champs obligatoires
    if df_order_details.isnull().any().any():
        raise ValueError(
            "Des valeurs manquantes ont été détectées."
        )

    # Vérifier l'unicité des identifiants
    if df_order_details["OrderDetailID"].duplicated().any():
        raise ValueError(
            "Des OrderDetailID en double ont été détectés."
        )

    # Vérifier la séquence des identifiants
    expected_ids = list(range(1, target_size + 1))

    if df_order_details["OrderDetailID"].tolist() != expected_ids:
        raise ValueError(
            "Les OrderDetailID ne respectent pas la séquence attendue."
        )

    
    # Vérifier les clés étrangères
    if not df_order_details["OrderID"].isin(
        df_orders["OrderID"]
    ).all():
        raise ValueError(
            "Un OrderID invalide a été détecté."
        )

    if not df_order_details["ProductID"].isin(
        df_products["ProductID"]
    ).all():
        raise ValueError(
            "Un ProductID invalide a été détecté."
        )

    # Vérifier les quantités
    if (df_order_details["Quantity"] <= 0).any():
        raise ValueError(
            "Une quantité inférieure ou égale à zéro a été détectée."
        )

    # Vérifier les prix unitaires
    if (df_order_details["UnitPrice"] < 0).any():
        raise ValueError(
            "Un prix unitaire négatif a été détecté."
        )

    # Vérifier les remises
    if not df_order_details["Discount"].between(0, 100).all():
        raise ValueError(
            "Un taux de remise invalide a été détecté."
        )

    # Vérifier qu'un produit apparaît une seule fois par commande
    duplicate_products = df_order_details.duplicated(
        subset=["OrderID", "ProductID"]
    )

    if duplicate_products.any():
        raise ValueError(
            "Un produit apparaît plusieurs fois dans une même commande."
        )

    # Vérifier le nombre de produits par commande
    products_count = df_order_details.groupby("OrderID")[
        "ProductID"
    ].nunique()

    if not products_count.between(1, 5).all():
        raise ValueError(
            "Une commande contient un nombre de produits invalide."
        )

    # Vérifier que toutes les commandes possèdent des lignes de détail
    if set(products_count.index) != set(order_ids):
        raise ValueError(
            "Certaines commandes ne possèdent aucune ligne de détail."
        )

    # Vérifier la cohérence des prix unitaires
    product_prices = df_products.set_index(
        "ProductID"
    )["UnitPrice"]

    expected_prices = df_order_details["ProductID"].map(
        product_prices
    )

    if not df_order_details["UnitPrice"].equals(
        expected_prices.rename("UnitPrice")
    ):
        raise ValueError(
            "Un prix unitaire ne correspond pas au prix du produit."
        )

    return df_order_details





def generate_payments(df_orders, df_order_details):
    """Générer les paiements associés aux commandes."""

    target_size = TABLE_SIZES["Payments"]

    # Vérifier les DataFrames nécessaires
    required_dataframes = {
        "Orders": (df_orders, ["OrderID", "OrderDate"]),
        "OrderDetails": (
            df_order_details,
            ["OrderID", "Quantity", "UnitPrice", "Discount"]
        )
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

    order_ids = df_orders["OrderID"].tolist()

    if not order_ids:
        raise ValueError("Aucune commande disponible.")

    # Vérifier le nombre de paiements à générer
    extra_payments = target_size - len(order_ids)

    if extra_payments < 0 or extra_payments > len(order_ids):
        raise ValueError(
            "Le nombre de paiements ne permet pas "
            "d'attribuer un ou deux paiements par commande."
        )

    # Calculer le montant net de chaque commande
    df_details = df_order_details.copy()

    df_details["LineAmount"] = (
        df_details["Quantity"]
        * df_details["UnitPrice"]
        * (1 - df_details["Discount"] / 100)
    )

    order_totals = (
        df_details.groupby("OrderID")["LineAmount"]
        .sum()
        .round(2)
    )

    # Sélectionner les commandes avec deux paiements
    orders_with_two_payments = set(
        random.sample(order_ids, extra_payments)
    )

    # Moyens de paiement possibles
    payment_methods = [
        "Card",
        "Cash",
        "BankTransfer",
        "MobileMoney"
    ]

    # Statuts possibles
    payment_statuses = [
        "Completed",
        "Pending",
        "Failed",
        "Refunded",
        "PartiallyRefunded"
    ]

    status_weights = [80, 7, 5, 5, 3]

    # Récupérer les dates de commande
    order_dates = (
        df_orders.set_index("OrderID")["OrderDate"].to_dict()
    )

    payments_data = []
    payment_id = 1

    for order_id in order_ids:

        total_amount = round(
            float(order_totals.loc[order_id]), 2
        )

        if total_amount <= 0:
            raise ValueError(
                f"Le montant de la commande {order_id} est invalide."
            )

        # Déterminer le nombre de paiements
        number_of_payments = (
            2 if order_id in orders_with_two_payments else 1
        )

        # Répartir le montant entre les paiements
        if number_of_payments == 1:

            amounts = [total_amount]

        else:

            first_amount = round(
                total_amount * random.uniform(0.30, 0.70),
                2
            )

            second_amount = round(
                total_amount - first_amount,
                2
            )

            amounts = [first_amount, second_amount]

        # Choisir un seul statut pour toute la commande
        payment_status = random.choices(
            payment_statuses,
            weights=status_weights,
            k=1
        )[0]

        order_date = pd.to_datetime(order_dates[order_id])

        # Générer les paiements
        for amount in amounts:

            payment_date = order_date + pd.Timedelta(
                days=random.randint(0, 15),
                hours=random.randint(0, 23),
                minutes=random.randint(0, 59)
            )

            payments_data.append({
                "PaymentID": payment_id,
                "OrderID": order_id,
                "PaymentDate": payment_date,
                "PaymentMethod": random.choice(payment_methods),
                "PaymentAmount": amount,
                "PaymentStatus": payment_status
            })

            payment_id += 1

    df_payments = pd.DataFrame(payments_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    if len(df_payments) != target_size:
        raise ValueError(
            "Le nombre de paiements générés est incorrect."
        )

    expected_columns = [
        "PaymentID",
        "OrderID",
        "PaymentDate",
        "PaymentMethod",
        "PaymentAmount",
        "PaymentStatus"
    ]

    if df_payments.columns.tolist() != expected_columns:
        raise ValueError(
            "Les colonnes générées sont incorrectes."
        )

    if df_payments.isnull().any().any():
        raise ValueError(
            "Des valeurs manquantes ont été détectées."
        )

    if df_payments["PaymentID"].duplicated().any():
        raise ValueError(
            "Des PaymentID en double ont été détectés."
        )

    if df_payments["PaymentID"].tolist() != list(
        range(1, target_size + 1)
    ):
        raise ValueError(
            "Les PaymentID ne respectent pas la séquence."
        )

    if not df_payments["OrderID"].isin(order_ids).all():
        raise ValueError(
            "Un OrderID invalide a été détecté."
        )

    if (df_payments["PaymentAmount"] <= 0).any():
        raise ValueError(
            "Un montant de paiement invalide a été détecté."
        )

    if not df_payments["PaymentStatus"].isin(
        payment_statuses
    ).all():
        raise ValueError(
            "Un statut de paiement invalide a été détecté."
        )

    if not df_payments["PaymentMethod"].isin(
        payment_methods
    ).all():
        raise ValueError(
            "Un moyen de paiement invalide a été détecté."
        )

    # Vérifier qu'une commande possède un ou deux paiements
    payments_per_order = df_payments.groupby("OrderID").size()

    if not payments_per_order.between(1, 2).all():
        raise ValueError(
            "Une commande possède un nombre de paiements invalide."
        )

    if set(payments_per_order.index) != set(order_ids):
        raise ValueError(
            "Certaines commandes ne possèdent aucun paiement."
        )

    # Vérifier que les paiements d'une commande
    # possèdent tous le même statut
    statuses_per_order = (
        df_payments.groupby("OrderID")["PaymentStatus"].nunique()
    )

    if (statuses_per_order > 1).any():
        raise ValueError(
            "Une commande possède plusieurs statuts de paiement."
        )

    # Vérifier que la somme des paiements correspond
    # au montant de chaque commande
    payment_totals = (
        df_payments.groupby("OrderID")["PaymentAmount"]
        .sum()
        .round(2)
    )

    if not payment_totals.equals(order_totals):
        raise ValueError(
            "La somme des paiements ne correspond pas "
            "au montant des commandes."
        )

    # Vérifier la cohérence des dates de paiement
    payment_dates = df_payments.merge(
        df_orders[["OrderID", "OrderDate"]],
        on="OrderID",
        how="left"
    )

    payment_dates["OrderDate"] = pd.to_datetime(
        payment_dates["OrderDate"]
    )

    if (
        payment_dates["PaymentDate"]
        < payment_dates["OrderDate"]
    ).any():
        raise ValueError(
            "Un paiement est antérieur à sa date de commande."
        )

    return df_payments




def generate_shipments(df_orders):
    """Générer les expéditions associées aux commandes."""

    target_size = TABLE_SIZES["Shipments"]

    # Vérifier le DataFrame nécessaire
    required_columns = ["OrderID", "OrderDate"]

    if df_orders.empty:
        raise ValueError("La table Orders est vide.")

    missing_columns = [
        column for column in required_columns
        if column not in df_orders.columns
    ]

    if missing_columns:
        raise ValueError(
            f"Colonnes manquantes dans Orders : {missing_columns}"
        )

    order_ids = df_orders["OrderID"].tolist()

    if len(order_ids) != target_size:
        raise ValueError(
            "Le nombre de commandes ne correspond pas "
            "au nombre d'expéditions attendu."
        )

    if df_orders["OrderID"].duplicated().any():
        raise ValueError("Des OrderID en double ont été détectés.")

    # Transporteurs fictifs
    carriers = [
        "DHL",
        "FedEx",
        "UPS",
        "Aramex",
        "Africa Global Logistics",
        "La Poste",
        "Senegal Express"
    ]

    # Statuts et proportions
    shipment_statuses = [
        "Preparing",
        "Shipped",
        "InTransit",
        "Delivered",
        "Delayed",
        "Cancelled"
    ]

    status_weights = [5, 10, 10, 65, 7, 3]

    # Préparer les expéditions
    shipments_data = []

    for shipment_id, row in enumerate(
        df_orders.itertuples(index=False),
        start=1
    ):

        order_id = row.OrderID
        order_date = pd.to_datetime(row.OrderDate).normalize()

        shipment_status = random.choices(
            shipment_statuses,
            weights=status_weights,
            k=1
        )[0]

        # Générer les dates selon le statut
        shipping_date = None
        delivery_date = None

        if shipment_status == "Preparing":
            pass

        elif shipment_status in ["Shipped", "InTransit", "Delayed"]:
            shipping_date = (
                order_date + pd.Timedelta(days=random.randint(1, 5))
            )

        elif shipment_status == "Delivered":
            shipping_date = (
                order_date + pd.Timedelta(days=random.randint(1, 5))
            )

            delivery_date = (
                shipping_date + pd.Timedelta(days=random.randint(1, 10))
            )

        elif shipment_status == "Cancelled":
            pass

        # Générer le coût d'expédition
        shipping_cost = round(
            random.uniform(500, 15000),
            2
        )

        shipments_data.append({
            "ShipmentID": shipment_id,
            "OrderID": order_id,
            "ShippingDate": shipping_date,
            "DeliveryDate": delivery_date,
            "Carrier": random.choice(carriers),
            "ShippingCost": shipping_cost,
            "ShipmentStatus": shipment_status
        })

    df_shipments = pd.DataFrame(shipments_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df_shipments) != target_size:
        raise ValueError(
            "Le nombre d'expéditions générées est incorrect."
        )

    # Vérifier les colonnes
    expected_columns = [
        "ShipmentID",
        "OrderID",
        "ShippingDate",
        "DeliveryDate",
        "Carrier",
        "ShippingCost",
        "ShipmentStatus"
    ]

    if df_shipments.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier l'unicité des identifiants
    if df_shipments["ShipmentID"].duplicated().any():
        raise ValueError("Des ShipmentID en double ont été détectés.")

    expected_ids = list(range(1, target_size + 1))

    if df_shipments["ShipmentID"].tolist() != expected_ids:
        raise ValueError(
            "Les ShipmentID ne respectent pas la séquence attendue."
        )

    # Vérifier les clés étrangères
    if not df_shipments["OrderID"].isin(order_ids).all():
        raise ValueError("Un OrderID invalide a été détecté.")

    # Vérifier l'unicité des expéditions par commande
    if df_shipments["OrderID"].duplicated().any():
        raise ValueError(
            "Une commande possède plusieurs expéditions."
        )

    # Vérifier les dates des commandes
    order_dates = pd.to_datetime(
        df_orders["OrderDate"],
        errors="coerce"
    )

    if order_dates.isna().any():
        raise ValueError(
            "Une date de commande est manquante ou invalide."
        )
    

    # Vérifier les coûts
    if df_shipments["ShippingCost"].isnull().any():
        raise ValueError("Un coût d'expédition est manquant.")

    if (df_shipments["ShippingCost"] < 500).any():
        raise ValueError("Un coût inférieur à 500 FCFA a été détecté.")

    if (df_shipments["ShippingCost"] > 15000).any():
        raise ValueError("Un coût supérieur à 15 000 FCFA a été détecté.")

    # Vérifier les statuts
    if not df_shipments["ShipmentStatus"].isin(
        shipment_statuses
    ).all():
        raise ValueError("Un statut d'expédition invalide a été détecté.")

    # Vérifier la cohérence des dates
    if (
        df_shipments["DeliveryDate"].notna()
        & df_shipments["ShippingDate"].isna()
    ).any():
        raise ValueError(
            "Une livraison possède une date sans date d'expédition."
        )

    invalid_dates = (
        df_shipments["DeliveryDate"].notna()
        & df_shipments["ShippingDate"].notna()
        & (
            df_shipments["DeliveryDate"]
            < df_shipments["ShippingDate"]
        )
    )

    if invalid_dates.any():
        raise ValueError(
            "Une date de livraison précède la date d'expédition."
        )

    # Vérifier la cohérence des dates avec les commandes
    shipment_dates = df_shipments.merge(
        df_orders[["OrderID", "OrderDate"]],
        on="OrderID",
        how="left"
    )

    order_dates_normalized = pd.to_datetime(
        shipment_dates["OrderDate"]
    ).dt.normalize()

    invalid_shipping_dates = (
        shipment_dates["ShippingDate"].notna()
        & (
            shipment_dates["ShippingDate"]
            < order_dates_normalized
        )
    )

    invalid_delivery_dates = (
        shipment_dates["DeliveryDate"].notna()
        & (
            shipment_dates["DeliveryDate"]
            < order_dates_normalized
        )
    )

    if invalid_shipping_dates.any():
        raise ValueError(
            "Une expédition est antérieure à sa commande."
        )

    if invalid_delivery_dates.any():
        raise ValueError(
            "Une livraison est antérieure à sa commande."
        )

    # Vérifier les statuts et leurs dates
    status_rules = {
        "Preparing": (
            df_shipments["ShippingDate"].isna()
            & df_shipments["DeliveryDate"].isna()
        ),
        "Shipped": (
            df_shipments["ShippingDate"].notna()
            & df_shipments["DeliveryDate"].isna()
        ),
        "InTransit": (
            df_shipments["ShippingDate"].notna()
            & df_shipments["DeliveryDate"].isna()
        ),
        "Delivered": (
            df_shipments["ShippingDate"].notna()
            & df_shipments["DeliveryDate"].notna()
        ),
        "Delayed": (
            df_shipments["ShippingDate"].notna()
            & df_shipments["DeliveryDate"].isna()
        ),
        "Cancelled": (
            df_shipments["ShippingDate"].isna()
            & df_shipments["DeliveryDate"].isna()
        )
    }

    for status, valid_rows in status_rules.items():

        invalid_rows = (
            (df_shipments["ShipmentStatus"] == status)
            & ~valid_rows
        )

        if invalid_rows.any():
            raise ValueError(
                f"Les dates associées au statut {status} sont incorrectes."
            )

    return df_shipments



def generate_returns(df_orders, df_order_details):
    """Générer les retours associés aux lignes de commande."""

    target_size = TABLE_SIZES["Returns"]

    # Vérifier les DataFrames nécessaires
    required_dataframes = {
        "Orders": (df_orders, ["OrderID", "OrderDate"]),
        "OrderDetails": (
            df_order_details,
            [
                "OrderDetailID",
                "OrderID",
                "Quantity",
                "UnitPrice",
                "Discount"
            ]
        )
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

    # Vérifier les identifiants des lignes de commande
    if df_order_details["OrderDetailID"].duplicated().any():
        raise ValueError("Des OrderDetailID en double ont été détectés.")

    # Vérifier les identifiants des commandes
    if df_orders["OrderID"].duplicated().any():
        raise ValueError("Des OrderID en double ont été détectés.")

    # Associer chaque ligne de commande à sa date de commande
    df_details = df_order_details.merge(
        df_orders[["OrderID", "OrderDate"]],
        on="OrderID",
        how="left",
        validate="many_to_one"
    )

    if df_details["OrderDate"].isnull().any():
        raise ValueError(
            "Certaines lignes de commande ne possèdent pas de commande valide."
        )

    # Vérifier la validité des dates de commande
    df_details["OrderDate"] = pd.to_datetime(
        df_details["OrderDate"],
        errors="coerce"
    )

    if df_details["OrderDate"].isna().any():
        raise ValueError(
            "Une date de commande est invalide."
        )

    # Vérifier que le nombre de retours est possible
    if target_size > len(df_details):
        raise ValueError(
            "Le nombre de retours dépasse le nombre de lignes de commande."
        )

    # Vérifier que le nombre de retours est possible
    if target_size > len(df_details):
        raise ValueError(
            "Le nombre de retours dépasse le nombre de lignes de commande."
        )

    # Motifs de retour
    return_reasons = [
        "Produit défectueux",
        "Produit endommagé",
        "Mauvais article reçu",
        "Produit non conforme",
        "Erreur de commande",
        "Produit incomplet",
        "Changement d'avis"
    ]

    # Sélectionner les lignes de commande concernées
    selected_details = df_details.sample(
        n=target_size,
        replace=False
    ).copy()

    returns_data = []

    for return_id, row in enumerate(
        selected_details.itertuples(index=False),
        start=1
    ):

        order_date = pd.to_datetime(row.OrderDate).normalize()

        # Quantité retournée
        return_quantity = random.randint(1, int(row.Quantity))

        
        # Calcul du montant remboursé avec un arrondi financier
        unit_price = Decimal(str(row.UnitPrice))
        discount = Decimal(str(row.Discount))

        unit_price_after_discount = (
            unit_price * (Decimal("1") - discount / Decimal("100"))
        )

        refund_amount = (
            Decimal(return_quantity) * unit_price_after_discount
        ).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

        refund_amount = float(refund_amount)

        # Date du retour entre la commande et 60 jours après
        return_date = (
            order_date + pd.Timedelta(days=random.randint(1, 60))
        )

        returns_data.append({
            "ReturnID": return_id,
            "OrderDetailID": row.OrderDetailID,
            "ReturnDate": return_date.date(),
            "ReturnQuantity": return_quantity,
            "ReturnReason": random.choice(return_reasons),
            "RefundAmount": refund_amount
        })

    df_returns = pd.DataFrame(returns_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df_returns) != target_size:
        raise ValueError("Le nombre de retours générés est incorrect.")

    # Vérifier les colonnes
    expected_columns = [
        "ReturnID",
        "OrderDetailID",
        "ReturnDate",
        "ReturnQuantity",
        "ReturnReason",
        "RefundAmount"
    ]

    if df_returns.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier les champs obligatoires
    if df_returns.isnull().any().any():
        raise ValueError("Des valeurs manquantes ont été détectées.")

    # Vérifier les motifs de retour autorisés
    if not df_returns["ReturnReason"].isin(return_reasons).all():
        raise ValueError("Un motif de retour invalide a été détecté.")

    # Vérifier les identifiants
    if df_returns["ReturnID"].duplicated().any():
        raise ValueError("Des ReturnID en double ont été détectés.")

    if df_returns["ReturnID"].tolist() != list(
        range(1, target_size + 1)
    ):
        raise ValueError("Les ReturnID ne respectent pas la séquence.")

    # Vérifier les clés étrangères
    if not df_returns["OrderDetailID"].isin(
        df_order_details["OrderDetailID"]
    ).all():
        raise ValueError("Un OrderDetailID invalide a été détecté.")

    # Une seule ligne de retour par ligne de commande
    if df_returns["OrderDetailID"].duplicated().any():
        raise ValueError(
            "Une ligne de commande possède plusieurs retours."
        )

    # Vérifier les quantités
    if (df_returns["ReturnQuantity"] <= 0).any():
        raise ValueError("Une quantité retournée invalide a été détectée.")

    ordered_quantities = df_order_details.set_index(
        "OrderDetailID"
    )["Quantity"]

    max_quantities = df_returns["OrderDetailID"].map(
        ordered_quantities
    )

    if (df_returns["ReturnQuantity"] > max_quantities).any():
        raise ValueError(
            "Une quantité retournée dépasse la quantité commandée."
        )

    # Vérifier les valeurs numériques
    if not pd.api.types.is_numeric_dtype(df_returns["ReturnQuantity"]):
        raise ValueError("Le type de ReturnQuantity est incorrect.")

    if not pd.api.types.is_numeric_dtype(df_returns["RefundAmount"]):
        raise ValueError("Le type de RefundAmount est incorrect.")

    # Vérifier les montants remboursés
    if (df_returns["RefundAmount"] < 0).any():
        raise ValueError("Un montant remboursé négatif a été détecté.")

    # Vérifier les dates de retour
    return_dates = df_returns.merge(
        df_details[["OrderDetailID", "OrderDate"]],
        on="OrderDetailID",
        how="left",
        validate="one_to_one"
    )

    invalid_dates = (
        pd.to_datetime(return_dates["ReturnDate"])
        < pd.to_datetime(return_dates["OrderDate"]).dt.normalize()
    )

    if invalid_dates.any():
        raise ValueError(
            "Une date de retour est antérieure à la commande."
        )


    # Vérifier que le retour intervient dans les 60 jours suivant la commande
    days_after_order = (
        pd.to_datetime(return_dates["ReturnDate"])
        - pd.to_datetime(return_dates["OrderDate"]).dt.normalize()
    ).dt.days

    if (days_after_order > 60).any():
        raise ValueError(
            "Une date de retour dépasse le délai de 60 jours."
        )
    
    # Vérifier le calcul des remboursements
    refund_checks = df_returns.merge(
        df_order_details[
            ["OrderDetailID", "Quantity", "UnitPrice", "Discount"]
        ],
        on="OrderDetailID",
        how="left",
        validate="one_to_one"
    )

    for row in refund_checks.itertuples(index=False):

        unit_price = Decimal(str(row.UnitPrice))
        discount = Decimal(str(row.Discount))

        expected_amount = (
            Decimal(row.ReturnQuantity)
            * unit_price
            * (Decimal("1") - discount / Decimal("100"))
        ).quantize(
            Decimal("0.01"),
            rounding=ROUND_HALF_UP
        )

        actual_amount = Decimal(str(row.RefundAmount))

        if actual_amount != expected_amount:
            raise ValueError(
                f"Montant remboursé incorrect pour ReturnID {row.ReturnID}."
            )

    # Vérifier que le remboursement ne dépasse pas le montant de la ligne
    for row in refund_checks.itertuples(index=False):

        unit_price = Decimal(str(row.UnitPrice))
        discount = Decimal(str(row.Discount))

        max_refund = (
            Decimal(row.Quantity)
            * unit_price
            * (Decimal("1") - discount / Decimal("100"))
        ).quantize(
            Decimal("0.01"),
            rounding=ROUND_HALF_UP
        )

        actual_refund = Decimal(str(row.RefundAmount))

        if actual_refund > max_refund:
            raise ValueError(
                f"Un remboursement dépasse la valeur totale de la ligne "
                f"de commande pour ReturnID {row.ReturnID}."
            )
        
    return df_returns
