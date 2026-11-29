import pandas as pd

# 1. EXTRACT
df = pd.read_csv("ds_salaries.csv")

print("Nombre de lignes avant nettoyage :", len(df))

# 2. TRANSFORM

# Supprimer la colonne index inutile
df = df.drop(columns=["Unnamed: 0"], errors="ignore")

# Supprimer les doublons potentiels
df = df.drop_duplicates()

# Supprimer les lignes avec des valeurs manquantes
df = df.dropna()

# Traduire les niveaux d'experience
df["experience_level"] = df["experience_level"].replace({
    "EN": "Junior",
    "MI": "Intermediate",
    "SE": "Senior",
    "EX": "Executive"
})

# Traduire les types de contrat
df["employment_type"] = df["employment_type"].replace({
    "FT": "Full-time",
    "PT": "Part-time",
    "CT": "Contract",
    "FL": "Freelance"
})

# Traduire les tailles des entreprises
df["company_size"] = df["company_size"].replace({
    "S": "Small",
    "M": "Medium",
    "L": "Large"
})

# Ajouter le mode de travail
df["work_mode"] = df["remote_ratio"].map({
    0: "On-site",
    50: "Hybrid",
    100: "Remote"
})

# Garder les salaires positifs
df = df[df["salary_in_usd"] > 0]

# 3. LOAD - Export intermediaire
df.to_csv("salaries_clean.csv", index=False)

print("Nombre de lignes apres nettoyage :", len(df))
print("Nettoyage termine avec succes !")
print("Fichier salaries_clean.csv cree.")