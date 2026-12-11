import 'dart:convert';

import 'hydration_log.dart';

enum Nutrient {
  energyKcal('Energy', 'kcal'),
  proteinG('Protein', 'g'),
  carbohydrateG('Carbohydrate', 'g'),
  fatG('Fat', 'g'),
  fibreG('Fibre', 'g'),
  sodiumMg('Sodium', 'mg');

  const Nutrient(this.label, this.unit);
  final String label;
  final String unit;
}

class FoodPortion {
  const FoodPortion._(this.id, this.amount, this.unit, this.grams);

  final int id;
  final double amount;
  final String unit;
  final double grams;
}

sealed class FoodItem {
  String get title;
  String get description;
  Map<Nutrient, double> get per100G;
  List<FoodPortion> get portions => const [];
  List<String> get aliases => const [];

  bool matches(String input) {
    final searchable = [title, description, ...aliases].join(' ').toLowerCase();
    final words = input.trim().toLowerCase().split(RegExp(r'\s+'));
    return words.every(searchable.contains);
  }
}

class CatalogFood extends FoodItem {
  CatalogFood._(
    this.id,
    this.title,
    this.description,
    this.aliases,
    this.per100G,
    this.portions,
  );

  final int id;
  @override
  final String title;
  @override
  final String description;
  @override
  final List<String> aliases;
  @override
  final Map<Nutrient, double> per100G;
  @override
  final List<FoodPortion> portions;

  static List<CatalogFood> decodeCatalog(String input) {
    final rows = (jsonDecode(input) as List).cast<Map<String, dynamic>>();
    return List.unmodifiable(
      rows.map((row) {
        final values = row['per100G'] as Map<String, dynamic>;
        return CatalogFood._(
          row['fdcId'] as int,
          row['title'] as String,
          row['description'] as String,
          List.unmodifiable((row['aliases'] as List).cast<String>()),
          Map.unmodifiable({
            for (final nutrient in Nutrient.values)
              nutrient: (values[nutrient.name] as num).toDouble(),
          }),
          List.unmodifiable(
            ((row['portions'] as List?) ?? const []).map((portion) {
              final data = portion as Map<String, dynamic>;
              final grams = (data['grams'] as num).toDouble();
              final amount = (data['amount'] as num?)?.toDouble() ?? 1;
              if (!FoodDiary.validPortion(grams) ||
                  !amount.isFinite ||
                  amount <= 0) {
                throw const FormatException('Invalid catalog portion weight.');
              }
              return FoodPortion._(
                data['id'] as int,
                amount,
                data['unit'] as String,
                grams,
              );
            }),
          ),
        );
      }),
    );
  }
}

typedef RecipeIngredient = ({CatalogFood food, double grams});

class WeighedRecipe extends FoodItem {
  WeighedRecipe({
    required String title,
    required Iterable<RecipeIngredient> ingredients,
    required this.cookedGrams,
  }) : title = title.trim(),
       ingredients = List.unmodifiable(ingredients) {
    if (!validTitle(this.title) ||
        !validYield(cookedGrams) ||
        this.ingredients.isEmpty ||
        this.ingredients.length > maxIngredients ||
        this.ingredients.any(
          (ingredient) => !FoodDiary.validPortion(ingredient.grams),
        )) {
      throw ArgumentError('Invalid recipe name, ingredients or cooked yield.');
    }
    per100G = Map.unmodifiable({
      for (final nutrient in Nutrient.values)
        nutrient: this.ingredients.fold<double>(
          0,
          (total, item) =>
              total + item.food.per100G[nutrient]! * item.grams / cookedGrams,
        ),
    });
  }

  static const maxIngredients = 20;
  static bool validTitle(String title) =>
      title.trim().isNotEmpty && title.trim().length <= 80;
  static bool validYield(double? grams) =>
      grams != null && grams >= 1 && FoodDiary.validPortion(grams);

  @override
  final String title;
  final List<RecipeIngredient> ingredients;
  final double cookedGrams;
  @override
  late final Map<Nutrient, double> per100G;
  @override
  String get description =>
      'Weighed recipe · ${ingredients.length} ingredient${ingredients.length == 1 ? '' : 's'} · $cookedGrams g cooked';
}

class FoodEntry {
  const FoodEntry._(this.food, this.grams);
  final FoodItem food;
  final double grams;

  double amount(Nutrient nutrient) => food.per100G[nutrient]! * grams / 100;
}

class FoodDiary {
  final Map<DateTime, List<FoodEntry>> _entries = {};
  final List<WeighedRecipe> _recipes = [];

  List<WeighedRecipe> get recipes => List.unmodifiable(_recipes);
  void saveRecipe(WeighedRecipe recipe) => _recipes.add(recipe);
  void removeRecipe(WeighedRecipe recipe) => _recipes.remove(recipe);

  static bool validPortion(double? grams) =>
      grams != null && grams.isFinite && grams > 0 && grams <= 10000;

  static bool validPortionFor(FoodItem food, double? grams) =>
      validPortion(grams) &&
      (food is! WeighedRecipe || grams! <= food.cookedGrams);

  List<FoodEntry> entriesFor(DateTime date) =>
      List.unmodifiable(_entries[localCalendarDay(date)] ?? const []);

  DateTime? mostRecentDayBefore(DateTime date) {
    final target = localCalendarDay(date);
    DateTime? latest;
    for (final day in _entries.keys) {
      if (day.isBefore(target) && (latest == null || day.isAfter(latest))) {
        latest = day;
      }
    }
    return latest;
  }

  bool repeatDay(DateTime sourceDate, DateTime targetDate) {
    final source = localCalendarDay(sourceDate);
    final target = localCalendarDay(targetDate);
    final entries = _entries[source];
    if (!source.isBefore(target) ||
        entries == null ||
        _entries.containsKey(target)) {
      return false;
    }
    _entries[target] = [
      for (final entry in entries) FoodEntry._(entry.food, entry.grams),
    ];
    return true;
  }

  void add(DateTime date, FoodItem food, double grams) {
    final day = localCalendarDay(date);
    final entry = _checkedEntry(food, grams);
    (_entries[day] ??= []).add(entry);
  }

  bool editPortion(DateTime date, FoodEntry entry, double grams) {
    final entries = _entries[localCalendarDay(date)];
    if (entries == null) return false;
    final index = entries.indexOf(entry);
    if (index == -1) return false;
    entries[index] = _checkedEntry(entry.food, grams);
    return true;
  }

  FoodEntry _checkedEntry(FoodItem food, double grams) {
    if (!validPortionFor(food, grams)) {
      throw ArgumentError('Enter a valid amount in grams.');
    }
    return FoodEntry._(food, grams);
  }

  void remove(DateTime date, FoodEntry entry) {
    final day = localCalendarDay(date);
    _entries[day]?.remove(entry);
    if (_entries[day]?.isEmpty == true) _entries.remove(day);
  }
}
