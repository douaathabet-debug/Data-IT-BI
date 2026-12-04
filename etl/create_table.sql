CREATE TABLE IF NOT EXISTS silver.salaries_etl_hop (
    work_year int, experience_level text, employment_type text, job_title text,
    salary bigint, salary_currency text, salary_in_usd bigint, employee_residence text,
    remote_ratio int, company_location text, company_size text, work_mode text
);
