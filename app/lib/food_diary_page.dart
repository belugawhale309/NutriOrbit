import 'package:flutter/material.dart';

import 'food_diary.dart';
import 'indian_menu.dart';
import 'weighed_recipe_dialog.dart';

class FoodDiaryPage extends StatefulWidget {
  const FoodDiaryPage({required this.date, required this.diary, super.key});
  final DateTime date;
  final FoodDiary diary;

  @override
  State<FoodDiaryPage> createState() => _FoodDiaryPageState();
}

class _FoodDiaryPageState extends State<FoodDiaryPage> {
  late Future<List<CatalogFood>> _catalog;
  AssetBundle? _bundle;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (_bundle != bundle) {
      _bundle = bundle;
      _catalog = _load();
    }
  }

  Future<List<CatalogFood>> _load() async {
    final input = await _bundle!.loadString(
      'assets/sr_legacy_foods.json',
      cache: false,
    );
    return CatalogFood.decodeCatalog(input);
  }

  Future<void> _logPortion(FoodItem food, {FoodEntry? entry}) async {
    final date = widget.date;
    final diary = widget.diary;
    final grams = await showDialog<double>(
      context: context,
      builder: (_) => _PortionDialog(food: food, initialGrams: entry?.grams),
    );
    if (!mounted || grams == null) return;
    setState(() {
      if (entry == null) {
        diary.add(date, food, grams);
      } else {
        diary.editPortion(date, entry, grams);
      }
    });
  }

  Future<void> _createRecipe(
    List<CatalogFood> catalog, {
    String initialTitle = '',
  }) async {
    final diary = widget.diary;
    final recipe = await showDialog<WeighedRecipe>(
      context: context,
      builder: (_) =>
          WeighedRecipeDialog(catalog: catalog, initialTitle: initialTitle),
    );
    if (!mounted || recipe == null || widget.diary != diary) return;
    setState(() {
      diary.saveRecipe(recipe);
      _search.clear();
    });
  }

  Future<void> _browseMenus(List<CatalogFood> catalog) async {
    final diary = widget.diary;
    final date = widget.date;
    final item = await Navigator.of(context).push<IndianMenuItem>(
      MaterialPageRoute(
        builder: (context) =>
            IndianMenuBrowser(onSelect: (item) => Navigator.pop(context, item)),
      ),
    );
    if (!mounted ||
        item == null ||
        widget.diary != diary ||
        widget.date != date) {
      return;
    }
    await _logMenuItem(item, catalog);
  }

  Future<void> _logMenuItem(
    IndianMenuItem item,
    List<CatalogFood> catalog,
  ) async {
    final diary = widget.diary;
    final date = widget.date;
    if (item.sourceUrl.isNotEmpty) {
      final buildRecipe = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(item.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.description),
              const SizedBox(height: 8),
              Text('Recipe reference from ${item.sourceName}'),
              SelectableText(item.sourceUrl),
              const SizedBox(height: 12),
              const Text(
                'Calories depend on your ingredients and cooked yield. '
                'Use your own weights and include everything you eat.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Build weighed recipe'),
            ),
          ],
        ),
      );
      if (mounted &&
          buildRecipe == true &&
          widget.diary == diary &&
          widget.date == date) {
        await _createRecipe(catalog, initialTitle: item.name);
      }
      return;
    }
    final recipe = await showDialog<WeighedRecipe>(
      context: context,
      builder: (_) => IndianMenuPortion(item: item, catalog: catalog),
    );
    if (!mounted ||
        recipe == null ||
        widget.diary != diary ||
        widget.date != date) {
      return;
    }
    setState(() => diary.add(date, recipe, recipe.cookedGrams));
  }

  Future<void> _repeatDay(DateTime source) async {
    final date = widget.date;
    final diary = widget.diary;
    final localizations = MaterialLocalizations.of(context);
    final sourceLabel = localizations.formatMediumDate(source);
    final targetLabel = localizations.formatMediumDate(date);
    final entries = diary.entriesFor(source);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Repeat food from $sourceLabel?'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Copy these portions to $targetLabel. You can edit them after copying.',
            ),
            const SizedBox(height: 12),
            for (final entry in entries)
              Text('${entry.food.title} · ${entry.grams} g'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Copy entries'),
          ),
        ],
      ),
    );
    if (!mounted ||
        confirmed != true ||
        widget.diary != diary ||
        widget.date != date) {
      return;
    }
    setState(() => diary.repeatDay(source, date));
  }

  @override
  Widget build(BuildContext context) {
    final diary = widget.diary;
    final entries = diary.entriesFor(widget.date);
    final previousDay = entries.isEmpty
        ? widget.diary.mostRecentDayBefore(widget.date)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Meal entries', style: Theme.of(context).textTheme.titleLarge),
        if (entries.isEmpty) const Text('No food logged for this date.'),
        if (previousDay != null)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _repeatDay(previousDay),
              icon: const Icon(Icons.history),
              label: const Text('Repeat last logged day'),
            ),
          ),
        for (final entry in entries)
          ListTile(
            title: Text(entry.food.title),
            subtitle: Text(
              '${entry.grams.toStringAsFixed(1)} g · '
              '${entry.amount(Nutrient.energyKcal).round()} kcal',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit portion for ${entry.food.title}',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _logPortion(entry.food, entry: entry),
                ),
                IconButton(
                  tooltip: 'Remove ${entry.food.title}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      setState(() => widget.diary.remove(widget.date, entry)),
                ),
              ],
            ),
          ),
        if (entries.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final nutrient in Nutrient.values)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(_totalLabel(nutrient, entries)),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 24),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Search food in English or Tamil',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder(
          future: _catalog,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListTile(
                title: const Text('The food catalog failed to load.'),
                trailing: TextButton(
                  onPressed: () => setState(() => _catalog = _load()),
                  child: const Text('Retry'),
                ),
              );
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            final catalog = snapshot.data!;
            final query = _search.text.trim();
            final menuMatches = query.isEmpty
                ? const <IndianMenuItem>[]
                : indianMenu.where((item) => item.matches(query)).toList();
            final foods = [
              ...diary.recipes.where((food) => food.matches(_search.text)),
              ...catalog.where((food) => food.matches(_search.text)),
            ];
            return Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () => _browseMenus(catalog),
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text('Browse Indian menus'),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _createRecipe(catalog),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Create recipe'),
                  ),
                ),
                if (foods.isEmpty && menuMatches.isEmpty)
                  const Text('No matching foods.'),
                for (final item in menuMatches)
                  ListTile(
                    title: Text(item.name),
                    subtitle: Text(item.description),
                    trailing: Icon(
                      item.sourceUrl.isEmpty
                          ? Icons.calculate_outlined
                          : Icons.menu_book_outlined,
                    ),
                    onTap: () => _logMenuItem(item, catalog),
                  ),
                for (final food in foods)
                  ListTile(
                    title: Text(food.title),
                    subtitle: Text(food.description),
                    trailing: food is WeighedRecipe
                        ? IconButton(
                            tooltip: 'Remove saved recipe ${food.title}',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                setState(() => diary.removeRecipe(food)),
                          )
                        : const Icon(Icons.add),
                    onTap: () => _logPortion(food),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _totalLabel(Nutrient nutrient, List<FoodEntry> entries) {
    final total = entries.fold<double>(
      0,
      (sum, entry) => sum + entry.amount(nutrient),
    );
    final precision = nutrient.unit == 'g' ? 1 : 0;
    return '${nutrient.label} ${total.toStringAsFixed(precision)} ${nutrient.unit}';
  }
}

