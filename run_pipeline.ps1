# Orchestration : ETL (Hop) puis ELT Bronze -> Silver -> Gold -> Controle qualite
# Usage : .\run_pipeline.ps1   (option : -Database autre_base)
param([string]$Database = "")

Set-Location $PSScriptRoot
$envFile = "docker\.env"
if (-not (Test-Path $envFile)) { Write-Error "Fichier $envFile introuvable (voir README)"; exit 1 }

$config = @{}
Get-Content $envFile | Where-Object { $_ -match '^\s*([A-Z_]+)\s*=\s*(.*)$' } | ForEach-Object {
    $config[$Matches[1]] = $Matches[2].Trim().Trim('"').Trim("'")
}
if (-not $Database) { $Database = $config["DB_NAME"] }
$env:PGPASSWORD = $config["DB_PASSWORD"]
$env:PGCLIENTENCODING = "UTF8"

$psql = (Get-Command psql -ErrorAction SilentlyContinue).Source
if (-not $psql) {
    $psql = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" | Sort-Object FullName | Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $psql) { Write-Error "psql introuvable"; exit 1 }
$conn = @("-h", "localhost", "-p", $config["DB_PORT"], "-U", $config["DB_USER"], "-w", "-q", "-v", "ON_ERROR_STOP=1")

function Assert-Step($name) {
    if ($LASTEXITCODE -ne 0) { Write-Host "ECHEC : $name" -ForegroundColor Red; $env:PGPASSWORD = $null; exit 1 }
    Write-Host "OK : $name" -ForegroundColor Green
}

function Invoke-Dbt {
    docker compose -f docker\docker-compose.yml run --rm -e "DB_NAME=$Database" dbt @args
}

$exists = & $psql @conn -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$Database'"
if (-not $exists) { & $psql @conn -d postgres -c "CREATE DATABASE $Database" }
Assert-Step "base de donnees"

& $psql @conn -d $Database -c "SET client_min_messages = warning" -c "CREATE SCHEMA IF NOT EXISTS bronze; CREATE SCHEMA IF NOT EXISTS silver; CREATE SCHEMA IF NOT EXISTS gold;"
Assert-Step "schemas"

& $psql @conn -d $Database -c "SET client_min_messages = warning" -f etl\create_table.sql
Assert-Step "table ETL"

& .\run_etl.ps1 -Database $Database -Config $config
Assert-Step "ETL (Apache Hop)"

& $psql @conn -d $Database -f load_bronze.sql
Assert-Step "1. Bronze"

Invoke-Dbt run --select salaries_elt
Assert-Step "2. Silver (dbt)"

& $psql @conn -d $Database -f create_dw.sql -f populate_dw.sql
Assert-Step "3. Gold"

Invoke-Dbt test --select controle_qualite
Assert-Step "4. Controle qualite"

& $psql @conn -d $Database -tAc "SELECT 'Lignes - Bronze: ' || (SELECT count(*) FROM bronze.salaries_raw_tool) || ', Silver: ' || (SELECT count(*) FROM silver.salaries_elt) || ', Faits: ' || (SELECT count(*) FROM gold.fact_salaires)"
$env:PGPASSWORD = $null
