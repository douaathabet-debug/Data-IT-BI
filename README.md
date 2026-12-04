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
- PostgreSQL, pgAdmin et psql : stockage des données.
- Apache Hop : pipelines ETL et chargement Bronze.
- dbt : transformations ELT en SQL et contrôle de qualité.
- Docker : exécution de dbt.
- Apache Hop Workflow : orchestration du pipeline (lancé par un script PowerShell).
- Power BI et DAX : visualisation et analyse décisionnelle.
- GitHub : gestion du code source.

## 5. Architecture du projet

Le projet repose sur une architecture Medallion composée de trois couches :

- Bronze : données brutes (`bronze.salaries_raw_tool`).
- Silver : données nettoyées par dbt (`silver.salaries_elt`).
- Gold : modèle en étoile.

Le Data Warehouse contient quatre tables de dimensions et une table de faits.

### Flux des données

Le projet met en œuvre deux approches :

- ETL (Apache Hop) : les données sont nettoyées avant leur chargement dans `silver.salaries_etl_hop`.
- ELT (dbt) : les données brutes sont chargées en Bronze puis transformées dans PostgreSQL (`silver.salaries_elt`), qui alimente la couche Gold.

Les deux tables Silver contiennent les mêmes 565 lignes.

```mermaid
flowchart LR
    CSV[ds_salaries.csv] -->|ETL Apache Hop| H[(Silver ETL<br/>565 lignes)]
    CSV -->|Apache Hop| B[(Bronze<br/>607 lignes)]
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
- Docker Desktop (démarré)
- Power BI Desktop
- Apache Hop 2.20 et Java 21 : décompresser Hop dans `%USERPROFILE%\tools\hop` (ou définir `HOP_HOME`) et le JDK 21 dans `%USERPROFILE%\tools` (ou définir `HOP_JAVA_HOME`)

### 1. Récupérer le projet

    git clone https://github.com/douaathabet-debug/Data-IT-BI.git
    cd Data-IT-BI

### 2. Configurer la connexion

Créer le fichier `docker/.env` (non versionné) :

    DB_HOST=host.docker.internal
    DB_PORT=5432
    DB_NAME=jobmarket_dw
    DB_USER=postgres
    DB_PASSWORD=votre_mot_de_passe

### 3. Construire l'image dbt

    docker compose -f docker/docker-compose.yml build

### 4. Lancer le pipeline

Depuis PowerShell, à la racine du projet :

    powershell -ExecutionPolicy RemoteSigned -File .\run_pipeline.ps1

Le script crée la base et les schémas s'ils n'existent pas.

### 5. Tableau de bord

Ouvrir `Dashboard_Data_IT.pbix` dans Power BI Desktop et actualiser.

![Tableau de bord Power BI](images/dashboard.png)

## 7. Orchestration

Le workflow Apache Hop `etl/pipeline_bi.hwf` enchaîne les étapes et s'arrête à la première erreur :

![Workflow Apache Hop exécuté avec succès](images/workflow_hop.png)

1. Préparation des schémas et des tables.
2. ETL : `pipelines/etl_salaries.hpl`.
3. Bronze : `pipelines/bronze_load.hpl`.
4. Silver : transformation dbt (`salaries_elt`).
5. Gold : modèle en étoile (`create_dw.sql`, `populate_dw.sql`).
6. Contrôle de qualité : test dbt (`controle_qualite`).

`run_pipeline.ps1` prépare la connexion à partir de `docker/.env` et lance ce workflow. Le lancement est manuel : il n'y a pas de planification automatique.

Pour voir le workflow dans l'interface graphique : lancer d'abord `run_pipeline.ps1` une fois (il crée le projet Hop et la connexion), ouvrir `hop-gui.bat`, choisir le projet `jobmarket_etl`, puis ouvrir `pipeline_bi.hwf`. La connexion locale (`etl/metadata/rdbms/`) contient le mot de passe : elle est ignorée par Git.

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