class _PortionDialog extends StatefulWidget {
  const _PortionDialog({required this.food, this.initialGrams});
  final FoodItem food;
  final double? initialGrams;

  @override
  State<_PortionDialog> createState() => _PortionDialogState();
}

class _PortionDialogState extends State<_PortionDialog> {
  final _form = GlobalKey<FormState>();
  late final _grams = TextEditingController(
    text: widget.initialGrams == null ? '' : _formatGrams(widget.initialGrams!),
  );

  String _formatGrams(double grams) =>
      grams.toString().replaceFirst(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    _grams.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    return AlertDialog(
      scrollable: true,
      title: Text(food.title),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(food.description),
            const SizedBox(height: 8),
            if (food is CatalogFood)
              Text('USDA FoodData Central · SR Legacy (2018) · FDC ${food.id}')
            else if (food is WeighedRecipe) ...[
              const Text(
                'Ingredient estimates from USDA FoodData Central · SR Legacy (2018)',
              ),
              for (final item in food.ingredients)
                Text(
                  '${item.food.title} · ${_formatGrams(item.grams)} g · FDC ${item.food.id}',
                ),
              const Text(
                'Estimates assume the listed ingredients are retained.',
              ),
            ],
            const SizedBox(height: 8),
            Text(
              '${food.per100G[Nutrient.energyKcal]!.round()} kcal per 100 g. '
              'Values are for the preparation described above.',
            ),
            if (food.portions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('USDA portion estimates'),
              Wrap(
                spacing: 8,
                children: [
                  for (final portion in food.portions)
                    OutlinedButton(
                      onPressed: () =>
                          _grams.text = _formatGrams(portion.grams),
                      child: Text(
                        '${_formatGrams(portion.amount)} ${portion.unit} · ${_formatGrams(portion.grams)} g',
                      ),
                    ),
                ],
              ),
              const Text('Adjust the grams to match your serving.'),
            ],
            TextFormField(
              controller: _grams,
              decoration: const InputDecoration(labelText: 'Portion in grams'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (input) =>
                  FoodDiary.validPortionFor(
                    food,
                    double.tryParse(input?.trim() ?? ''),
                  )
                  ? null
                  : food is WeighedRecipe
                  ? 'Enter more than 0 and up to ${_formatGrams(food.cookedGrams)} g.'
                  : 'Enter an amount greater than 0 and up to 10,000 g.',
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
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.pop(context, double.parse(_grams.text.trim()));
            }
          },
          child: Text(
            widget.initialGrams == null ? 'Log food' : 'Save portion',
          ),
        ),
      ],
    );
  }
}
