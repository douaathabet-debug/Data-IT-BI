# Lance le workflow Apache Hop etl/pipeline_bi.hwf (ETL puis ELT)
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

$hopHome = if ($env:HOP_HOME) { $env:HOP_HOME } else { "$env:USERPROFILE\tools\hop" }
if (-not (Test-Path "$hopHome\hop-run.bat")) { Write-Host "Apache Hop introuvable (variable HOP_HOME)" -ForegroundColor Red; exit 1 }
if (-not $env:HOP_JAVA_HOME) {
    $jdk = Get-ChildItem "$env:USERPROFILE\tools\jdk-21*" -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($jdk) { $env:HOP_JAVA_HOME = $jdk.FullName }
}

$project = "$PSScriptRoot\etl"
$connDir = "$project\metadata\rdbms"
$connFile = "$connDir\jobmarket.json"
New-Item -ItemType Directory -Force $connDir | Out-Null

# Connexion generee depuis docker\.env, supprimee apres l'execution
$connection = @{
    name = "jobmarket"
    rdbms = @{ POSTGRESQL = @{
        pluginId = "POSTGRESQL"; pluginName = "PostgreSQL"; accessType = 0
        hostname = "localhost"; port = $config["DB_PORT"]; databaseName = $Database
        username = $config["DB_USER"]; password = $config["DB_PASSWORD"]; attributes = @{}
    } }
} | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($connFile, $connection)

try {
    $exists = & $psql -h localhost -p $config["DB_PORT"] -U $config["DB_USER"] -w -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$Database'"
    if (-not $exists) { & $psql -h localhost -p $config["DB_PORT"] -U $config["DB_USER"] -w -d postgres -c "CREATE DATABASE $Database" }

    Push-Location $hopHome
    $list = cmd /c ".\hop-conf.bat --projects-list" | Out-String
    if ($list -notmatch "jobmarket_etl") {
        cmd /c ".\hop-conf.bat --project=jobmarket_etl --project-create --project-home=`"$project`"" | Out-Null
    }
    cmd /c ".\hop-run.bat --project=jobmarket_etl --runconfig=local --parameters=DB_NAME=$Database --file=`"$project\pipeline_bi.hwf`" 2>&1" |
        Where-Object { $_ -match "Finished action|Starting action|Finished processing|ERROR|PASS=|Workflow execution finished" } | ForEach-Object { Write-Host $_ }
    $code = $LASTEXITCODE
    Pop-Location
}
finally {
    Remove-Item $connFile -ErrorAction SilentlyContinue
    $env:PGPASSWORD = $null
}
if ($code -eq 0) { Write-Host "OK : pipeline termine" -ForegroundColor Green } else { Write-Host "ECHEC : pipeline (code $code)" -ForegroundColor Red }
exit $code
