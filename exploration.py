import pandas as pd

# Charger le dataset
df = pd.read_csv("ds_salaries.csv")

# Afficher les 5 premières lignes
print("Premieres lignes :")
print(df.head())

# Nombre de lignes et de colonnes
print("\nDimensions du dataset :")
print(df.shape)

# Afficher les colonnes
print("\nColonnes :")
print(df.columns)

# Verifier les valeurs manquantes
print("\nValeurs manquantes :")
print(df.isnull().sum())

# Verifier les doublons
print("\nNombre de doublons :")
print(df.drop(columns=["Unnamed: 0"], errors="ignore").duplicated().sum())

# Statistiques des salaires
print("\nStatistiques des salaires :")
print(df["salary_in_usd"].describe())