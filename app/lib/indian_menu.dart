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
  drinks('Drinks');

  const MenuMeal(this.label);
  final String label;
}

class IndianMenuItem {
  const IndianMenuItem(
    this.name,
    this.region,
    this.meal,
    this.weights, {
    this.alias = '',
    this.cookedYield,
  });

  final String name;
  final MenuRegion? region;
  final MenuMeal meal;
  final Map<int, double> weights;
  final String alias;
  final double? cookedYield;

  bool matches(String query) {
    final searchable = '$name $alias ${region?.label ?? ''} ${meal.label}'
        .toLowerCase();
    return query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .every(searchable.contains);
  }
}

// Grams for one illustrative home-style serving. IDs refer to USDA SR Legacy.
const indianMenu = [
  IndianMenuItem(
    'Rava idli',
    MenuRegion.south,
    MenuMeal.breakfast,
    {168933: 45, 171284: 55, 170394: 15, 171016: 3, 170929: 1},
    alias: 'ரவா இட்லி steamed semolina',
    cookedYield: 125,
  ),
  IndianMenuItem(
    'Vegetable rava upma',
    MenuRegion.south,
    MenuMeal.breakfast,
    {168933: 50, 170394: 20, 170420: 20, 170000: 15, 171016: 5, 170929: 1},
    alias: 'உப்புமா semolina',
    cookedYield: 180,
  ),
  IndianMenuItem(
    'Moong dal dosa',
    MenuRegion.south,
    MenuMeal.breakfast,
    {174256: 50, 170000: 15, 171016: 5, 170923: 1},
    alias: 'pesarattu தோசை',
    cookedYield: 120,
  ),
  IndianMenuItem(
    'Ven pongal',
    MenuRegion.south,
    MenuMeal.breakfast,
    {169757: 125, 174257: 55, 171016: 5, 170923: 1},
    alias: 'வெண் பொங்கல் rice moong',
  ),
  IndianMenuItem('Sambar rice', MenuRegion.south, MenuMeal.lunch, {
    169757: 145,
    172437: 60,
    170394: 25,
    169261: 25,
    167763: 5,
    171016: 5,
    172231: 1,
  }, alias: 'சாம்பார் சாதம்'),
  IndianMenuItem('Lemon rice', MenuRegion.south, MenuMeal.lunch, {
    169757: 160,
    167747: 12,
    171016: 6,
    170929: 1,
    172231: 1,
  }, alias: 'எலுமிச்சை சாதம்'),
  IndianMenuItem('Curd rice', MenuRegion.south, MenuMeal.lunch, {
    169757: 150,
    171284: 95,
    171016: 3,
    170929: 1,
  }, alias: 'thayir sadam தயிர் சாதம்'),
  IndianMenuItem(
    'Chickpea sundal',
    MenuRegion.south,
    MenuMeal.snacks,
    {173757: 100, 170169: 12, 171016: 4, 170929: 1},
    alias: 'சுண்டல் kondakadalai',
  ),
  IndianMenuItem(
    'Egg poriyal with chapati',
    MenuRegion.south,
    MenuMeal.dinner,
    {173424: 100, 170000: 30, 171016: 5, 172231: 1, 171844: 68},
    alias: 'முட்டை பொரியல்',
  ),
  IndianMenuItem(
    'Rice noodles with coconut',
    MenuRegion.south,
    MenuMeal.dinner,
    {168914: 145, 170169: 20, 171016: 4, 170929: 1},
    alias: 'தேங்காய்',
  ),
  IndianMenuItem(
    'Besan chilla',
    MenuRegion.north,
    MenuMeal.breakfast,
    {174288: 55, 170000: 20, 170457: 20, 171016: 5, 170923: 1},
    alias: 'cheela chickpea pancake',
    cookedYield: 150,
  ),
  IndianMenuItem('Paratha with curd', MenuRegion.north, MenuMeal.breakfast, {
    174076: 79,
    171284: 80,
  }, alias: 'dahi paratha'),
  IndianMenuItem('Dal chawal', MenuRegion.north, MenuMeal.lunch, {
    172421: 120,
    169757: 150,
    170457: 25,
    170000: 20,
    171016: 5,
    170923: 1,
  }, alias: 'lentil rice'),
  IndianMenuItem(
    'Chana masala with rice',
    MenuRegion.north,
    MenuMeal.lunch,
    {
      173757: 120,
      169757: 135,
      170457: 60,
      170000: 30,
      171016: 6,
      170923: 1,
      172231: 1,
    },
    alias: 'chole chickpea',
  ),
  IndianMenuItem('Chana chaat', MenuRegion.north, MenuMeal.snacks, {
    173757: 100,
    170000: 20,
    170457: 30,
    167747: 8,
    169997: 4,
  }, alias: 'chickpea snack'),
  IndianMenuItem('Aloo chaat', MenuRegion.north, MenuMeal.snacks, {
    170438: 120,
    170000: 20,
    167747: 10,
    171016: 5,
    170923: 1,
  }, alias: 'potato snack'),
  IndianMenuItem('Aloo gobi with roti', MenuRegion.north, MenuMeal.dinner, {
    170438: 85,
    170397: 85,
    170000: 20,
    170457: 30,
    171016: 6,
    170923: 1,
    172231: 1,
    171844: 68,
  }),
  IndianMenuItem('Aloo matar with roti', MenuRegion.north, MenuMeal.dinner, {
    170438: 100,
    170420: 80,
    170457: 50,
    170000: 25,
    171016: 6,
    170923: 1,
    171844: 68,
  }),
  IndianMenuItem('Milk tea', null, MenuMeal.drinks, {
    173227: 150,
    171265: 50,
    169655: 0,
  }, alias: 'chai milk tea பால் தேநீர்'),
  IndianMenuItem('Milk coffee', null, MenuMeal.drinks, {
    171890: 120,
    171265: 80,
    169655: 0,
  }, alias: 'filter coffee பால் காபி'),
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
          (_meal == null || item.meal == _meal),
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
                  subtitle: Text(
                    [
                      if (item.region case final region?) region.label,
                      item.meal.label,
                    ].join(' · '),
                  ),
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
    for (final entry in widget.item.weights.entries)
      entry.key: TextEditingController(text: _format(entry.value)),
  };
  late final _cooked = TextEditingController(
    text: _format(
      widget.item.cookedYield ??
          widget.item.weights.values.fold(0.0, (a, b) => a + b),
    ),
  );
  double _servings = 1;

  String _format(double value) =>
      value.toString().replaceFirst(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    for (final controller in _weights.values) {
      controller.dispose();
    }
    _cooked.dispose();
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
    final yieldGrams = widget.item.meal == MenuMeal.drinks
        ? ingredients.fold(0.0, (sum, line) => sum + line.grams)
        : (_grams(_cooked.text) ?? 0) * _servings;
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
              'Illustrative recipe using USDA ingredients. Adjust grams for your preparation. Use 0 to omit an ingredient.',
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
            if (widget.item.meal != MenuMeal.drinks)
              TextFormField(
                controller: _cooked,
                decoration: const InputDecoration(
                  labelText: 'Cooked serving weight (g)',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) =>
                    (_grams(value) ?? 0) < 1 ? 'Enter 1 to 5,000 g.' : null,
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
