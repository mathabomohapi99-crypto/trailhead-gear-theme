# Builds the variables files from the warehouse table.
# graphql/variables (committed) use PLACEHOLDER ids. graphql/local (git-ignored) is a copy with the REAL ids from
#   graphql/local/page*.json   (saved ProductsWithoutWeight responses)  and  graphql/local/entries.json (definition and entry ids).
$root = Resolve-Path (Join-Path $PSScriptRoot '..')
$vars = Join-Path $root 'graphql\variables'
$local = Join-Path $root 'graphql\local'
New-Item -ItemType Directory -Force $vars, $local | Out-Null
$utf8 = New-Object Text.UTF8Encoding $false
$inv = [Globalization.CultureInfo]::InvariantCulture

function Slug($t) { ($t.ToUpper() -replace '[^A-Z0-9]+', '_').Trim('_') }
function ProductGid($t) { 'gid://shopify/Product/PRODUCT_ID_' + (Slug $t) }
function WeightJson($v, $u) { '{"value":' + ([double]$v).ToString($inv) + ',"unit":"' + $u + '"}' }
function Mf($title, $key, $type, $value) { [ordered]@{ ownerId = (ProductGid $title); namespace = 'custom'; key = $key; type = $type; value = $value } }
function Save($name, $obj) { [IO.File]::WriteAllText((Join-Path $vars $name), (($obj | ConvertTo-Json -Depth 8) + "`n"), $utf8) }

# the warehouse table: left column = call 1, right column = call 2
$call1 = @(
  @('Ridgeline Rain Jacket', 420, 'grams'), @('Summit Down Jacket', 380, 'grams'), @('Fynbos Fleece', 350, 'grams'),
  @('Karoo Windbreaker', 180, 'grams'), @('Drakensberg Insulated Vest', 260, 'grams'), @('Coastal Softshell', 450, 'grams'),
  @('Basecamp Dome Tent', 3.2, 'kilograms'), @('Ultralight Trail Tent', 1.1, 'kilograms'), @('Family Cabin Tent', 9.5, 'kilograms'),
  @('Bivvy Shelter', 600, 'grams'), @('Storm Tarp', 700, 'grams'), @('Amatola Hiking Boot', 1.3, 'kilograms'),
  @('Trail Runner', 640, 'grams'), @('Otter Approach Shoe', 800, 'grams'), @('Camp Slide', 300, 'grams')
)
$call2 = @(
  @('Daypack 25 L', 750, 'grams'), @('Trek Pack 45 L', 1.6, 'kilograms'), @('Expedition Pack 65 L', 2.1, 'kilograms'),
  @('Hydration Pack 10 L', 450, 'grams'), @('Dry Bag Set', 300, 'grams'), @('Trail Headlamp', 90, 'grams'),
  @('Camp Stove', 400, 'grams'), @('Titanium Spork', 20, 'grams'), @('Trekking Poles', 520, 'grams'),
  @('Sleeping Mat', 480, 'grams'), @('Sleeping Bag -5 C', 1.4, 'kilograms'), @('Water Filter', 110, 'grams'),
  @('Gaiters', 200, 'grams'), @('First Aid Kit', 350, 'grams')
)
$mapTitle = 'Trail Map: Drakensberg North'

$w1 = foreach ($w in $call1) { Mf $w[0] 'weight' 'weight' (WeightJson $w[1] $w[2]) }
$w2 = foreach ($w in $call2) { Mf $w[0] 'weight' 'weight' (WeightJson $w[1] $w[2]) }
Save 'weights-call-1.json' @{ metafields = @($w1) }
# the call with the typo: the map "weighs" -60 g, so the whole call is refused
Save 'weights-call-2-typo.json' @{ metafields = @($w2 + (Mf $mapTitle 'weight' 'weight' (WeightJson -60 'grams'))) }
# the corrected call: the map weighs 60 g
Save 'weights-call-2.json' @{ metafields = @($w2 + (Mf $mapTitle 'weight' 'weight' (WeightJson 60 'grams'))) }

Save 'waterproof.json' @{ metafields = @(
  (Mf 'Ridgeline Rain Jacket' 'waterproof_rating' 'single_line_text_field' 'Waterproof 10 000 mm'),
  (Mf 'Basecamp Dome Tent' 'waterproof_rating' 'single_line_text_field' 'Waterproof 20 000 mm'),
  (Mf 'Karoo Windbreaker' 'waterproof_rating' 'single_line_text_field' 'Water-resistant')
) }
# for the check: a rating that is not one of the choices
Save 'waterproof-bad.json' @{ metafields = @(
  (Mf 'Ridgeline Rain Jacket' 'waterproof_rating' 'single_line_text_field' 'Very waterproof')
) }

