
import random
import pandas as pd

from faker import Faker

from config import TABLE_SIZES, RANDOM_SEED
from datetime import date, timedelta
from decimal import Decimal

# ==========================================
# INITIALISATION
# ==========================================

# Initialiser Faker avec les paramètres régionaux français
fake = Faker("fr_FR")

# Fixer les graines aléatoires pour garantir la reproductibilité
Faker.seed(RANDOM_SEED)
random.seed(RANDOM_SEED)




def generate_cities():
    """Générer 100 villes avec des régions et pays cohérents."""

    cities_by_country = {
        "Senegal": [
            ("Dakar", "Dakar"),
            ("Thies", "Thies"),
            ("Saint-Louis", "Saint-Louis"),
            ("Kaolack", "Kaolack"),
            ("Ziguinchor", "Ziguinchor"),
            ("Tambacounda", "Tambacounda"),
            ("Diourbel", "Diourbel"),
            ("Louga", "Louga"),
            ("Fatick", "Fatick"),
            ("Kolda", "Kolda"),
            ("Matam", "Matam"),
            ("Kedougou", "Kedougou"),
            ("Sedhiou", "Sedhiou"),
            ("Kaffrine", "Kaffrine")
        ],
        "France": [
            ("Paris", "Ile-de-France"),
            ("Lyon", "Auvergne-Rhone-Alpes"),
            ("Marseille", "Provence-Alpes-Cote d'Azur"),
            ("Lille", "Hauts-de-France"),
            ("Bordeaux", "Nouvelle-Aquitaine"),
            ("Toulouse", "Occitanie"),
            ("Nantes", "Pays de la Loire"),
            ("Strasbourg", "Grand Est"),
            ("Rennes", "Bretagne"),
            ("Nice", "Provence-Alpes-Cote d'Azur"),
            ("Montpellier", "Occitanie"),
            ("Grenoble", "Auvergne-Rhone-Alpes"),
            ("Dijon", "Bourgogne-Franche-Comte"),
            ("Rouen", "Normandie")
        ],
        "United States": [
            ("New York", "New York"),
            ("Los Angeles", "California"),
            ("Chicago", "Illinois"),
            ("Houston", "Texas"),
            ("Miami", "Florida"),
            ("Boston", "Massachusetts"),
            ("Seattle", "Washington"),
            ("Dallas", "Texas"),
            ("Atlanta", "Georgia"),
            ("Denver", "Colorado"),
            ("Phoenix", "Arizona"),
            ("San Francisco", "California"),
            ("Detroit", "Michigan"),
            ("Portland", "Oregon")
        ],
        "United Kingdom": [
            ("London", "England"),
            ("Manchester", "England"),
            ("Birmingham", "England"),
            ("Liverpool", "England"),
            ("Leeds", "England"),
            ("Glasgow", "Scotland"),
            ("Edinburgh", "Scotland"),
            ("Cardiff", "Wales"),
            ("Bristol", "England"),
            ("Newcastle", "England"),
            ("Nottingham", "England"),
            ("Sheffield", "England"),
            ("Oxford", "England")
        ],
        "Morocco": [
            ("Casablanca", "Casablanca-Settat"),
            ("Rabat", "Rabat-Sale-Kenitra"),
            ("Marrakech", "Marrakech-Safi"),
            ("Tangier", "Tanger-Tetouan-Al Hoceima"),
            ("Agadir", "Souss-Massa"),
            ("Fes", "Fes-Meknes"),
            ("Meknes", "Fes-Meknes"),
            ("Oujda", "Oriental"),
            ("Tetouan", "Tanger-Tetouan-Al Hoceima")
        ],
        "Cote d'Ivoire": [
            ("Abidjan", "Abidjan"),
            ("Yamoussoukro", "Yamoussoukro"),
            ("Bouake", "Gbeke"),
            ("Daloa", "Haut-Sassandra"),
            ("San Pedro", "San Pedro"),
            ("Korhogo", "Poro"),
            ("Man", "Tonkpi"),
            ("Gagnoa", "Goh")
        ],
        "Ghana": [
            ("Accra", "Greater Accra"),
            ("Kumasi", "Ashanti"),
            ("Tamale", "Northern"),
            ("Takoradi", "Western"),
            ("Cape Coast", "Central"),
            ("Sunyani", "Bono")
        ],
        "Nigeria": [
            ("Lagos", "Lagos"),
            ("Abuja", "Federal Capital Territory"),
            ("Kano", "Kano"),
            ("Ibadan", "Oyo"),
            ("Port Harcourt", "Rivers"),
            ("Benin City", "Edo"),
            ("Kaduna", "Kaduna"),
            ("Enugu", "Enugu")
        ],
        "Germany": [
            ("Berlin", "Berlin"),
            ("Hamburg", "Hamburg"),
            ("Munich", "Bavaria"),
            ("Cologne", "North Rhine-Westphalia"),
            ("Frankfurt", "Hesse"),
            ("Stuttgart", "Baden-Wurttemberg"),
            ("Dusseldorf", "North Rhine-Westphalia"),
            ("Leipzig", "Saxony"),
            ("Dresden", "Saxony"),
            ("Bremen", "Bremen"),
            ("Hanover", "Lower Saxony"),
            ("Nuremberg", "Bavaria"),
            ("Bonn", "North Rhine-Westphalia"),
            ("Freiburg", "Baden-Wurttemberg")
        ]
    }

    # Construire la liste complète des villes
    all_cities = []

    for country, cities in cities_by_country.items():
        for city, region in cities:
            all_cities.append((city, region, country))

    # Récupérer le volume cible
    target_size = TABLE_SIZES["Cities"]

    # Vérifier le nombre de villes disponibles
    if len(all_cities) < target_size:
        raise ValueError(
            f"Nombre de villes insuffisant : {len(all_cities)} disponibles "
            f"pour {target_size} demandées."
        )

    # Sélectionner exactement le nombre de villes demandé
    selected_cities = random.sample(all_cities, target_size)

    # Générer les identifiants et construire les données
    cities_data = [
        {
            "CityID": city_id,
            "CityName": city_name,
            "Region": region,
            "Country": country
        }
        for city_id, (city_name, region, country)
        in enumerate(selected_cities, start=1)
    ]

    df_cities = pd.DataFrame(cities_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier les colonnes attendues
    expected_columns = [
        "CityID",
        "CityName",
        "Region",
        "Country"
    ]

    if df_cities.columns.tolist() != expected_columns:
        raise ValueError("La structure du DataFrame est incorrecte.")

    # Vérifier le volume
    if len(df_cities) != target_size:
        raise ValueError("Le nombre de villes générées est incorrect.")

    # Vérifier l'unicité des identifiants
    if df_cities["CityID"].duplicated().any():
        raise ValueError("Des identifiants CityID sont dupliqués.")

    # Vérifier les champs obligatoires
    required_columns = [
        "CityName",
        "Region",
        "Country"
    ]

    if df_cities[required_columns].isnull().any().any():
        raise ValueError("Une ou plusieurs valeurs obligatoires sont NULL.")

    # Vérifier les longueurs maximales
    for column in required_columns:
        if df_cities[column].astype(str).str.len().gt(100).any():
            raise ValueError(
                f"La colonne {column} dépasse 100 caractères."
            )

    # Vérifier l'unicité du couple ville-pays
    if df_cities.duplicated(
        subset=["CityName", "Country"]
    ).any():
        raise ValueError("Des doublons de villes ont été détectés.")

    return df_cities



def generate_categories():
    """Générer les catégories de produits."""

    categories_data = [
        ("Smartphones", "Electronics"),
        ("Computers", "Electronics"),
        ("Televisions", "Electronics"),
        ("Audio Equipment", "Electronics"),
        ("Clothing", "Fashion"),
        ("Shoes", "Fashion"),
        ("Accessories", "Fashion"),
        ("Home Furniture", "Home & Living"),
        ("Kitchen Appliances", "Home & Living"),
        ("Home Decoration", "Home & Living"),
        ("Beauty Products", "Health & Beauty"),
        ("Skincare", "Health & Beauty"),
        ("Sports Equipment", "Sports & Outdoors"),
        ("Fitness Accessories", "Sports & Outdoors"),
        ("Books", "Books & Stationery")
    ]

    # Récupérer le volume cible
    target_size = TABLE_SIZES["Categories"]

    # Vérifier le nombre de catégories disponibles
    if len(categories_data) < target_size:
        raise ValueError(
            f"Nombre de catégories insuffisant : "
            f"{len(categories_data)} disponibles pour {target_size} demandées."
        )

    # Sélectionner les catégories et générer les identifiants
    selected_categories = categories_data[:target_size]

    df_categories = pd.DataFrame(
        [
            (category_id, category_name, department)
            for category_id, (category_name, department)
            in enumerate(selected_categories, start=1)
        ],
        columns=["CategoryID", "CategoryName", "Department"]
    )

    # Vérifier le volume généré
    if len(df_categories) != target_size:
        raise ValueError("Le nombre de catégories générées est incorrect.")

    # Vérifier les valeurs obligatoires
    if df_categories.isnull().any().any():
        raise ValueError("Des valeurs NULL ont été détectées.")

    # Vérifier l'unicité des identifiants
    if df_categories["CategoryID"].duplicated().any():
        raise ValueError("Des CategoryID en double ont été détectés.")

    # Vérifier l'unicité des noms de catégories
    if df_categories["CategoryName"].duplicated().any():
        raise ValueError("Des noms de catégories en double ont été détectés.")

    # Vérifier la longueur maximale des colonnes
    for column in ["CategoryName", "Department"]:
        if df_categories[column].str.len().gt(100).any():
            raise ValueError(
                f"La colonne {column} contient une valeur dépassant 100 caractères."
            )

    return df_categories



def generate_suppliers():
    """Générer les fournisseurs du dataset."""

    countries = [
        "Senegal",
        "France",
        "Germany",
        "China",
        "United States",
        "United Kingdom",
        "Morocco",
        "Turkey",
        "India",
        "Japan",
        "South Korea",
        "Italy",
        "Spain",
        "Netherlands",
        "Ghana"
    ]

    target_size = TABLE_SIZES["Suppliers"]

    suppliers_data = []

    for supplier_id in range(1, target_size + 1):

        # Générer un nom de fournisseur
        supplier_name = f"{fake.company()} {supplier_id}"

        # Générer une adresse e-mail pour 95 % des fournisseurs
        contact_email = (
            f"supplier{supplier_id}@example.com"
            if random.random() >= 0.05
            else None
        )

        suppliers_data.append({
            "SupplierID": supplier_id,
            "SupplierName": supplier_name,
            "Country": random.choice(countries),
            "ContactEmail": contact_email
        })

    df_suppliers = pd.DataFrame(suppliers_data)

    # Vérifier le volume généré
    if len(df_suppliers) != target_size:
        raise ValueError("Le nombre de fournisseurs générés est incorrect.")

    # Vérifier les colonnes attendues
    expected_columns = [
        "SupplierID",
        "SupplierName",
        "Country",
        "ContactEmail"
    ]

    if df_suppliers.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées ne correspondent pas à la structure attendue.")

    # Vérifier les valeurs obligatoires
    required_columns = ["SupplierID", "SupplierName", "Country"]

    if df_suppliers[required_columns].isnull().any().any():
        raise ValueError("Des valeurs NULL ont été détectées dans les colonnes obligatoires.")

    # Vérifier l'unicité des identifiants
    if df_suppliers["SupplierID"].duplicated().any():
        raise ValueError("Des SupplierID en double ont été détectés.")

    # Vérifier les longueurs maximales
    max_lengths = {
        "SupplierName": 150,
        "Country": 100,
        "ContactEmail": 150
    }

    for column, max_length in max_lengths.items():
        non_null_values = df_suppliers[column].dropna()

        if non_null_values.astype(str).str.len().gt(max_length).any():
            raise ValueError(
                f"La colonne {column} contient une valeur dépassant "
                f"{max_length} caractères."
            )

    # Vérifier l'unicité des adresses e-mail renseignées
    emails = df_suppliers["ContactEmail"].dropna()

    if emails.duplicated().any():
        raise ValueError("Des adresses e-mail en double ont été détectées.")

    return df_suppliers



def generate_employees():
    """Générer les employés et leur hiérarchie."""

    departments = [
        "Sales",
        "Customer Service",
        "Logistics",
        "Finance",
        "Marketing",
        "IT",
        "Operations",
        "Procurement"
    ]

    target_size = TABLE_SIZES["Employees"]
    number_of_managers = 10

    # Vérifier que le volume permet de créer les responsables
    if target_size <= number_of_managers:
        raise ValueError(
            "Le nombre d'employés doit être supérieur au nombre de responsables."
        )

    employees_data = []

    # Les premiers employés seront les responsables principaux
    manager_ids = list(range(1, number_of_managers + 1))

    for employee_id in range(1, target_size + 1):

        employee_name = fake.name()
        department = random.choice(departments)

        hire_date = fake.date_between(
            start_date=date(2018, 1, 1),
            end_date=date(2026, 12, 31)
        )

        # Les responsables principaux n'ont pas de responsable
        if employee_id in manager_ids:
            manager_id = None
        else:
            manager_id = random.choice(manager_ids)

        employees_data.append({
            "EmployeeID": employee_id,
            "EmployeeName": employee_name,
            "Department": department,
            "HireDate": hire_date,
            "ManagerID": manager_id
        })

    df = pd.DataFrame(employees_data)

    # Convertir ManagerID en entier nullable pour l'export CSV
    df["ManagerID"] = df["ManagerID"].astype("Int64")

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df) != target_size:
        raise ValueError("Le nombre d'employés générés est incorrect.")

    # Vérifier les colonnes attendues
    expected_columns = [
        "EmployeeID",
        "EmployeeName",
        "Department",
        "HireDate",
        "ManagerID"
    ]

    if df.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées ne correspondent pas à la structure attendue.")

    # Vérifier les champs obligatoires
    required_columns = [
        "EmployeeID",
        "EmployeeName",
        "Department",
        "HireDate"
    ]

    if df[required_columns].isnull().any().any():
        raise ValueError("Des valeurs obligatoires sont manquantes.")

    # Vérifier l'unicité des identifiants
    if df["EmployeeID"].duplicated().any():
        raise ValueError("Des EmployeeID en double ont été détectés.")

    # Vérifier les longueurs maximales
    if df["EmployeeName"].str.len().gt(120).any():
        raise ValueError("Un nom d'employé dépasse 120 caractères.")

    if df["Department"].str.len().gt(100).any():
        raise ValueError("Un département dépasse 100 caractères.")

    # Vérifier les références des responsables
    valid_employee_ids = set(df["EmployeeID"])

    invalid_managers = df["ManagerID"].dropna().loc[
        lambda values: ~values.isin(valid_employee_ids)
    ]

    if not invalid_managers.empty:
        raise ValueError("Certains responsables n'existent pas.")


    # Vérifier le type entier nullable de ManagerID
    if str(df["ManagerID"].dtype) != "Int64":
        raise ValueError(
            "La colonne ManagerID doit utiliser le type entier nullable Int64."
        )

    # Vérifier l'absence d'auto-référence
    if (df["EmployeeID"] == df["ManagerID"]).any():
        raise ValueError("Un employé ne peut pas être son propre responsable.")

    # Vérifier que les responsables principaux n'ont pas de responsable
    main_managers = df[df["EmployeeID"].isin(manager_ids)]

    if main_managers["ManagerID"].notna().any():
        raise ValueError("Les responsables principaux ne doivent pas avoir de responsable.")

    return df



