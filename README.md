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

- Python et Pandas : exploration et nettoyage.
- PostgreSQL et pgAdmin : stockage des données.
- dbt : transformations ELT et tests de qualité.
- Docker : conteneurisation.
- Apache Airflow : orchestration du pipeline.
- Power BI et DAX : visualisation et analyse décisionnelle.
- GitHub : gestion du code source.

## 5. Architecture du projet

Le projet repose sur une architecture Medallion composée de trois couches :

- Bronze : données brutes.
- Silver : données nettoyées par ETL et ELT.
- Gold : données structurées dans un modèle en étoile.

Le Data Warehouse contient quatre tables de dimensions et une table de faits.

## 6. Installation et exécution

### Prérequis

Installer Python, PostgreSQL, Docker Desktop et Power BI Desktop.

Installer les bibliothèques Python :

`python -m pip install pandas sqlalchemy pg8000`

Créer la base PostgreSQL `jobmarket_dw` et les schémas `bronze`, `silver` et `gold`.

Dans le dossier airflow, créer un fichier `.env` contenant les variables DB_HOST, DB_PORT, DB_NAME, DB_USER et DB_PASSWORD.

Pour Docker, utiliser `host.docker.internal` comme DB_HOST.

Configurer le profil dbt dans `airflow/dbt_config/profiles.yml` en utilisant les variables d'environnement.

Depuis le dossier airflow, exécuter :

`docker compose up -d --build`

Accéder à Apache Airflow :

http://localhost:8080

Activer et déclencher le DAG `jobmarket_pipeline`.

Ouvrir ensuite `Dashboard_Data_IT.pbix` dans Power BI Desktop et actualiser les données depuis PostgreSQL.

## 7. Automatisation

Le pipeline Airflow contient cinq tâches :

1. Extraction et nettoyage.
2. Chargement dans PostgreSQL.
3. Transformation avec dbt.
4. Alimentation du Data Warehouse.
5. Contrôle de qualité.

Les cinq tâches ont été exécutées avec succès.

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