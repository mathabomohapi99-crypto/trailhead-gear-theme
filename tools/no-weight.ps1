# Reads GraphiQL responses of ProductsWithoutWeight (saved as files) and lists the products that still have no weight.
# Usage: .\tools\no-weight.ps1 graphql\local\page1.json graphql\local\page2.json
param([Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Files)
$missing = @()
foreach ($f in $Files) {
  $j = Get-Content $f -Raw | ConvertFrom-Json
  foreach ($n in $j.data.products.nodes) { if (-not $n.metafield -or -not $n.metafield.value) { $missing += $n.title } }
  "$f : hasNextPage=$($j.data.products.pageInfo.hasNextPage) endCursor=$($j.data.products.pageInfo.endCursor)"
}
if ($missing.Count -eq 0) { 'No product without a weight.' } else { "$($missing.Count) product(s) without a weight:"; $missing }