function List($a) { ConvertTo-Json -InputObject @($a) -Compress }
# specs by hand: Trek Pack 45 L has every spec, Ridgeline and Amatola nearly all, Summit some, Camp Slide one, Trail Map only its weight
Save 'specs-by-hand.json' @{ metafields = @(
  (Mf 'Trek Pack 45 L' 'waterproof_rating' 'single_line_text_field' 'Waterproof 10 000 mm'),
  (Mf 'Trek Pack 45 L' 'materials' 'list.single_line_text_field' (List 'Recycled nylon', 'Aluminium frame')),
  (Mf 'Trek Pack 45 L' 'size_chart' 'metaobject_reference' 'gid://shopify/Metaobject/ENTRY_ID_PACKS'),
  (Mf 'Ridgeline Rain Jacket' 'waterproof_rating' 'single_line_text_field' 'Waterproof 10 000 mm'),
  (Mf 'Ridgeline Rain Jacket' 'materials' 'list.single_line_text_field' (List 'Recycled polyester', 'Taped seams')),
  (Mf 'Ridgeline Rain Jacket' 'size_chart' 'metaobject_reference' 'gid://shopify/Metaobject/ENTRY_ID_JACKETS'),
  (Mf 'Summit Down Jacket' 'materials' 'list.single_line_text_field' (List 'Goose down', 'Ripstop nylon')),
  (Mf 'Summit Down Jacket' 'size_chart' 'metaobject_reference' 'gid://shopify/Metaobject/ENTRY_ID_JACKETS'),
  (Mf 'Amatola Hiking Boot' 'waterproof_rating' 'single_line_text_field' 'Water-resistant'),
  (Mf 'Amatola Hiking Boot' 'materials' 'list.single_line_text_field' (List 'Full-grain leather', 'Rubber sole')),
  (Mf 'Amatola Hiking Boot' 'size_chart' 'metaobject_reference' 'gid://shopify/Metaobject/ENTRY_ID_BOOTS'),
  (Mf 'Camp Slide' 'materials' 'list.single_line_text_field' (List 'EVA foam'))
) }

# second twist: one call changes the Trek Pack's weight everywhere
Save 'trek-weight-change.json' @{ metafields = @((Mf 'Trek Pack 45 L' 'weight' 'weight' (WeightJson 1.8 'kilograms'))) }

# the reference definition needs the Size chart definition's id
Save 'define-size-chart-reference.json' ([ordered]@{ definition = [ordered]@{
  name = 'Size chart'; namespace = 'custom'; key = 'size_chart'; ownerType = 'PRODUCT'; type = 'metaobject_reference'
  description = 'The shared size chart this product follows.'
  validations = @(@{ name = 'metaobject_definition_id'; value = 'gid://shopify/MetaobjectDefinition/SIZE_CHART_DEFINITION_ID' })
  access = @{ storefront = 'PUBLIC_READ' }
} })

# ---- local copies with the real ids ----
$map = @{}
Get-ChildItem $local -Filter 'page*.json' -ErrorAction SilentlyContinue | ForEach-Object {
  $j = Get-Content $_.FullName -Raw | ConvertFrom-Json
  foreach ($n in $j.data.products.nodes) { $map['gid://shopify/Product/PRODUCT_ID_' + (Slug $n.title)] = $n.id }
}
$entriesFile = Join-Path $local 'entries.json'
if (Test-Path $entriesFile) {
  $e = Get-Content $entriesFile -Raw | ConvertFrom-Json
  if ($e.sizeChartDefinition) { $map['gid://shopify/MetaobjectDefinition/SIZE_CHART_DEFINITION_ID'] = $e.sizeChartDefinition }
  foreach ($k in 'jackets', 'boots', 'packs') { if ($e.$k) { $map['gid://shopify/Metaobject/ENTRY_ID_' + $k.ToUpper()] = $e.$k } }
}
Get-ChildItem $vars -Filter '*.json' | ForEach-Object {
  $t = [IO.File]::ReadAllText($_.FullName)
  foreach ($k in ($map.Keys | Sort-Object Length -Descending)) { $t = $t.Replace($k, $map[$k]) }
  [IO.File]::WriteAllText((Join-Path $local $_.Name), $t, $utf8)
}
if ($map.Count -gt 0) {
  foreach ($title in (($call1 + $call2) | ForEach-Object { $_[0] }) + $mapTitle) {
    if (-not $map.ContainsKey('gid://shopify/Product/PRODUCT_ID_' + (Slug $title))) { Write-Host "No product id yet for: $title (check the title in your store)" -ForegroundColor Yellow }
  }
}
Write-Host "Variables written to graphql\variables (placeholders) and graphql\local (real ids)."