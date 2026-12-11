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

class CatalogFood {
  CatalogFood._(
    this.id,
    this.title,
    this.description,
    this.aliases,
    this.per100G,
  );

  final int id;
  final String title;
  final String description;
  final List<String> aliases;
  final Map<Nutrient, double> per100G;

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
        );
      }),
    );
  }

  bool matches(String input) {
    final searchable = [title, description, ...aliases].join(' ').toLowerCase();
    final words = input.trim().toLowerCase().split(RegExp(r'\s+'));
    return words.every(searchable.contains);
  }
}

class FoodEntry {
  const FoodEntry._(this.food, this.grams);
  final CatalogFood food;
  final double grams;

  double amount(Nutrient nutrient) => food.per100G[nutrient]! * grams / 100;
}

class FoodDiary {
  final Map<DateTime, List<FoodEntry>> _entries = {};

  static bool validPortion(double? grams) =>
      grams != null && grams.isFinite && grams > 0 && grams <= 10000;

  List<FoodEntry> entriesFor(DateTime date) =>
      List.unmodifiable(_entries[localCalendarDay(date)] ?? const []);

  void add(DateTime date, CatalogFood food, double grams) {
    if (!validPortion(grams)) {
      throw ArgumentError('Enter a valid amount in grams.');
    }
    final day = localCalendarDay(date);
    (_entries[day] ??= []).add(FoodEntry._(food, grams));
  }

  void remove(DateTime date, FoodEntry entry) {
    final day = localCalendarDay(date);
    _entries[day]?.remove(entry);
    if (_entries[day]?.isEmpty == true) _entries.remove(day);
  }
}
