-- Chargement Bronze (a lancer avec psql depuis la racine du projet)
CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.salaries_raw_tool (
    idx int, work_year int, experience_level text, employment_type text,
    job_title text, salary bigint, salary_currency text, salary_in_usd bigint,
    employee_residence text, remote_ratio int, company_location text, company_size text
);

BEGIN;
TRUNCATE TABLE bronze.salaries_raw_tool;
\copy bronze.salaries_raw_tool FROM 'ds_salaries.csv' WITH (FORMAT csv, HEADER true)
COMMIT;
