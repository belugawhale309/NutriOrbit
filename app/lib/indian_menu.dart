import 'package:flutter/material.dart';

import 'food_diary.dart';

enum MenuRegion {
  south('South India'),
  north('North India');

  const MenuRegion(this.label);
  final String label;
}

enum MenuMeal {
  breakfast('Breakfast'),
  lunch('Lunch'),
  snacks('Snacks'),
  dinner('Dinner'),
  main('Main dishes'),
  drinks('Drinks');

  const MenuMeal(this.label);
  final String label;
}

class IndianMenuItem {
  const IndianMenuItem.recipe(
    this.name,
    this.region,
    this.meals, {
    required this.sourceName,
    required this.sourceUrl,
    this.alias = '',
  }) : drinkWeights = const {};

  const IndianMenuItem.drink(this.name, this.drinkWeights, {this.alias = ''})
    : region = null,
      meals = const {MenuMeal.drinks},
      sourceName = 'USDA FoodData Central',
      sourceUrl = '';

  final String name;
  final MenuRegion? region;
  final Set<MenuMeal> meals;
  final String sourceName;
  final String sourceUrl;
  final Map<int, double> drinkWeights;
  final String alias;

  String get description => [
    if (region case final value?) value.label,
    ...meals.map((meal) => meal.label),
  ].join(' · ');

  bool matches(String query) {
    final searchable = '$name $alias $description'.toLowerCase();
    return query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every(searchable.contains);
  }
}

// Meal labels come from the cited recipe's text, taxonomy, or category.
const _dassana = 'Dassana’s Veg Recipes';
const indianMenu = [
  IndianMenuItem.recipe(
    'Adai',
    MenuRegion.south,
    {MenuMeal.breakfast, MenuMeal.dinner},
    sourceName: 'Raks Kitchen',
    sourceUrl: 'https://rakskitchen.net/adai-recipe-how-to-make-adai/',
    alias: 'அடை Tamil Nadu',
  ),
  IndianMenuItem.recipe(
    'Rava dosa',
    MenuRegion.south,
    {MenuMeal.breakfast, MenuMeal.dinner},
    sourceName: 'Raks Kitchen',
    sourceUrl:
        'https://rakskitchen.net/rava-dosa-recipe-how-to-make-rava-dosa-soaking-method/',
    alias: 'ரவா தோசை semolina dosa',
  ),
  IndianMenuItem.recipe(
    'Rava idli',
    MenuRegion.south,
    {MenuMeal.breakfast, MenuMeal.snacks},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/rava-idli-recipe-quick-rava-idli/',
    alias: 'ரவா இட்லி steamed semolina',
  ),
  IndianMenuItem.recipe(
    'Dosa',
    MenuRegion.south,
    {MenuMeal.breakfast},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/dosa-recipe-dosa-batter-recipe/',
    alias: 'தோசை dosai',
  ),
  IndianMenuItem.recipe(
    'Uttapam',
    MenuRegion.south,
    {MenuMeal.breakfast},
    sourceName: 'Swasthi’s Recipes',
    sourceUrl: 'https://www.indianhealthyrecipes.com/uttapam-recipe-uthappam/',
    alias: 'ஊத்தப்பம் uthappam',
  ),
  IndianMenuItem.recipe(
    'Appam',
    MenuRegion.south,
    {MenuMeal.breakfast},
    sourceName: _dassana,
    sourceUrl: 'https://www.vegrecipesofindia.com/appam-recipe-kerala-appam/',
    alias: 'ஆப்பம் palappam Kerala',
  ),
  IndianMenuItem.recipe(
    'Lemon rice',
    MenuRegion.south,
    {MenuMeal.breakfast, MenuMeal.lunch},
    sourceName: _dassana,
    sourceUrl: 'https://www.vegrecipesofindia.com/lemon-rice/',
    alias: 'எலுமிச்சை சாதம் chitranna',
  ),
  IndianMenuItem.recipe(
    'Sambar rice',
    MenuRegion.south,
    {MenuMeal.main},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/sambar-rice-recipe-sambar-sadam/',
    alias: 'சாம்பார் சாதம் Tamil Nadu',
  ),
  IndianMenuItem.recipe(
    'Curd rice',
    MenuRegion.south,
    {MenuMeal.main},
    sourceName: _dassana,
    sourceUrl: 'https://www.vegrecipesofindia.com/curd-rice/',
    alias: 'தயிர் சாதம் thayir sadam',
  ),
  IndianMenuItem.recipe(
    'Besan chilla',
    MenuRegion.north,
    {MenuMeal.breakfast, MenuMeal.snacks},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/besan-cheela-recipe-besan-chilla/',
    alias: 'cheela chickpea pancake',
  ),
  IndianMenuItem.recipe(
    'Aloo paratha',
    MenuRegion.north,
    {MenuMeal.breakfast, MenuMeal.lunch, MenuMeal.dinner},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/aloo-paratha-indian-bread-stuffed-with-potato-filling/',
    alias: 'Punjabi stuffed potato flatbread',
  ),
  IndianMenuItem.recipe(
    'Chana masala',
    MenuRegion.north,
    {MenuMeal.main},
    sourceName: _dassana,
    sourceUrl: 'https://www.vegrecipesofindia.com/chana-masala-recipe/',
    alias: 'Punjabi chole chickpea',
  ),
  IndianMenuItem.recipe(
    'Aloo chaat',
    MenuRegion.north,
    {MenuMeal.snacks},
    sourceName: _dassana,
    sourceUrl: 'https://www.vegrecipesofindia.com/aloo-chaat-recipe/',
    alias: 'potato snack',
  ),
  IndianMenuItem.recipe(
    'Punjabi aloo samosa',
    MenuRegion.north,
    {MenuMeal.snacks},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/samosa-recipe-punjabi-samosa/',
    alias: 'samosa',
  ),
  IndianMenuItem.recipe(
    'Aloo gobi',
    MenuRegion.north,
    {MenuMeal.dinner, MenuMeal.main},
    sourceName: _dassana,
    sourceUrl:
        'https://www.vegrecipesofindia.com/aloo-gobi-recipe-punjabialoo-gobi/',
    alias: 'Punjabi potato cauliflower',
  ),
  IndianMenuItem.drink('Milk tea', {
    173227: 150,
    171265: 50,
    169655: 0,
  }, alias: 'chai பால் தேநீர்'),
  IndianMenuItem.drink('Milk coffee', {
    171890: 120,
    171265: 80,
    169655: 0,
  }, alias: 'பால் காபி'),
];

