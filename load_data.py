import os
import pandas as pd
from sqlalchemy import create_engine, URL
from getpass import getpass
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

password = os.getenv("DB_PASSWORD")

if password is None:
    password = getpass("Mot de passe PostgreSQL : ")

url = URL.create(
    "postgresql+pg8000",
    username=os.getenv("DB_USER", "postgres"),
    password=password,
    host=os.getenv("DB_HOST", "localhost"),
    port=int(os.getenv("DB_PORT", "5432")),
    database=os.getenv("DB_NAME", "jobmarket_dw")
)

engine = create_engine(url)

raw = pd.read_csv(BASE_DIR / "ds_salaries.csv")
clean = pd.read_csv(BASE_DIR / "salaries_clean.csv")

with engine.begin() as connexion:

    raw.to_sql(
        "salaries_raw",
        connexion,
        schema="bronze",
        if_exists="replace",
        index=False
    )

    clean.to_sql(
        "salaries_etl",
        connexion,
        schema="silver",
        if_exists="replace",
        index=False
    )

print("Bronze :", len(raw), "lignes importees")
print("Silver :", len(clean), "lignes importees")
print("Importation terminee avec succes !")