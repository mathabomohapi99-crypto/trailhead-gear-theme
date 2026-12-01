# Runs graphql/storefront-mock-shop.graphql against mock.shop (Storefront API, no token needed).
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$body = @{ query = (Get-Content (Join-Path $root 'graphql\storefront-mock-shop.graphql') -Raw) } | ConvertTo-Json
Invoke-RestMethod -Uri 'https://mock.shop/api' -Method Post -ContentType 'application/json' -Body $body | ConvertTo-Json -Depth 8