class IndianMenuBrowser extends StatefulWidget {
  const IndianMenuBrowser({super.key, required this.onSelect});
  final ValueChanged<IndianMenuItem> onSelect;

  @override
  State<IndianMenuBrowser> createState() => _IndianMenuBrowserState();
}

class _IndianMenuBrowserState extends State<IndianMenuBrowser> {
  MenuRegion? _region;
  MenuMeal? _meal;

  @override
  Widget build(BuildContext context) {
    final matching = indianMenu.where(
      (item) =>
          (_region == null || item.region == null || item.region == _region) &&
          (_meal == null || item.meals.contains(_meal)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Indian menus')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All regions'),
                    selected: _region == null,
                    onSelected: (_) => setState(() => _region = null),
                  ),
                  for (final region in MenuRegion.values)
                    ChoiceChip(
                      label: Text(region.label),
                      selected: _region == region,
                      onSelected: (_) => setState(() => _region = region),
                    ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All meals'),
                    selected: _meal == null,
                    onSelected: (_) => setState(() => _meal = null),
                  ),
                  for (final meal in MenuMeal.values)
                    ChoiceChip(
                      label: Text(meal.label),
                      selected: _meal == meal,
                      onSelected: (_) => setState(() => _meal = meal),
                    ),
                ],
              ),
              for (final item in matching)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text(item.description),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => widget.onSelect(item),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class IndianMenuPortion extends StatefulWidget {
  const IndianMenuPortion({
    super.key,
    required this.item,
    required this.catalog,
  });
  final IndianMenuItem item;
  final List<CatalogFood> catalog;

  @override
  State<IndianMenuPortion> createState() => _IndianMenuPortionState();
}

class _IndianMenuPortionState extends State<IndianMenuPortion> {
  final _form = GlobalKey<FormState>();
  late final _foods = {for (final food in widget.catalog) food.id: food};
  late final _weights = {
    for (final entry in widget.item.drinkWeights.entries)
      entry.key: TextEditingController(text: _format(entry.value)),
  };
  double _servings = 1;

  String _format(double value) =>
      value.toString().replaceFirst(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    for (final controller in _weights.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _grams(String? input) {
    final amount = double.tryParse(input?.trim() ?? '');
    return amount != null && amount.isFinite && amount >= 0 && amount <= 5000
        ? amount
        : null;
  }

  WeighedRecipe? _recipe() {
    final ingredients = <RecipeIngredient>[];
    for (final entry in _weights.entries) {
      final grams = _grams(entry.value.text);
      final food = _foods[entry.key];
      if (grams == null || food == null) return null;
      if (grams > 0) ingredients.add((food: food, grams: grams * _servings));
    }
    final yieldGrams = ingredients.fold(0.0, (sum, line) => sum + line.grams);
    if (ingredients.isEmpty || !WeighedRecipe.validYield(yieldGrams)) {
      return null;
    }
    return WeighedRecipe(
      title: widget.item.name,
      ingredients: ingredients,
      cookedGrams: yieldGrams,
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe();
    final sugar = _foods[169655]?.portions
        .where((portion) => portion.id == 85287)
        .firstOrNull;
    final energy = recipe == null
        ? null
        : recipe.per100G[Nutrient.energyKcal]! * recipe.cookedGrams / 100;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.item.name),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Example drink quantities. Adjust the grams to match your cup. Use 0 for ingredients you leave out.',
            ),
            const SizedBox(height: 8),
            for (final entry in _weights.entries)
              TextFormField(
                controller: entry.value,
                decoration: InputDecoration(
                  labelText: '${_foods[entry.key]?.title ?? 'Ingredient'} (g)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) =>
                    _grams(value) == null ? 'Enter 0 to 5,000 g.' : null,
              ),
            if (_weights.containsKey(169655) && sugar != null)
              Wrap(
                spacing: 6,
                children: [
                  for (final spoons in [0, 1, 2])
                    OutlinedButton(
                      onPressed: () => setState(
                        () => _weights[169655]!.text = _format(
                          sugar.grams * spoons,
                        ),
                      ),
                      child: Text(
                        spoons == 0 ? 'No added sugar' : '$spoons tsp sugar',
                      ),
                    ),
                ],
              ),
            DropdownButtonFormField<double>(
              initialValue: _servings,
              decoration: const InputDecoration(labelText: 'Servings to log'),
              items: [
                for (final servings in [0.5, 1.0, 2.0])
                  DropdownMenuItem(
                    value: servings,
                    child: Text(_format(servings)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _servings = value);
              },
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                energy == null
                    ? 'Enter valid amounts for at least one ingredient.'
                    : 'Estimated ${energy.round()} kcal · ${recipe!.cookedGrams.toStringAsFixed(1)} g',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: recipe == null
              ? null
              : () {
                  if (_form.currentState!.validate()) {
                    Navigator.pop(context, recipe);
                  }
                },
          child: const Text('Log serving'),
        ),
      ],
    );
  }
}
