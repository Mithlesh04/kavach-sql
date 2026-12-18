# Builds and runs sqlite's native checks (packages/sqlite/tests/native) on
# Windows. C runs only natively, so `kavach test` can't run them yet.
#
#   powershell -File scripts/test-sqlite.ps1 -LibDir E:\sqlite
#
# LibDir (or SQLITE_LIB_DIR) is a folder holding sqlite3.lib, built as
# packages/sqlite/tests/native/README.md shows. The checks build and run
# there. Kavach names the kavach to use (default: kavach on PATH).
param(
    [string]$LibDir = $env:SQLITE_LIB_DIR,
    [string]$Kavach = "kavach"
)
$ErrorActionPreference = "Stop"
if (-not $LibDir -or -not (Test-Path (Join-Path $LibDir "sqlite3.lib"))) {
    Write-Error "Give -LibDir (or SQLITE_LIB_DIR): a folder with sqlite3.lib, built as packages/sqlite/tests/native/README.md shows"
    exit 1
}
$root = Split-Path -Parent $PSScriptRoot
$main = Join-Path $root "packages/sqlite/tests/native/src/main.kav"
$exe = Join-Path $LibDir "native-tests.exe"
Push-Location $LibDir
try {
    & $Kavach build $main -o $exe
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & $exe
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