def generate_promotions():
    """Générer les campagnes promotionnelles."""

    promotion_names = [
        "Black Friday",
        "Cyber Monday",
        "Summer Sale",
        "Winter Sale",
        "New Year Sale",
        "Valentine's Day",
        "Easter Sale",
        "Back to School",
        "Christmas Sale",
        "Flash Sale",
        "Clearance Sale",
        "Anniversary Sale",
        "Spring Collection",
        "Autumn Deals",
        "Special Weekend"
    ]

    target_size = TABLE_SIZES["Promotions"]

    # Vérifier que le nombre de noms disponibles est suffisant
    if len(promotion_names) == 0 and target_size > 0:
        raise ValueError("Aucun nom de promotion disponible.")

    promotions_data = []

    for promotion_id in range(1, target_size + 1):

        # Choisir une date de début entre 2021 et novembre 2026
        start_date = fake.date_between(
            start_date=date(2021, 1, 1),
            end_date=date(2026, 11, 30)
        )

        # Durée de la campagne comprise entre 3 et 30 jours
        duration = random.randint(3, 30)

        end_date = start_date + pd.Timedelta(days=duration)

        promotion_name = (
            f"{random.choice(promotion_names)} {promotion_id}"
        )

        discount_rate = round(random.uniform(5, 50), 2)

        promotions_data.append({
            "PromotionID": promotion_id,
            "PromotionName": promotion_name,
            "DiscountRate": discount_rate,
            "StartDate": start_date,
            "EndDate": end_date
        })

    df = pd.DataFrame(promotions_data)
    # Garantir le type entier de PromotionID
    df["PromotionID"] = df["PromotionID"].astype("Int64")

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df) != target_size:
        raise ValueError("Le nombre de promotions générées est incorrect.")

    # Vérifier les colonnes attendues
    expected_columns = [
        "PromotionID",
        "PromotionName",
        "DiscountRate",
        "StartDate",
        "EndDate"
    ]

    if df.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées ne correspondent pas à la structure attendue.")

    # Vérifier les champs obligatoires
    required_columns = [
        "PromotionID",
        "PromotionName",
        "DiscountRate",
        "StartDate",
        "EndDate"
    ]

    if df[required_columns].isnull().any().any():
        raise ValueError("Des valeurs obligatoires sont manquantes.")

    # Vérifier l'unicité des identifiants
    if df["PromotionID"].duplicated().any():
        raise ValueError("Des PromotionID en double ont été détectés.")

    # Vérifier le type entier de PromotionID
    if str(df["PromotionID"].dtype) != "Int64":
        raise ValueError(
            "La colonne PromotionID doit utiliser le type entier nullable Int64."
        )

    # Vérifier la longueur des noms
    if df["PromotionName"].str.len().gt(120).any():
        raise ValueError("Un nom de promotion dépasse 120 caractères.")

    # Vérifier les taux de remise
    if not df["DiscountRate"].between(0, 100).all():
        raise ValueError("Un taux de remise est hors de l'intervalle autorisé.")

    # Vérifier la précision des taux de remise
    for rate in df["DiscountRate"]:
        if Decimal(str(rate)) != Decimal(str(rate)).quantize(Decimal("0.01")):
            raise ValueError("Un taux de remise dépasse deux décimales.")

    # Vérifier la cohérence des dates
    if (df["EndDate"] < df["StartDate"]).any():
        raise ValueError("Une date de fin précède sa date de début.")

    return df




