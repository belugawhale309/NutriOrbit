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

Next: add encrypted persistence for the existing flows and complete recipe and portion support before expanding the catalog.
