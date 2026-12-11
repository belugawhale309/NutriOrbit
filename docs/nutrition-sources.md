# Nutrition data sources

The catalog uses 40 source records from U.S. Department of Agriculture, Agricultural Research Service. FoodData Central, SR Legacy, April 2018. FoodData Central data are published under CC0. The catalog stores FoodData Central IDs, the USDA preparation descriptions and six measures per 100 g. English and Tamil search aliases are editorial metadata. [USDA license](https://fdc.nal.usda.gov/api-guide) · [Source archive](https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip)

Nutrient entries are estimates for a weighed amount of the specified preparation. Cooking water, oil, salt, brands and recipe changes can affect the result. The commercially prepared breads retain the USDA preparation descriptors. A family recipe needs its own ingredient quantities and cooked yield.

Weighed recipes sum nutrients from the entered ingredient weights and divide by the measured cooked yield. Portions scale by their fraction of that yield. Each logged recipe keeps the ingredient record IDs and weights. Estimates assume that the listed ingredients and their nutrients are retained. Draining, discarding oil, or cooking changes can affect the actual values. The catalog includes unsalted cooked white rice (FDC 169757) and sesame cooking oil (FDC 171016) for recipes that use those preparations.

Run this command with Python 3.11 or newer to reproduce the shipped catalog from the USDA ZIP.

```sh
python3 tools/export_sr_legacy.py /path/to/sr-legacy.zip app/assets/sr_legacy_foods.json
```

The script checks the archive's SHA-256, preserves USDA descriptions, and fails on missing or duplicate nutrients. It also exports the source row ID, amount, household unit and gram weight from `food_portion.csv`. The app retains the source food ID and serving basis at the point of logging.

Household measure buttons fill the gram field with the USDA weight for the selected preparation. The user can adjust the weight before saving. For example, USDA row 90621 assigns 168 g to one cup of boiled pigeon peas without salt, while a cup of the catalog's boiled lentils weighs 198 g. Weighed entries continue to use grams when a catalog food has no household measure.

The catalog preserves measured fractions and counts. For boiled okra without salt (FDC 169261), USDA row 84555 assigns 80 g to half a cup of slices, and row 84556 assigns 85 g to eight 3-inch pods. USDA gives no household portion or cooking method for its generic papad record. The cooked millet record has no named variety.

The Indian Food Composition Tables 2017 require prior written permission for electronic reuse in a product. The starter catalog uses only USDA records. Regional recipe and portion validation remain open. [IFCT rights notice](https://www.nin.res.in/ebooks/IFCT2017_16122024.pdf)

The app bundles a regular-weight Tamil subset of Noto Sans Tamil so Tamil text can render without loading a remote font. The included SIL Open Font License covers the font. [Noto Sans Tamil source](https://github.com/google/fonts/tree/main/ofl/notosanstamil)

## Indian menu estimates

The Indian menu presets are illustrative home-style recipes assembled from the catalog. Calories are calculated by summing each ingredient's USDA energy per 100 g multiplied by its edited weight divided by 100. The serving multiplier scales all ingredient weights. Default cooked yields are approximate and editable. Presets cover both South and North Indian meals and can differ from other household and restaurant preparations.

Milk tea and milk coffee use brewed black tea or brewed coffee, whole milk and optional granulated sugar. The sugar shortcut uses USDA portion row 85287, which assigns 4.2 g to one teaspoon. No added sugar is selected by default. Milk, brewed beverage and sugar weights remain editable.
