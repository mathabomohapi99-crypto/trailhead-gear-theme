# Writes what an operation cost into the comment above it in graphql/queries.graphql.
# Usage: .\tools\note-cost.ps1 -Operation ProductsWithoutWeight -Requested 42 -Actual 8 [-ErrorSeen "text"]
param([Parameter(Mandatory)][string]$Operation, [Parameter(Mandatory)]$Requested, [Parameter(Mandatory)]$Actual, [string]$ErrorSeen)
$f = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..')) 'graphql\queries.graphql'
$t = Get-Content $f -Raw
$t = [regex]::Replace($t, "(?s)(# ==== $Operation ====.*?)# COST: [^\r\n]*", ('$1# COST: requested ' + $Requested + ', actual ' + $Actual))
if ($ErrorSeen) { $t = [regex]::Replace($t, "(?s)(# ==== $Operation ====.*?)# ERROR SEEN: [^\r\n]*", ('$1# ERROR SEEN: ' + $ErrorSeen)) }
[IO.File]::WriteAllText($f, $t, (New-Object Text.UTF8Encoding $false))
Write-Host "Noted cost for $Operation"