-- Dimension Temps
CREATE TABLE IF NOT EXISTS gold.dim_temps (
    id_temps SERIAL PRIMARY KEY,
    annee INTEGER NOT NULL UNIQUE
);

-- Dimension Metier
CREATE TABLE IF NOT EXISTS gold.dim_metier (
    id_metier SERIAL PRIMARY KEY,
    job_title TEXT NOT NULL UNIQUE
);

-- Dimension Entreprise
CREATE TABLE IF NOT EXISTS gold.dim_entreprise (
    id_entreprise SERIAL PRIMARY KEY,
    company_location TEXT NOT NULL,
    company_size TEXT NOT NULL,
    UNIQUE (company_location, company_size)
);

-- Dimension Profil
CREATE TABLE IF NOT EXISTS gold.dim_profil (
    id_profil SERIAL PRIMARY KEY,
    experience_level TEXT NOT NULL,
    employment_type TEXT NOT NULL,
    employee_residence TEXT NOT NULL,
    remote_ratio INTEGER NOT NULL,
    work_mode TEXT NOT NULL,
    UNIQUE (
        experience_level,
        employment_type,
        employee_residence,
        remote_ratio,
        work_mode
    )
);

-- Table de faits
CREATE TABLE IF NOT EXISTS gold.fact_salaires (
    id_salaire SERIAL PRIMARY KEY,

    id_temps INTEGER NOT NULL
        REFERENCES gold.dim_temps(id_temps),

    id_metier INTEGER NOT NULL
        REFERENCES gold.dim_metier(id_metier),

    id_entreprise INTEGER NOT NULL
        REFERENCES gold.dim_entreprise(id_entreprise),

    id_profil INTEGER NOT NULL
        REFERENCES gold.dim_profil(id_profil),

    salary BIGINT NOT NULL,
    salary_currency TEXT NOT NULL,
    salary_in_usd BIGINT NOT NULL
        CHECK (salary_in_usd > 0)
);