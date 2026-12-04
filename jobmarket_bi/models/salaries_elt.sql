
{{ config(materialized='table') }}

SELECT DISTINCT

    work_year,
    
    CASE experience_level
        WHEN 'EN' THEN 'Junior'
        WHEN 'MI' THEN 'Intermediate'
        WHEN 'SE' THEN 'Senior'
        WHEN 'EX' THEN 'Executive'
        ELSE experience_level
    END AS experience_level,

    CASE employment_type
        WHEN 'FT' THEN 'Full-time'
        WHEN 'PT' THEN 'Part-time'
        WHEN 'CT' THEN 'Contract'
        WHEN 'FL' THEN 'Freelance'
        ELSE employment_type
    END AS employment_type,

    job_title,
    salary,
    salary_currency,
    salary_in_usd,
    employee_residence,
    remote_ratio,
    company_location,

    CASE company_size
        WHEN 'S' THEN 'Small'
        WHEN 'M' THEN 'Medium'
        WHEN 'L' THEN 'Large'
        ELSE company_size
    END AS company_size,

    CASE remote_ratio
        WHEN 0 THEN 'On-site'
        WHEN 50 THEN 'Hybrid'
        WHEN 100 THEN 'Remote'
    END AS work_mode

FROM bronze.salaries_raw_tool

WHERE salary_in_usd > 0
AND work_year IS NOT NULL
AND experience_level IS NOT NULL
AND employment_type IS NOT NULL
AND job_title IS NOT NULL
AND salary IS NOT NULL
AND salary_currency IS NOT NULL
AND employee_residence IS NOT NULL
AND remote_ratio IS NOT NULL
AND company_location IS NOT NULL
AND company_size IS NOT NULL
