<h1 align="center" style="position: relative;">
  <br>
    <img src="./assets/shoppy-x-ray.svg" alt="logo" width="200">
  <br>
  Shopify Skeleton Theme
</h1>

A minimal, carefully structured Shopify theme designed to help you quickly get started. Designed with modularity, maintainability, and Shopify's best practices in mind.

<p align="center">
  <a href="./LICENSE.md"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License"></a>
  <a href="./actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Shopify/skeleton-theme/actions/workflows/ci.yml/badge.svg"></a>
</p>

## Getting started

### Prerequisites

Before starting, ensure you have the latest Shopify CLI installed:

- [Shopify CLI](https://shopify.dev/docs/api/shopify-cli) – helps you download, upload, preview themes, and streamline your workflows

If you use VS Code:

- [Shopify Liquid VS Code Extension](https://shopify.dev/docs/storefronts/themes/tools/shopify-liquid-vscode) – provides syntax highlighting, linting, inline documentation, and auto-completion specifically designed for Liquid templates

### Clone

Clone this repository using Git or Shopify CLI:

```bash
git clone git@github.com:Shopify/skeleton-theme.git
# or
shopify theme init
```

### Preview

Preview this theme using Shopify CLI:

```bash
shopify theme dev
```

## Theme architecture

```bash
.
├── assets          # Stores static assets (CSS, JS, images, fonts, etc.)
├── blocks          # Reusable, nestable, customizable UI components
├── config          # Global theme settings and customization options
├── layout          # Top-level wrappers for pages (layout templates)
├── locales         # Translation files for theme internationalization
├── sections        # Modular full-width page components
├── snippets        # Reusable Liquid code or HTML fragments
└── templates       # Templates combining sections to define page structures
```

To learn more, refer to the [theme architecture documentation](https://shopify.dev/docs/storefronts/themes/architecture).

### Templates

[Templates](https://shopify.dev/docs/storefronts/themes/architecture/templates#template-types) control what's rendered on each type of page in a theme.

The Skeleton Theme scaffolds [JSON templates](https://shopify.dev/docs/storefronts/themes/architecture/templates/json-templates) to make it easy for merchants to customize their store.

None of the template types are required, and not all of them are included in the Skeleton Theme. Refer to the [template types reference](https://shopify.dev/docs/storefronts/themes/architecture/templates#template-types) for a full list.

### Sections

[Sections](https://shopify.dev/docs/storefronts/themes/architecture/sections) are Liquid files that allow you to create reusable modules of content that can be customized by merchants. They can also include blocks which allow merchants to add, remove, and reorder content within a section.

Sections are made customizable by including a `{% schema %}` in the body. For more information, refer to the [section schema documentation](https://shopify.dev/docs/storefronts/themes/architecture/sections/section-schema).

### Blocks

[Blocks](https://shopify.dev/docs/storefronts/themes/architecture/blocks) let developers create flexible layouts by breaking down sections into smaller, reusable pieces of Liquid. Each block has its own set of settings, and can be added, removed, and reordered within a section.

Blocks are made customizable by including a `{% schema %}` in the body. For more information, refer to the [block schema documentation](https://shopify.dev/docs/storefronts/themes/architecture/blocks/theme-blocks/schema).

## Schemas

When developing components defined by schema settings, we recommend these guidelines to simplify your code:

- **Single property settings**: For settings that correspond to a single CSS property, use CSS variables:

  ```liquid
  <div class="collection" style="--gap: {{ block.settings.gap }}px">
    ...
  </div>

  {% stylesheet %}
    .collection {
      gap: var(--gap);
    }
  {% endstylesheet %}

  {% schema %}
  {
    "settings": [{
      "type": "range",
      "label": "gap",
      "id": "gap",
      "min": 0,
      "max": 100,
      "unit": "px",
      "default": 0,
    }]
  }
  {% endschema %}
  ```

- **Multiple property settings**: For settings that control multiple CSS properties, use CSS classes:

  ```liquid
  <div class="collection {{ block.settings.layout }}">
    ...
  </div>

  {% stylesheet %}
    .collection--full-width {
      /* multiple styles */
    }
    .collection--narrow {
      /* multiple styles */
    }
  {% endstylesheet %}

  {% schema %}
  {
    "settings": [{
      "type": "select",
      "id": "layout",
      "label": "layout",
      "values": [
        { "value": "collection--full-width", "label": "t:options.full" },
        { "value": "collection--narrow", "label": "t:options.narrow" }
      ]
    }]
  }
  {% endschema %}
  ```

## CSS & JavaScript

For CSS and JavaScript, we recommend using the [`{% stylesheet %}`](https://shopify.dev/docs/api/liquid/tags#stylesheet) and [`{% javascript %}`](https://shopify.dev/docs/api/liquid/tags/javascript) tags. They can be included multiple times, but the code will only appear once.

### `critical.css`

The Skeleton Theme explicitly separates essential CSS necessary for every page into a dedicated `critical.css` file.

## Contributing

We're excited for your contributions to the Skeleton Theme! This repository aims to remain as lean, lightweight, and fundamental as possible, and we kindly ask your contributions to align with this intention.

Visit our [CONTRIBUTING.md](./CONTRIBUTING.md) for a detailed overview of our process, guidelines, and recommendations.

## License

Skeleton Theme is open-sourced under the [MIT](./LICENSE.md) License.


## Run it
- Shopify CLI 5.0.1, auto-upgrade off: `npm install -g @shopify/cli@5.0.1` then `shopify config autoupgrade off`. Node 22.12 or newer.
- Preview: `shopify theme dev --store <your-store>.myshopify.com --store-password "<storefront password>"`. The password is sent to the reviewer privately and is never in this repo.
- Products: `trailhead-gear-products.csv` from the instructor, imported in Products, Import (30 products, rand currency). Collections: Camping (tag is `camping`), Footwear (product type is `Boots`), Coming soon (empty).
- Theme Check: `shopify theme check`.

## Theme decisions
1. **Which variant a card describes:** `product.selected_or_first_available_variant`, the first variant that can be bought, or the first variant when every one is sold out. Every badge and the price come from that one variant. The audit page shows the variant per product. Summit Down Jacket and Fynbos Fleece by name: TODO (read them off the audit page).
2. **Stock table** (the audit page must match it row for row):

| Case | The card shows |
|---|---|
| Tracked, cannot sell past zero, 1 left | Only 1 left |
| Tracked, cannot sell past zero, 4 left | Only 4 left |
| Tracked, cannot sell past zero, 5 left | Nothing (the rule is under 5) |
| Tracked, 0 left (not available) | Sold out |
| Not tracked | Nothing (its inventory_quantity is the number sold) |
| 0 left but still for sale (back-ordered) | On back order |
| On sale and low at once | Sale, then Only N left (two badges) |
| On sale and sold out | Sale, then Sold out |

A card can show at most two badges: Sale first, then one stock badge.
3. **"Under 5" lives in one place:** `low_stock_limit` at the top of `snippets/stock-badges.liquid`. Changing it to 3 changes one file.
4. **Words and keys:** `products.badges.sale`, `.sold_out`, `.back_ordered`, `.only_left` (one and other, needs `count`), `products.category.*`, `products.related.heading`, `collections.showing` (needs first, last, total), `collections.empty`, `collections.pagination.*`, and `audit.*`. No word is typed into the markup.
5. **Images:** a card is about 280 px on a laptop (4 across), a third of the screen on a tablet (3 across) and half on a phone (2 across). `sizes` says so and `widths` asks for 280, 420, 560 and 840 px. The first four cards (the first row on a laptop) load eagerly, the rest lazily. A product with no photo shows `placeholder_svg_tag`.
6. **Files:** `snippets/stock-badges.liquid` and `snippets/product-card.liquid` (reused by the grid, the product page and the audit); `sections/collection-grid.liquid`, `collection-audit.liquid`, `product-status.liquid`, `product-related.liquid` (page parts the editor can place); `templates/collection.json`, `collection.audit.json`, `product.json` (which sections a page uses); `locales/en.default.json` (words). The audit page is an alternate template because it is a different view of the same collection: it opens with `?view=audit` and no collection in the admin needs to change.
7. **Git flow:** `main` is connected to an unpublished theme and Shopify commits the merchant's editor saves to it. I work on `assignment-13-1` with `theme dev` running. Before every push, and before the pull request: `git fetch`, `git merge origin/main` into my branch, `shopify theme check`. Nothing reaches `main` except through the pull request.
8. **What Theme Check cannot tell me:** a `render` call with a missing, unknown or wrongly typed argument (for example a card rendered without its `product`), a missing width on `image_url`, whether a badge says the right thing for a product, and whether the audit page matches the cards. I check by looking at the audit page for all 30 products against the table above, by the VS Code Liquid extension's doc diagnostics, and by opening the pages in `theme dev`.

## Legacy
The old badge snippet and collection page:

```liquid
{% comment %} snippets/badge.liquid, from the old theme {% endcomment %}
{% if current_variant.compare_at_price > current_variant.price %}
{% assign badge_text = 'SALE!' %}
{% elsif product.available == false %}
{% assign badge_text = 'Sold out' %}
{% elsif current_variant.inventory_quantity < 5 %}
{% assign badge_text = 'Low stock' %}
{% endif %}
{% if badge_text %}<span class="badge">{{ badge_text }}</span>{% endif %}
{% comment %} In the old collection page: {% endcomment %}
{% for product in collection.products %}
{% assign current_variant = product.selected_or_first_available_variant %}
{% include 'badge' %}
…
{% endfor %}
```

What is wrong with it (the Trailhead Gear products are filled in from the audit page: TODO):
1. **A badge leaks to the next card.** `include` shares the page's variables and `badge_text` is never reset, so once one product is on sale, every card after it says SALE!. `render` isolates the snippet, so it cannot leak either way; the replacement must be passed the variant explicitly (`render 'stock-badges', variant: variant`).
2. **Low stock on untracked stock.** An untracked variant's `inventory_quantity` is the number sold, so a made-to-order tent with 2 sold says "Low stock". Product: TODO.
3. **Low stock on a back-ordered variant.** A variant that can be sold past zero has 0 or a negative quantity, which is under 5. It is not low, it is on back order.
4. **Sold out is read from the product, not the variant.** `product.available` is true while any variant can be bought, so a card whose variant is sold out says nothing.
5. **Sale beats Sold out and shows only one badge.** A sold-out variant with a compare-at price says SALE!, and a sale item that is nearly gone never says so.
6. **No translation and a typed number.** `'SALE!'`, `'Sold out'` and `'Low stock'` are English in the markup, "Low stock" has no count, and 5 is typed in the snippet.
7. **The loop stops at 50.** `collection.products` without `paginate` silently shows at most 50.

## Editor decisions
1. **Blocks and their empty states.** Heading (	ext), Text (	ext), Image (image), Button (label, link, style; needs BOTH label and link), Stat (alue, label), Gear pick (product), Group (direction). Empty: shoppers see nothing at all (no empty box, broken image or dead button); in the editor (equest.design_mode) each shows a short note, the image block shows a placeholder.
2. **Where blocks may go.** The section accepts group, text, image, button and gear-pick, plus a static heading. It does not accept a stat directly: a group accepts only stat and text, so a row of numbers cannot get something odd dropped between them. No block is private. Gear pick and the others have presets so they appear in Add block.
3. **Colour schemes.** Scheme 1 is Trail light, scheme 2 is Night camp (the editor labels them Scheme 1 and Scheme 2, and the section's info line says which is which). Skeleton's own background and foreground colour settings are KEPT: they colour the base page, and schemes colour sections.

- Trail light text on background: 13.61:1
- Trail light button text on button: 6.25:1
- Night camp text on background: 13.93:1
- Night camp button text on button: 8.58:1

4. **Layout.** Stacked (blocks one under another) and Split (two columns from 750 px wide). The image side (left or right) shows only for Split, through isible_if.
5. **Presets.** Trail-ready: three stats (Night camp scheme, a group of three stats and a button), for a page that needs numbers; Trail-ready: image and text (Trail light, split, an image, a paragraph and a button), for an about-us strip.
6. **What the merchant cannot do.** The heading is a static block: editable and hideable, never removable or movable, so every section keeps a heading. At most 12 blocks, so a section stays a strip and not a page. A group takes only stats and text, so a row of stats stays a row of stats.
7. **Setting ids.** Stat: alue, label. Heading, Text: 	ext. Image: image. Button: label, link, style. Gear pick: product. Group: direction. Section: color_scheme, layout, image_side, spacing. Rule: an id is forever. A design change adds a NEW setting with a default that keeps the page looking the same or improves it, and never renames or removes an old one, because the editor saves values under the id in the merchant's 	emplates/*.json. For the smaller-unit change the saved stats now show the smaller unit (new setting smaller_unit, default on), because that is what the owner asked for and it needs no editor change; a merchant can turn it off per stat.
8. **What Theme Check cannot tell me.** It does not notice a renamed setting id (the merchant's saved values silently stop applying), a trailing comma in a schema, or whether a merchant can actually use a section. I check by running 
ode tools/check-setting-ids.mjs (it compares the ids saved in 	emplates/*.json with the ids in each block's schema), by looking at the page without opening the editor, and by the partner test.

## Partner test
First run: TODO (every time my partner got stuck, picked the wrong thing or asked me something, what they were trying to do, and what I changed).
Second run: TODO.

## Custom data decisions
1. **What is what.** Weight `custom.weight`: a metafield of type `weight` (stored as a value and a unit), minimum 1 g and maximum 50 kg, so a minus sign is refused. Waterproof rating `custom.waterproof_rating`: single line text with four preset choices (Not waterproof, Water-resistant, Waterproof 10 000 mm, Waterproof 20 000 mm), so Week 14 can filter by exact values. Materials `custom.materials`: a list of single line text. Size chart: a METAOBJECT (several products share one chart), pointed to by `custom.size_chart`, a `metaobject_reference` limited to the Size chart definition. The variant's shipping weight is for couriers and is per variant; the weight spec is for the shopper and is per product. The weight reads as "1.6 kg" or "420 g" because Liquid gives the weight metafield as a value and a unit; `snippets/product-weight.liquid` prints a whole number without ".0" and the unit after it.
2. **Size chart.** Fields: `name` (the display name), `columns` (a list of headings), `rows` (a list of text, one per row, cells separated by commas). A product points to one entry through `custom.size_chart`. Editing the entry changes every product that points to it. The definition is publishable: a draft entry reads as nothing on the storefront, so the table disappears from those products. Deleting an entry leaves the products pointing at nothing, so the table disappears too (I have still to check this by hand: TODO).
3. **The product page.** Trek Pack 45 L: every spec (weight, rating, materials, Packs size chart). Camp Slide: some (weight and materials). Trail Map: only the weight the warehouse sent (60 g), so a one-row box. A product with no value at all (before the weights are loaded) shows no box and no empty row.
4. **Liquid or dynamic source.** The structure (the rows, the materials list and the size chart table) is Liquid, because the layout and the reference are mine. The weight stat on the product template is a dynamic source: its value is connected to the product's weight, so the merchant can move or restyle it in the editor with no typed number. A text setting can connect to a weight.
5. **Cost of each operation.** Written in the comment above each operation in `graphql/queries.graphql` (requested and actual). Requested is the worst case Shopify counts before running (a page of 20 products is counted as 20 even if fewer come back); actual is what really came back.
6. **Thirty weights.** Two calls of 15, built from the warehouse table by `tools/build-variables.ps1` (neither is over 25). `metafieldsSet` saves all of a call or none of it: the call with the typo (the Trail Map at -60 g) is refused as a whole with `userErrors`, none of its 15 products change, I correct it to 60 g and run that call again.
7. **How I know a write landed.** The response's `userErrors` is empty and `metafields` lists what was written, then I run `ProductsWithoutWeight` again (both pages) and `tools/no-weight.ps1` lists no product without a weight. Every write sends `namespace: "custom"`; `ProductMetafields` lists a product's metafields with their namespaces to find a write that went elsewhere.
8. **What Theme Check and GraphiQL cannot tell me.** Theme Check does not know which metafields exist or whether `product.metafields.custom.wieght` is a typo (it just renders nothing); GraphiQL checks the shape of an operation, not whether a value makes sense, which namespace it lands in, or whether the product page changed. I check by looking at the product page for all three cases (every spec, some, none), by `ProductMetafields`, and by re-running the "no weight" query.

## Two APIs
The Storefront API is for shoppers: it reads only what is published and, for custom data, what the definition lets the storefront see (Storefronts access), it uses a public Storefront access token (mock.shop needs none) and it may run anywhere, including a browser or a phone app. The Admin API sees and changes everything in the store (products, metaobjects, definitions, orders), it uses a private Admin access token (`X-Shopify-Access-Token`) and it may only run on a server or a laptop, never in a browser or an app a shopper has. The Storefront query is in `graphql/storefront-mock-shop.graphql` and runs with `tools/run-mock-shop.ps1`.

## Assignment 13.3 status (what is left)
Done in this branch: the specs snippet and section, the weight formatting, the weight on the card, the product stat connected to the weight, the locale keys, `graphql/` (operations, variables with placeholder ids), the helper scripts in `tools/`, `.shopifyignore`, and the Custom data decisions and Two APIs sections.
Left (needs the GraphiQL app on the dev store): creating the definitions and the three size chart entries, the values on six products, loading the 30 weights in two calls (including the refused call with its `userErrors`), the cost lines for each operation, both twists with their screenshots, the four checks I must see fail, and the product page screenshots.