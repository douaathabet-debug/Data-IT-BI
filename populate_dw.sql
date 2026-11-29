BEGIN;

TRUNCATE TABLE
    gold.fact_salaires,
    gold.dim_temps,
    gold.dim_metier,
    gold.dim_entreprise,
    gold.dim_profil
RESTART IDENTITY;

-- Remplir la dimension Temps
INSERT INTO gold.dim_temps (annee)
SELECT DISTINCT work_year
FROM silver.salaries_elt;

-- Remplir la dimension Metier
INSERT INTO gold.dim_metier (job_title)
SELECT DISTINCT job_title
FROM silver.salaries_elt;

-- Remplir la dimension Entreprise
INSERT INTO gold.dim_entreprise (
    company_location, company_size
)
SELECT DISTINCT company_location, company_size
FROM silver.salaries_elt;

-- Remplir la dimension Profil
INSERT INTO gold.dim_profil (
    experience_level,
    employment_type,
    employee_residence,
    remote_ratio,
    work_mode
)
SELECT DISTINCT
    experience_level,
    employment_type,
    employee_residence,
    remote_ratio,
    work_mode
FROM silver.salaries_elt;

-- Remplir la table de faits
INSERT INTO gold.fact_salaires (
    id_temps,
    id_metier,
    id_entreprise,
    id_profil,
    salary,
    salary_currency,
    salary_in_usd
)
SELECT
    t.id_temps,
    m.id_metier,
    e.id_entreprise,
    p.id_profil,
    s.salary,
    s.salary_currency,
    s.salary_in_usd
FROM silver.salaries_elt s

JOIN gold.dim_temps t
    ON s.work_year = t.annee

JOIN gold.dim_metier m
    ON s.job_title = m.job_title

JOIN gold.dim_entreprise e
    ON s.company_location = e.company_location
    AND s.company_size = e.company_size

JOIN gold.dim_profil p
    ON s.experience_level = p.experience_level
    AND s.employment_type = p.employment_type
    AND s.employee_residence = p.employee_residence
    AND s.remote_ratio = p.remote_ratio
    AND s.work_mode = p.work_mode;

COMMIT;