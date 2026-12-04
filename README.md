# Analyse du marché de l'emploi Data & IT

## 1. Présentation du projet

Ce projet Business Intelligence a pour objectif d'analyser les salaires, les métiers et les modes de travail dans le domaine Data et IT entre 2020 et 2022.

## 2. Problématique

Comment exploiter les données salariales pour identifier les métiers les mieux rémunérés et étudier les différences de salaire selon l'expérience, le pays et le mode de travail ?

## 3. Source des données

Dataset : Data Science Job Salaries — Kaggle.

https://www.kaggle.com/datasets/ruchi798/data-science-job-salaries

- Données initiales : 607 observations.
- Données après nettoyage : 565 observations.
- Nombre de métiers : 50.

## 4. Technologies utilisées

- Power Query (Power BI) : exploration des données.
- PostgreSQL, pgAdmin et psql : chargement et stockage des données.
- dbt : transformations ELT en SQL et contrôle de qualité.
- Docker : exécution de dbt.
- Power BI et DAX : visualisation et analyse décisionnelle.
- GitHub : gestion du code source.

## 5. Architecture du projet

Le projet repose sur une architecture Medallion composée de trois couches :

- Bronze : données brutes (`bronze.salaries_raw_tool`).
- Silver : données nettoyées par dbt (`silver.salaries_elt`).
- Gold : modèle en étoile.

Le Data Warehouse contient quatre tables de dimensions et une table de faits.

### Flux des données

```mermaid
flowchart LR
    CSV[ds_salaries.csv] -->|psql| B[(Bronze<br/>607 lignes)]
    B -->|dbt| S[(Silver<br/>565 lignes)]
    S -->|SQL| G[(Gold<br/>modèle en étoile)]
    G --> P[Power BI]
    CSV -.->|exploration| Q[Power Query]
```

### Modèle en étoile

```mermaid
erDiagram
    dim_temps ||--o{ fact_salaires : id_temps
    dim_metier ||--o{ fact_salaires : id_metier
    dim_entreprise ||--o{ fact_salaires : id_entreprise
    dim_profil ||--o{ fact_salaires : id_profil
    dim_temps {
        int id_temps PK
        int annee
    }
    dim_metier {
        int id_metier PK
        text job_title
    }
    dim_entreprise {
        int id_entreprise PK
        text company_location
        text company_size
    }
    dim_profil {
        int id_profil PK
        text experience_level
        text employment_type
        text employee_residence
        int remote_ratio
        text work_mode
    }
    fact_salaires {
        int id_salaire PK
        int id_temps FK
        int id_metier FK
        int id_entreprise FK
        int id_profil FK
        bigint salary
        text salary_currency
        bigint salary_in_usd
    }
```

### Nettoyage et qualité

Nettoyage (dbt) : suppression de la colonne index et des doublons (607 → 565), exclusion des valeurs manquantes et des salaires non positifs, libellés explicites et ajout de `work_mode`.

Contrôles (`controle_qualite`) : salaires valides, champs obligatoires renseignés, mode de travail valide, même nombre de lignes entre Silver et la table de faits.

## 6. Installation et exécution

### Prérequis

- Git
- PostgreSQL (avec `psql`) et pgAdmin
- Docker Desktop
- Power BI Desktop

Sous Windows, si `psql` n'est pas reconnu, ajouter le dossier `bin` de PostgreSQL au PATH (par exemple `C:\Program Files\PostgreSQL\17\bin`).

### 1. Récupérer le projet

    git clone https://github.com/douaathabet-debug/Data-IT-BI.git
    cd Data-IT-BI

### 2. Créer la base et les schémas

    psql -h localhost -U postgres -c "CREATE DATABASE jobmarket_dw"
    psql -h localhost -U postgres -d jobmarket_dw -c "CREATE SCHEMA bronze; CREATE SCHEMA silver; CREATE SCHEMA gold;"

### 3. Configurer la connexion

Créer le fichier `airflow/.env` (non versionné) :

    DB_HOST=host.docker.internal
    DB_PORT=5432
    DB_NAME=jobmarket_dw
    DB_USER=postgres
    DB_PASSWORD=votre_mot_de_passe

### 4. Construire l'image Docker (dbt)

Démarrer Docker Desktop, puis :

    docker compose -f airflow/docker-compose.yml build

## 7. Étapes du pipeline

Les étapes sont lancées manuellement, dans cet ordre, depuis la racine du projet.

1. Bronze :

       psql -h localhost -U postgres -d jobmarket_dw -v ON_ERROR_STOP=1 -f load_bronze.sql

2. Silver :

       docker compose -f airflow/docker-compose.yml run --rm --no-deps --entrypoint /home/airflow/bi-venv/bin/dbt airflow run --select salaries_elt --project-dir /opt/project/jobmarket_bi --profiles-dir /opt/project/airflow/dbt_config

3. Gold :

       psql -h localhost -U postgres -d jobmarket_dw -v ON_ERROR_STOP=1 -f create_dw.sql -f populate_dw.sql

4. Contrôle de qualité :

       docker compose -f airflow/docker-compose.yml run --rm --no-deps --entrypoint /home/airflow/bi-venv/bin/dbt airflow test --select controle_qualite --project-dir /opt/project/jobmarket_bi --profiles-dir /opt/project/airflow/dbt_config

5. Ouvrir `Dashboard_Data_IT.pbix` et actualiser.

## 8. Principaux résultats

- Salaire moyen : environ 110 610 USD.
- Salaire médian : 100 000 USD.
- Salaire maximum : 600 000 USD.
- Télétravail complet : 61,24 % des observations.
- Les profils expérimentés présentent des salaires moyens plus élevés.
- Le salaire moyen observé augmente entre 2020 et 2022.

## 9. Recommandations

Les résultats peuvent aider les candidats à identifier les métiers les mieux rémunérés et les entreprises à comparer leurs pratiques salariales.

Les résultats restent limités aux observations du dataset et ne représentent pas l'intégralité du marché mondial de l'emploi.

## 10. Conclusion

Ce projet permet de mettre en pratique les différentes étapes d'un processus Business Intelligence, depuis la collecte et la transformation des données jusqu'à leur visualisation dans un tableau de bord interactif.
