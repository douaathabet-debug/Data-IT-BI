# ETL Apache Hop : CSV -> nettoyage -> silver.salaries_etl_hop
# Appele par run_pipeline.ps1
param([string]$Database, [hashtable]$Config)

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
        hostname = "localhost"; port = $Config["DB_PORT"]; databaseName = $Database
        username = $Config["DB_USER"]; password = $Config["DB_PASSWORD"]; attributes = @{}
    } }
} | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText($connFile, $connection)

try {
    Push-Location $hopHome
    $list = cmd /c ".\hop-conf.bat --projects-list" | Out-String
    if ($list -notmatch "jobmarket_etl") {
        cmd /c ".\hop-conf.bat --project=jobmarket_etl --project-create --project-home=`"$project`"" | Out-Null
    }
    $log = cmd /c ".\hop-run.bat --project=jobmarket_etl --runconfig=local --file=`"$project\pipelines\etl_salaries.hpl`" 2>&1"
    $code = $LASTEXITCODE
    $log | Where-Object { $_ -match "Finished processing|ERROR" } | ForEach-Object { Write-Host $_ }
}
finally {
    Pop-Location
    Remove-Item $connFile -ErrorAction SilentlyContinue
}
exit $code
