# Starts a local MySQL 8.4 server without a Windows service: data in the user profile,
# root without a password, reachable only from this computer (127.0.0.1).
# Usage: powershell -ExecutionPolicy Bypass -File scripts\paleisti-mysql.ps1
# Kept ASCII-only: Windows PowerShell 5.1 reads BOM-less UTF-8 as ANSI and breaks on non-ASCII text.
param(
    [string]$MySqlKatalogas = "C:\Program Files\MySQL\MySQL Server 8.4",
    [string]$Duomenys = (Join-Path $env:LOCALAPPDATA "MySQL\gks-data"),
    [int]$Prievadas = 3306
)

$mysqld = Join-Path $MySqlKatalogas "bin\mysqld.exe"
if (-not (Test-Path $mysqld)) {
    throw "$mysqld not found. Install MySQL Server 8.4 or pass -MySqlKatalogas."
}

if (-not (Test-Path $Duomenys)) {
    New-Item -ItemType Directory -Force (Split-Path $Duomenys) | Out-Null
    & $mysqld --no-defaults --initialize-insecure --basedir="$MySqlKatalogas" --datadir="$Duomenys" --console
}

Write-Host "MySQL listens on 127.0.0.1:$Prievadas (root, no password). Stop with Ctrl+C."
& $mysqld --no-defaults --basedir="$MySqlKatalogas" --datadir="$Duomenys" --port=$Prievadas `
    --bind-address=127.0.0.1 --mysqlx=OFF --console
