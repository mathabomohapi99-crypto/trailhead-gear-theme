# Copies one operation (-Operation) or one variables file (-Variables) to the clipboard, ready to paste into GraphiQL.
# A variables file in graphql/local (real ids) wins over the committed one (placeholders).
param([string]$Operation, [string]$Variables)
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
if ($Operation) {
  $text = Get-Content (Join-Path $root 'graphql\queries.graphql') -Raw
  $m = [regex]::Match($text, "(?s)# ==== $Operation ====(.*?)(?=# ==== |\z)")
  if (-not $m.Success) { throw "No operation named $Operation" }
  $m.Groups[1].Value.Trim() | Set-Clipboard
  Write-Host "Copied operation $Operation. Paste it in GraphiQL's query pane."
}
if ($Variables) {
  $name = if ($Variables.EndsWith('.json')) { $Variables } else { "$Variables.json" }
  $local = Join-Path $root "graphql\local\$name"
  $committed = Join-Path $root "graphql\variables\$name"
  $file = if (Test-Path $local) { $local } else { $committed }
  Get-Content $file -Raw | Set-Clipboard
  Write-Host "Copied variables from $file. Paste them in GraphiQL's variables pane."
}