def generate_warehouses(df_cities):
    """Générer les entrepôts et les associer aux villes."""

    # Vérifier le DataFrame des villes
    if df_cities.empty:
        raise ValueError("La table Cities est vide.")

    required_columns = ["CityID", "CityName"]

    missing_columns = [
        column for column in required_columns
        if column not in df_cities.columns
    ]

    if missing_columns:
        raise ValueError(
            f"Colonnes manquantes dans Cities : {missing_columns}"
        )

    if df_cities["CityID"].duplicated().any():
        raise ValueError("Des CityID en double ont été détectés.")

    warehouses_data = []

    # Récupérer les identifiants et les noms des villes
    cities = df_cities[["CityID", "CityName"]].to_dict("records")

    target_size = TABLE_SIZES["Warehouses"]

    # Vérifier que le nombre de villes est suffisant
    if len(cities) < target_size:
        raise ValueError(
            "Le nombre de villes disponibles est insuffisant."
        )

    # Sélectionner des villes différentes
    selected_cities = random.sample(cities, target_size)

    for warehouse_id, city in enumerate(selected_cities, start=1):

        warehouses_data.append({
            "WarehouseID": warehouse_id,
            "WarehouseName": (
                f"Warehouse {warehouse_id:03d} - {city['CityName']}"
            ),
            "CityID": city["CityID"],
            "Capacity": random.randint(5000, 50000)
        })

    df = pd.DataFrame(warehouses_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier les colonnes attendues
    expected_columns = [
        "WarehouseID",
        "WarehouseName",
        "CityID",
        "Capacity"
    ]

    if list(df.columns) != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier le nombre de lignes
    if len(df) != target_size:
        raise ValueError("Le nombre d'entrepôts générés est incorrect.")

    # Vérifier les champs obligatoires
    if df[expected_columns].isnull().any().any():
        raise ValueError("Des valeurs obligatoires sont manquantes.")

    # Vérifier l'unicité des identifiants
    if df["WarehouseID"].duplicated().any():
        raise ValueError("Des WarehouseID sont dupliqués.")

    # Vérifier la validité des clés étrangères
    valid_city_ids = set(df_cities["CityID"])

    if not df["CityID"].isin(valid_city_ids).all():
        raise ValueError("Un CityID ne correspond à aucune ville existante.")

    # Vérifier l'unicité des noms
    if df["WarehouseName"].duplicated().any():
        raise ValueError("Des noms d'entrepôts sont dupliqués.")

    # Vérifier que chaque ville est utilisée une seule fois
    if df["CityID"].duplicated().any():
        raise ValueError("Plusieurs entrepôts sont associés à la même ville.")

    # Vérifier la séquence des identifiants
    if df["WarehouseID"].tolist() != list(
        range(1, target_size + 1)
    ):
        raise ValueError("Les WarehouseID ne respectent pas la séquence.")

    # Vérifier les capacités maximales
    if (
        (df["Capacity"] < 5000)
        | (df["Capacity"] > 50000)
    ).any():
        raise ValueError("Une capacité d'entrepôt est hors limites.")

    # Vérifier la longueur des noms
    if df["WarehouseName"].str.len().gt(120).any():
        raise ValueError("Un nom d'entrepôt dépasse 120 caractères.")

    # Vérifier les capacités
    if not df["Capacity"].gt(0).all():
        raise ValueError("Une capacité d'entrepôt est invalide.")

    return df



def generate_customers(df_cities):
    """Générer les clients du dataset."""

    customers_data = []

    target_size = TABLE_SIZES["Customers"]

    # Définir les valeurs autorisées
    genders = ["Male", "Female", "Other", None]

    segments = [
        "New",
        "Regular",
        "Premium",
        "VIP"
    ]

    # Définir la période de génération
    registration_start = date(2021, 1, 1)
    registration_end = date(2026, 12, 31)

    # Définir les limites d'âge au 31 décembre 2026
    birth_start = date(1951, 12, 31)
    birth_end = date(2008, 12, 31)

    # Vérifier les colonnes nécessaires
    if "CityID" not in df_cities.columns:
        raise ValueError("La colonne CityID est absente.")

    city_ids = df_cities["CityID"].tolist()

    if not city_ids:
        raise ValueError("Aucune ville disponible.")

    # Générer les clients
    for customer_id in range(1, target_size + 1):

        # Générer une date d'inscription
        registration_date = fake.date_between(
            start_date=registration_start,
            end_date=registration_end
        )

        # Générer une date de naissance
        birth_date = None

        if random.random() >= 0.05:
            birth_date = fake.date_between(
                start_date=birth_start,
                end_date=birth_end
            )

        customers_data.append({
            "CustomerID": customer_id,
            "FirstName": fake.first_name(),
            "LastName": fake.last_name(),
            "Gender": random.choices(
                genders,
                weights=[49, 49, 1, 1]
            )[0],
            "BirthDate": birth_date,
            "RegistrationDate": registration_date,
            "CityID": random.choice(city_ids),
            "CustomerSegment": random.choice(segments)
        })

    # Créer le DataFrame
    df_customers = pd.DataFrame(customers_data)

    # ==========================================
    # CONTRÔLES QUALITÉ
    # ==========================================

    # Vérifier le volume généré
    if len(df_customers) != target_size:
        raise ValueError("Le nombre de clients générés est incorrect.")

    # Vérifier les colonnes attendues
    expected_columns = [
        "CustomerID",
        "FirstName",
        "LastName",
        "Gender",
        "BirthDate",
        "RegistrationDate",
        "CityID",
        "CustomerSegment"
    ]

    if df_customers.columns.tolist() != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    # Vérifier les champs obligatoires
    required_columns = [
        "CustomerID",
        "FirstName",
        "LastName",
        "RegistrationDate",
        "CityID"
    ]

    if df_customers[required_columns].isnull().any().any():
        raise ValueError("Des valeurs obligatoires sont manquantes.")

    # Vérifier l'unicité des identifiants
    if df_customers["CustomerID"].duplicated().any():
        raise ValueError("Des CustomerID en double ont été détectés.")

    # Vérifier les longueurs maximales
    max_lengths = {
        "FirstName": 50,
        "LastName": 50,
        "Gender": 20,
        "CustomerSegment": 30
    }

    for column, max_length in max_lengths.items():

        values = df_customers[column].dropna().astype(str)

        if values.str.len().gt(max_length).any():
            raise ValueError(
                f"La colonne {column} dépasse {max_length} caractères."
            )

    # Vérifier les valeurs autorisées pour Gender
    valid_genders = ["Male", "Female", "Other"]

    if not df_customers["Gender"].dropna().isin(valid_genders).all():
        raise ValueError("Une valeur Gender invalide a été détectée.")

    # Vérifier les valeurs autorisées pour CustomerSegment
    valid_segments = ["New", "Regular", "Premium", "VIP"]

    if not df_customers["CustomerSegment"].dropna().isin(valid_segments).all():
        raise ValueError("Un CustomerSegment invalide a été détecté.")

    # Vérifier les dates d'inscription
    if not df_customers["RegistrationDate"].between(
        registration_start,
        registration_end
    ).all():
        raise ValueError("Une date d'inscription est hors période.")

    # Vérifier les dates de naissance
    birth_dates = df_customers["BirthDate"].dropna()

    if not birth_dates.between(birth_start, birth_end).all():
        raise ValueError("Une date de naissance est hors période.")

    # Vérifier les clés étrangères CityID
    valid_city_ids = set(df_cities["CityID"])

    if not df_customers["CityID"].isin(valid_city_ids).all():
        raise ValueError("Un CityID ne correspond à aucune ville existante.")

    # Vérifier la séquence des CustomerID
    expected_ids = list(range(1, target_size + 1))

    if df_customers["CustomerID"].tolist() != expected_ids:
        raise ValueError("Les CustomerID ne respectent pas la séquence attendue.")

    return df_customers





if __name__ == "__main__":

    
    # Générer les villes
    df_cities = generate_cities()
    '''
    print("Nombre de lignes :", len(df_cities))
    print("Colonnes :", df_cities.columns.tolist())

    print("\nValeurs manquantes :")
    print(df_cities.isnull().sum())

    print("\nNombre d'identifiants uniques :")
    print(df_cities["CityID"].nunique())

    print("\nIdentifiants minimum et maximum :")
    print(df_cities["CityID"].min(), df_cities["CityID"].max())

    print("\nNombre de doublons CityID :")
    print(df_cities["CityID"].duplicated().sum())

    print("\nNombre de doublons ville-pays :")
    print(df_cities.duplicated(
        subset=["CityName", "Country"]
    ).sum())

    print("\nRépartition par pays :")
    print(df_cities["Country"].value_counts())

    print("\nAperçu :")
    print(df_cities.head(10))
    '''
    
    
    # Générer les catégories
    df_categories = generate_categories()

    print("Nombre de lignes :", len(df_categories))
    print("\nColonnes :")
    print(df_categories.columns.tolist())

    print("\nAperçu :")
    print(df_categories.head(15))

    print("\nNombre de CategoryID uniques :", df_categories["CategoryID"].nunique())
    print("Identifiant minimum :", df_categories["CategoryID"].min())
    print("Identifiant maximum :", df_categories["CategoryID"].max())

    print("\nValeurs NULL :")
    print(df_categories.isnull().sum())

    print("\nDoublons CategoryID :", df_categories["CategoryID"].duplicated().sum())
    print("Doublons CategoryName :", df_categories["CategoryName"].duplicated().sum())
    

    
    # Générer les fournisseurs
    df_suppliers = generate_suppliers()

    print("Nombre de lignes :", len(df_suppliers))

    print("\nColonnes :")
    print(df_suppliers.columns.tolist())

    print("\nAperçu :")
    print(df_suppliers.head(10))

    print("\nNombre de SupplierID uniques :", df_suppliers["SupplierID"].nunique())
    print("Identifiant minimum :", df_suppliers["SupplierID"].min())
    print("Identifiant maximum :", df_suppliers["SupplierID"].max())

    print("\nValeurs NULL :")
    print(df_suppliers.isnull().sum())

    print("\nDoublons SupplierID :", df_suppliers["SupplierID"].duplicated().sum())

    print(
        "Doublons ContactEmail :",
        df_suppliers["ContactEmail"].dropna().duplicated().sum()
    )

    print(
        "\nNombre de fournisseurs sans email :",
        df_suppliers["ContactEmail"].isnull().sum()
    )

    print("\nRépartition par pays :")
    print(df_suppliers["Country"].value_counts())
     

    '''
    # Générer les employés
    df_employees = generate_employees()

    print("Nombre de lignes :", len(df_employees))

    print("\nColonnes :")
    print(df_employees.columns.tolist())

    print("\nAperçu :")
    print(df_employees.head(15))

    print("\nNombre d'EmployeeID uniques :", df_employees["EmployeeID"].nunique())
    print("Identifiant minimum :", df_employees["EmployeeID"].min())
    print("Identifiant maximum :", df_employees["EmployeeID"].max())

    print("\nValeurs NULL :")
    print(df_employees.isnull().sum())

    print("\nDoublons EmployeeID :", df_employees["EmployeeID"].duplicated().sum())

    print("\nNombre de responsables principaux :",
        df_employees["ManagerID"].isnull().sum())

    print("\nNombre d'employés rattachés à un responsable :",
        df_employees["ManagerID"].notnull().sum())

    print("\nNombre de ManagerID invalides :",
        (~df_employees["ManagerID"].dropna().isin(
            df_employees["EmployeeID"]
        )).sum())

    print("\nNombre d'auto-références :",
        (df_employees["EmployeeID"] == df_employees["ManagerID"]).sum())

    print("\nRépartition par département :")
    print(df_employees["Department"].value_counts())
     

    
    # Générer les promotions
    df_promotions = generate_promotions()

    print("Nombre de lignes :", len(df_promotions))

    print("\nColonnes :")
    print(df_promotions.columns.tolist())

    print("\nAperçu :")
    print(df_promotions.head(10))

    print("\nNombre de PromotionID uniques :", df_promotions["PromotionID"].nunique())
    print("Identifiant minimum :", df_promotions["PromotionID"].min())
    print("Identifiant maximum :", df_promotions["PromotionID"].max())

    print("\nValeurs NULL :")
    print(df_promotions.isnull().sum())

    print("\nDoublons PromotionID :", df_promotions["PromotionID"].duplicated().sum())

    print("\nStatistiques des taux de réduction :")
    print(df_promotions["DiscountRate"].describe())

    print("\nTaux de réduction hors limites :",
        (~df_promotions["DiscountRate"].between(0, 100)).sum())

    print("\nDates de début et de fin :")
    print("Date de début minimale :", df_promotions["StartDate"].min())
    print("Date de début maximale :", df_promotions["StartDate"].max())
    print("Date de fin minimale :", df_promotions["EndDate"].min())
    print("Date de fin maximale :", df_promotions["EndDate"].max())

    print("\nDates incohérentes :",
        (df_promotions["EndDate"] < df_promotions["StartDate"]).sum())
      



    # Générer les entrepôts
    df_warehouses = generate_warehouses(df_cities)

    print("Nombre de lignes :", len(df_warehouses))
    print("\nColonnes :")
    print(df_warehouses.columns.tolist())

    print("\nAperçu :")
    print(df_warehouses.head(10))

    print("\nNombre de WarehouseID uniques :",
        df_warehouses["WarehouseID"].nunique())

    print("Identifiant minimum :",
        df_warehouses["WarehouseID"].min())

    print("Identifiant maximum :",
        df_warehouses["WarehouseID"].max())

    print("\nValeurs NULL :")
    print(df_warehouses.isnull().sum())

    print("\nDoublons WarehouseID :",
        df_warehouses["WarehouseID"].duplicated().sum())

    print("\nCapacité minimale :",
        df_warehouses["Capacity"].min())

    print("Capacité maximale :",
        df_warehouses["Capacity"].max())

    print("\nCapacités invalides :",
        (~df_warehouses["Capacity"].gt(0)).sum())

    print("\nCityID invalides :",
        (~df_warehouses["CityID"].isin(df_cities["CityID"])).sum())

    print("\nLongueur maximale des noms :",
        df_warehouses["WarehouseName"].str.len().max())

    
    # Générer les clients
    df_customers = generate_customers(df_cities)

    print("\n--- TEST GENERATION DES CLIENTS ---")
    print(f"Nombre de clients : {len(df_customers)}")
    print(f"Identifiants uniques : {df_customers['CustomerID'].nunique()}")
    print(f"Prénoms manquants : {df_customers['FirstName'].isna().sum()}")
    print(f"Noms manquants : {df_customers['LastName'].isna().sum()}")
    print(f"Dates de naissance manquantes : {df_customers['BirthDate'].isna().sum()}")

    print(f"Villes inexistantes : {(
        ~df_customers['CityID'].isin(df_cities['CityID'])
    ).sum()}")

    print(f"Dates incohérentes : {(
        df_customers['BirthDate'].notna() &
        (df_customers['BirthDate'] > df_customers['RegistrationDate'])
    ).sum()}")

    # Vérifier l'âge minimum des clients à l'inscription
    customers_with_birthdate = df_customers[
        df_customers["BirthDate"].notna()
    ].copy()

    age_invalide = sum(
        (
            registration.year - birth.year < 18
        ) or (
            registration.year - birth.year == 18
            and (registration.month, registration.day)
            < (birth.month, birth.day)
        )
        for birth, registration in zip(
            customers_with_birthdate["BirthDate"],
            customers_with_birthdate["RegistrationDate"]
        )
    )

    print(f"Clients âgés de moins de 18 ans : {age_invalide}")

    print("\nRépartition par segment :")
    print(df_customers["CustomerSegment"].value_counts(dropna=False))

    print("\nAperçu des clients :")
    print(df_customers.head(10))
    '''