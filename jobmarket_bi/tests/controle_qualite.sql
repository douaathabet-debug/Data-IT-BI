-- Test 1 : verifier les salaires invalides
SELECT 'Salaire invalide' AS erreur
FROM silver.salaries_elt
WHERE salary_in_usd <= 0
   OR salary_in_usd IS NULL

UNION ALL

-- Test 2 : verifier les valeurs manquantes
SELECT 'Valeur manquante' AS erreur
FROM silver.salaries_elt
WHERE job_title IS NULL
   OR experience_level IS NULL
   OR work_year IS NULL

UNION ALL

-- Test 3 : verifier le mode de travail
SELECT 'Mode de travail invalide' AS erreur
FROM silver.salaries_elt
WHERE remote_ratio NOT IN (0, 50, 100)
   OR remote_ratio IS NULL

UNION ALL

-- Test 4 : verifier le nombre de faits
SELECT 'Nombre de faits incorrect' AS erreur
WHERE
    (SELECT COUNT(*) FROM gold.fact_salaires)
    <>
    (SELECT COUNT(*) FROM silver.salaries_elt)