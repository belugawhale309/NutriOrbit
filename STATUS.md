# Status

## Flutter foundation

- Audited the HTML prototype and recorded parity work and health and privacy findings in `docs/prototype-audit.md`. Extracted inline JavaScript passed `node --check`.
- Added responsive Flutter navigation, a layered Orbit surface and dated hydration controls. Hydration totals exist for the current session only.
- Verified with Flutter 3.41.9 and Dart 3.11.5. Lockfile enforcement, Dart formatting, and Flutter analysis passed. All seven Dart and Flutter tests passed, including five viewport widths and a 320 px accessibility check with text at 200%.
- `flutter build web --release --no-pub --no-web-resources-cdn` passed. A headless Chromium smoke test completed the hydration flow at 320 and 1440 px with no page errors, horizontal overflow, or third-party network requests. Bundled the observed Flutter fallback fonts with their licenses.
- Scoped security review found no network clients, health storage, analytics, or runtime permission requests in the Flutter app. The OSV query returned no advisories for the 23 hosted packages in the lockfile. Removed generated Android debug signing from release builds.
- GitHub Actions configuration covers web checks, Android debug compilation, and an iOS simulator build. This Cloud instance has Linux and no Android SDK. Native build validation depends on CI, and signed builds and real-device health sync remain open.
- Figma tooling was unavailable. Visual checks used the Flutter build in headless Chromium.
- USDA FoodData Central publishes its data under CC0. The Indian Food Composition Tables 2017 require prior written permission from the National Institute of Nutrition for electronic reuse in a product. Regional records need permission or another licensed source and validation of the dish and portion. [USDA licensing](https://fdc.nal.usda.gov/api-guide) · [IFCT rights notice](https://www.nin.res.in/ebooks/IFCT2017_16122024.pdf)

Review branch: [Foundation PR #1](https://github.com/belugawhale309/NutriOrbit/pull/1). Web, Android debug and iOS simulator jobs passed on [GitHub Actions](https://github.com/belugawhale309/NutriOrbit/actions/runs/48688357737).


## Family wellness and adult estimates

- Added consent-gated family profiles with per-profile hydration, switching, and deletion. Child profiles use a daily hydration habit without quantity or energy targets.
- Added a separate adult resting-energy estimate based on the [Mifflin–St Jeor equation](https://pubmed.ncbi.nlm.nih.gov/2305711/) for ages 19–78. Height and mass bounds limit app inputs. Users confirm eligibility, and the form refers users with relevant medical circumstances to a clinician. The calculation stays in the dialog and clears when closed.
- Flutter analysis, twelve Flutter and Dart tests, and the release web build passed. Tests cover consent, daily profile isolation, removal, the child interface, eligibility and formula arithmetic.
- Chromium verified hydration and the family profile dialog at 320 and 1440 px with no page errors, horizontal overflow, or third-party requests.
- Local profile switching scopes records within the session. Device-level identity, encrypted persistence and consent revocation across devices remain future work. Activity-adjusted estimates, goals, units, and dietary preferences also remain open.
- Verified nine candidate catalog records against the USDA SR Legacy April 2018 release, including cooked lentils, red gram, and mung beans plus commercially prepared breads. The catalog still needs serving measurements, reviewed aliases, and dish data. [USDA SR Legacy release](https://fdc.nal.usda.gov/download-datasets)

Review branch: [Family wellness PR #2](https://github.com/belugawhale309/NutriOrbit/pull/2). Web, Android debug and iOS simulator jobs passed on [GitHub Actions](https://github.com/belugawhale309/NutriOrbit/actions/runs/48689549821).


## Licensed food catalog and meal logging

- Added nine USDA SR Legacy records with FoodData Central IDs, English and Tamil search aliases, the source preparation description and six per-100 g nutrients. The export script reproduced the bundled JSON byte for byte from the pinned USDA archive. [Nutrition sources](docs/nutrition-sources.md)
- Added date-scoped adult portions in grams, deletion, and totals for energy, protein, carbohydrates, fat, fibre and sodium. The data and Tamil fallback font are bundled locally. Child profiles have no calorie logging route.
- Dart formatting, Flutter analysis and all 14 Dart and Flutter tests passed. Tests covered Tamil search, the source ID shown at logging, weight conversion, removal and profile isolation.
- The release web build passed. Chromium verified Tamil search, source details and portion logging at 320 and 1440 px with no failed requests, page errors or third-party traffic.
- The starter catalog covers selected foods and ingredients. Regional recipes, verified household portions, editing, favourites, offline storage, migration and comprehensive clinical and data review remain open.

Review branch: [Licensed food catalog PR #3](https://github.com/belugawhale309/NutriOrbit/pull/3)

## Household measures and portion editing

- Verified ten preparation-specific household measures in the pinned USDA SR Legacy archive. The catalog preserves USDA portion row IDs and gram weights. A measure fills the gram field and can be adjusted before saving.
- Added in-place portion editing with recalculated totals. Model checks reject stale, wrong-date and wrong-profile edits. A failed or canceled edit leaves the entry intact.
- Reproduced the updated JSON byte for byte. Dart format, lockfile enforcement, Flutter analysis, all 14 tests and the release web build passed. Chromium exercised Tamil search, logging 175 g of boiled pigeon peas and editing that entry to the USDA cup weight of 168 g at 320 and 1440 px. Both runs had no layout overflow, failed HTTP responses, page errors or third-party requests.
- The diff adds no dependencies, permissions, network requests, or persistent storage. Flutter tests and browser validation required loopback socket access. The catalog and household measures are bundled.

Review branch: [Household measures and portion editing PR #4](https://github.com/belugawhale309/NutriOrbit/pull/4). Web, Android debug and iOS simulator jobs passed on [GitHub Actions](https://github.com/belugawhale309/NutriOrbit/actions/runs/48691586573).

## Repeat a logged day

- An empty food diary day can copy portions from the most recent earlier day with food entries in the same adult profile. The confirmation shows both dates and all portions. The copy uses independent entries. The model rejects same-day and backward copying, missing sources, and destinations with entries.
- Dart formatting, Flutter analysis, and all 15 tests passed. The new widget test verifies the source day selection, canceling, confirming, protection against duplicate copying and independent portion edits.
- The release web build passed. Chromium verified logging a portion on an earlier date and repeating it on a new date at 320 and 1440 px, with no horizontal overflow, failed HTTP responses, page errors or third-party requests.
- The feature adds no dependencies, permission requests, data transfers or persistent storage.

Review branch: [Repeat a logged day PR #5](https://github.com/belugawhale309/NutriOrbit/pull/5).

## Weighed recipes

- Adult profiles can save a recipe made from weighed catalog ingredients and its measured cooked yield. Logging a portion scales its six nutrient estimates by the portion's fraction of the yield. Logged and repeated meals retain the recipe's ingredient details even if its reusable copy is removed.
- Added USDA unsalted cooked white rice and sesame cooking oil, bringing the catalog to eleven records and fourteen verified portions. Regenerating the JSON from the pinned archive produced an exact match. The bundled Tamil font covers all catalog aliases.
- Dart formatting, Flutter analysis, all 16 tests, and the release web build passed. The recipe widget test logs 81.25 g of a 162.5 g batch and verifies 122.59 kcal, profile isolation, provenance, and retention of logged entries after recipe removal.
- Chromium confirmed creating a recipe and logging half the weighed batch at 320 and 1440 px. Both runs had no horizontal overflow, failed HTTP responses, page errors, or third-party requests.
- Recipe nutrition assumes the listed ingredients are retained. The editor shows the source preparation for each ingredient and explains the effect of draining or discarding ingredients. Saved recipes remain session-only. This change introduces no dependencies, data transfers or runtime permissions.

Review branch: [Weighed recipes PR #6](https://github.com/belugawhale309/NutriOrbit/pull/6).

## Expanded food catalog

- Added twelve USDA SR Legacy records with English and Tamil aliases. The 23-record catalog now includes boiled chickpeas, okra, eggplant and spinach, cooked millet, plain whole-milk yogurt, papad, tamarind, coconut, coriander, mustard and turmeric.
- Independently matched all 23 source descriptions, 138 nutrient values and 35 household portion records against the pinned USDA archive. The regenerated JSON matched byte for byte. The bundled Tamil font covers the aliases.
- Household portion buttons preserve source counts and fractions. Boiled okra uses 80 g for half a cup of slices and 85 g for eight 3-inch pods. USDA gives a generic papad entry without a cooking method or household portion, and a cooked millet entry without a named variety.
- Dart formatting, Flutter analysis, all 17 tests, and the release web build passed. Chromium logged the 80 g okra portion through Tamil search at 320 and 1440 px with no page errors, failed HTTP responses, horizontal overflow, or third-party requests. This change introduces no dependencies or runtime permissions.

Review branch: [Expanded food catalog PR #7](https://github.com/belugawhale309/NutriOrbit/pull/7).

## Nutrition trends and storage boundary

- Added per-adult-profile nutrition history for the selected day and rolling 7- and 30-day windows. The nutrient selector controls the chart, and selecting a date shows all six estimates. Missing diary days are distinct from recorded zeros and excluded from the average.
- Dart formatting, Flutter analysis, all 19 tests, and the release web build passed. Tests cover calendar boundaries, period and nutrient selection, missing days, zero amounts, and the absence of Trends for child profiles.
- Chromium verified logging 80 g of boiled okra, then opening Trends and changing periods at 320 and 1440 px. No horizontal overflow, page errors, failed requests or third-party traffic were observed.
- On 2026-12-11 the project owner approved opt-in iOS and Android vaults with separate adult passphrases, guardian access to child records, and session-only web. [Storage security review](docs/storage-security-review.md). The current build remains session-only. No persistence, permissions, or network paths were added.

Review branch: [Nutrition trends PR #8](https://github.com/belugawhale309/NutriOrbit/pull/8).

## Native vault envelope and file storage

- Implemented the versioned authenticated envelope using XChaCha20-Poly1305 and device-bound Argon2id wrapping. Tests use synthetic secrets and data. A Cloud Linux derivation at 64 MiB with three passes and four lanes took 1.35 seconds. [Storage security review](docs/storage-security-review.md)
- Added native ciphertext files with flushed temporary writes, atomic replacement and deletion, and stale revision rejection within the owning isolate. Temporary directories contain ciphertext. The native adapter must supply a private no-backup location.
- Dart formatting, Flutter analysis, all 22 tests, and the release web build passed. Tests cover wrong passphrases and device secrets, tampering, vault identity, unknown versions, session locking, competing writes, and deletion. An OSV query found no advisories for the four added hosted packages at their pinned versions.
- The app is still session-only on every platform. Platform key provisioning, profile unlock and lifecycle integration, migrations, key deletion, and physical-device verification remain open.

Review branch: [Native vault envelope and file storage](https://github.com/belugawhale309/NutriOrbit/compare/codex/nutrition-trends...codex/vault-envelope).

Next: provision per-vault device secrets in Android Keystore and Apple Keychain and verify the no-backup storage boundary before wiring the vault into the diary.

## GitHub Pages preview

- The public repository uses GitHub Actions as its Pages source. The Pages workflow builds only the Flutter web assets with the `/NutriOrbit/` base path and grants deployment permissions to the deploy job.
- The public preview is for synthetic use and keeps diary entries in session memory.

## Boiled eggs

- Added the USDA hard-boiled whole egg record (FDC 173424), with English and Tamil search aliases and source weights for a large egg, a tablespoon, and a cup chopped. The catalog now has 24 records and 38 portions.

## Indian meal menus and drink calculator

- Added 20 adjustable presets spanning South Indian and North Indian breakfast, lunch, snacks, dinner, and milk tea and coffee. Added 16 USDA ingredient records, bringing the catalog to 40 foods and 94 source portions.
- The menu browser filters by region and meal. Food search also finds matching presets. Calories recalculate from the ingredient weights and serving count. Sugar shortcuts use the USDA 4.2 g teaspoon. Menu recipes are illustrative and their preparation and cooked yield can be adjusted.
- Verified byte-for-byte export, Tamil glyph coverage, Flutter analysis, all 23 tests and the release web build. Chromium verified regional filters and tea and coffee sugar calculations at 320 and 1440 px.

## Indian menu source audit

- Removed unsupported regional pairings and replaced them with 15 recipe references whose cuisine and meal labels are documented by their sources. South Indian dinner includes Adai and Rava dosa, both explicitly described as dinner options by Raks Kitchen.
- Regional references show their source and open the weighed-recipe editor. Dish-level calorie estimates require actual ingredient weights and cooked yield. Milk tea and coffee retain labeled example weights with adjustable sugar and milk.
- Independently matched all 40 food descriptions, 240 nutrient values, and 94 household portions to the pinned USDA SR Legacy release. [Menu and nutrition sources](docs/nutrition-sources.md)
