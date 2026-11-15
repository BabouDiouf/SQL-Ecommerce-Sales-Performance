from pathlib import Path


def export_dataframes_to_csv(dataframes, output_dir):
    """Exporter les DataFrames au format CSV."""

    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    for table_name, df in dataframes.items():

        if df.empty:
            raise ValueError(
                f"Le DataFrame {table_name} est vide."
            )

        file_path = output_dir / f"{table_name}.csv"

        df.to_csv(
            file_path,
            index=False,
            encoding="utf-8-sig"
        )

        if not file_path.exists():
            raise FileNotFoundError(
                f"Le fichier {file_path} n'a pas été créé."
            )

        print(
            f"{table_name}.csv : "
            f"{len(df)} lignes exportées"
        )

    print(f"\nExport terminé. Dossier : {output_dir}")