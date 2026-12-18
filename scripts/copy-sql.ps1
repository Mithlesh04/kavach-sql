# Copies packages/sql (its code, not its tests) into packages/sqlite/vendor/sql,
# and into any other folder given, as decision 0004 says.
# Twin: scripts/copy-sql.sh (keep both in sync).
#
#   powershell -File scripts/copy-sql.ps1
#   powershell -File scripts/copy-sql.ps1 ../kavach-postgres/vendor/sql
#   powershell -File scripts/copy-sql.ps1 -Check
param([switch]$Check, [Parameter(ValueFromRemainingArguments = $true)][string[]]$To = @())
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
$files = @("kavach.toml") + @(Get-ChildItem packages/sql/src -Filter *.kav | Where-Object { $_.Name -notlike "*.test.kav" } | ForEach-Object { "src/$($_.Name)" })
foreach ($t in @("packages/sqlite/vendor/sql") + $To) {
    if ($Check) {
        $there = @()
        if (Test-Path $t) { $there = @(Get-ChildItem $t -Recurse -File) }
        $same = $there.Count -eq $files.Count
        foreach ($f in $files) {
            $copy = Join-Path $t $f
            $same = $same -and (Test-Path $copy) -and ((Get-FileHash $copy).Hash -eq (Get-FileHash (Join-Path packages/sql $f)).Hash)
        }
        if (-not $same) { Write-Output "OLD COPY  $t differs from packages/sql: run scripts/copy-sql"; exit 1 }
    } else {
        if (Test-Path $t) { Remove-Item -Recurse -Force $t }
        New-Item -ItemType Directory -Force (Join-Path $t src) | Out-Null
        foreach ($f in $files) { Copy-Item (Join-Path packages/sql $f) (Join-Path $t $f) }
        Write-Output "copied packages/sql to $t"
    }
}
exit 0
