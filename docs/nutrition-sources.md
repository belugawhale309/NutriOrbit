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

## Indian menu verification

Cuisine and meal labels come from the cited recipe's text, taxonomy, or category. The browser shows a source for every regional dish. These references document individual dishes and serving contexts. Household and regional practices vary.

- **South Indian dinner** includes Adai and Rava dosa. Raks Kitchen describes its Thanjavur-style rice and lentil Adai and its semolina Rava dosa as breakfast or dinner dishes. [Adai](https://rakskitchen.net/adai-recipe-how-to-make-adai/) · [Rava dosa](https://rakskitchen.net/rava-dosa-recipe-how-to-make-rava-dosa-soaking-method/)
- **South Indian breakfast and snacks** include the published Rava idli variation. Dosa, Uttapam, and Kerala Appam have breakfast references. [Rava idli](https://www.vegrecipesofindia.com/rava-idli-recipe-quick-rava-idli/) · [Dosa](https://www.vegrecipesofindia.com/dosa-recipe-dosa-batter-recipe/) · [Uttapam](https://www.indianhealthyrecipes.com/uttapam-recipe-uthappam/) · [Appam](https://www.vegrecipesofindia.com/appam-recipe-kerala-appam/)
- **South Indian lunch and main dishes** include lemon rice, which the source describes as a light lunch or breakfast. Sambar rice and curd rice use the main-dish category without assigning a specific meal time. [Lemon rice](https://www.vegrecipesofindia.com/lemon-rice/) · [Sambar rice](https://www.vegrecipesofindia.com/sambar-rice-recipe-sambar-sadam/) · [Curd rice](https://www.vegrecipesofindia.com/curd-rice/)
- **North Indian breakfast, lunch, and dinner** include Aloo paratha, for which the source describes all three serving contexts. Besan chilla is a breakfast or snack. Aloo gobi is referenced as a main dish and family dinner. Chana masala is listed as a main dish. [Aloo paratha](https://www.vegrecipesofindia.com/aloo-paratha-indian-bread-stuffed-with-potato-filling/) · [Besan chilla](https://www.vegrecipesofindia.com/besan-cheela-recipe-besan-chilla/) · [Aloo gobi](https://www.vegrecipesofindia.com/aloo-gobi-recipe-punjabialoo-gobi/) · [Chana masala](https://www.vegrecipesofindia.com/chana-masala-recipe/)
- **North Indian snacks** include Aloo chaat and Punjabi aloo samosa. [Aloo chaat](https://www.vegrecipesofindia.com/aloo-chaat-recipe/) · [Punjabi samosa](https://www.vegrecipesofindia.com/samosa-recipe-punjabi-samosa/)

Regional dishes have no prefilled ingredient weights or calories. Use the weighed-recipe editor to build an estimate from the actual ingredients and cooked yield. Use a catalog food only if its preparation matches the ingredient you weighed. A complete estimate requires all eaten ingredients, including any retained oil and sides.

Milk tea and milk coffee use editable example quantities of USDA brewed black tea (FDC 173227) or brewed coffee (FDC 171890), whole milk (FDC 171265) and optional granulated sugar (FDC 169655). The sugar shortcut uses USDA portion row 85287, which assigns 4.2 g to one teaspoon. The app sums kcal per 100 g multiplied by each entered ingredient weight divided by 100. No added sugar is selected by default.
