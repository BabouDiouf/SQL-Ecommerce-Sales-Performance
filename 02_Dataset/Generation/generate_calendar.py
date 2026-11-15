import pandas as pd
from datetime import date, timedelta
from config import TABLE_SIZES


def generate_dim_date():
    """Générer la dimension calendrier."""

    target_size = TABLE_SIZES["DimDate"]

    start_date = date(2021, 1, 1)
    end_date = date(2026, 12, 31)

    dates = [
        start_date + timedelta(days=i)
        for i in range((end_date - start_date).days + 1)
    ]

    calendar_data = []

    for current_date in dates:
        iso_calendar = current_date.isocalendar()

        calendar_data.append({
            "DateKey": int(current_date.strftime("%Y%m%d")),
            "FullDate": current_date,
            "Day": current_date.day,
            "Month": current_date.month,
            "MonthName": current_date.strftime("%B"),
            "Quarter": (current_date.month - 1) // 3 + 1,
            "Year": current_date.year,
            "WeekNumber": iso_calendar.week,
            "IsWeekend": int(current_date.weekday() >= 5)
        })

    df_dim_date = pd.DataFrame(calendar_data)

    # Contrôles qualité
    expected_columns = [
        "DateKey",
        "FullDate",
        "Day",
        "Month",
        "MonthName",
        "Quarter",
        "Year",
        "WeekNumber",
        "IsWeekend"
    ]

    if len(df_dim_date) != target_size:
        raise ValueError("Le nombre de lignes de DimDate est incorrect.")

    if list(df_dim_date.columns) != expected_columns:
        raise ValueError("Les colonnes générées sont incorrectes.")

    if df_dim_date.isnull().any().any():
        raise ValueError("Des valeurs manquantes ont été détectées.")

    if df_dim_date["DateKey"].duplicated().any():
        raise ValueError("Des DateKey en double ont été détectés.")

    if df_dim_date["FullDate"].duplicated().any():
        raise ValueError("Des dates en double ont été détectées.")

    if df_dim_date["DateKey"].tolist() != [
        int(current_date.strftime("%Y%m%d"))
        for current_date in dates
    ]:
        raise ValueError("Les DateKey sont incorrects.")

    if df_dim_date["FullDate"].min() != start_date:
        raise ValueError("La date minimale est incorrecte.")

    if df_dim_date["FullDate"].max() != end_date:
        raise ValueError("La date maximale est incorrecte.")

    if not df_dim_date["Month"].between(1, 12).all():
        raise ValueError("Des numéros de mois incorrects ont été détectés.")

    if not df_dim_date["Quarter"].between(1, 4).all():
        raise ValueError("Des trimestres incorrects ont été détectés.")

    if not df_dim_date["Day"].between(1, 31).all():
        raise ValueError("Des jours incorrects ont été détectés.")

    if not df_dim_date["WeekNumber"].between(1, 53).all():
        raise ValueError("Des numéros de semaine incorrects ont été détectés.")

    if not df_dim_date["IsWeekend"].isin([0, 1]).all():
        raise ValueError("Des valeurs IsWeekend incorrectes ont été détectées.")

    if not pd.api.types.is_integer_dtype(df_dim_date["DateKey"]):
        raise ValueError("Le type de DateKey est incorrect.")

    # Vérifier les noms des mois en anglais
    expected_month_names = [
        "January", "February", "March", "April",
        "May", "June", "July", "August",
        "September", "October", "November", "December"
    ]

    if not df_dim_date["MonthName"].isin(expected_month_names).all():
        raise ValueError("Les noms des mois ne sont pas en anglais.")

    # Vérifier la cohérence des trimestres
    expected_quarters = (df_dim_date["Month"] - 1) // 3 + 1

    if not df_dim_date["Quarter"].equals(expected_quarters):
        raise ValueError("Les trimestres ne correspondent pas aux mois.")

    # Vérifier les week-ends
    expected_weekends = df_dim_date["FullDate"].apply(
        lambda d: int(d.weekday() >= 5)
    )

    if not df_dim_date["IsWeekend"].equals(expected_weekends):
        raise ValueError("Les indicateurs de week-end sont incorrects.")

    return df_dim_date