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
  const FoodPortion._(this.id, this.unit, this.grams);

  final int id;
  final String unit;
  final double grams;
}

class CatalogFood {
  CatalogFood._(
    this.id,
    this.title,
    this.description,
    this.aliases,
    this.per100G,
    this.portions,
  );

  final int id;
  final String title;
  final String description;
  final List<String> aliases;
  final Map<Nutrient, double> per100G;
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
              if (!FoodDiary.validPortion(grams)) {
                throw const FormatException('Invalid catalog portion weight.');
              }
              return FoodPortion._(
                data['id'] as int,
                data['unit'] as String,
                grams,
              );
            }),
          ),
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

  void add(DateTime date, CatalogFood food, double grams) {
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

  FoodEntry _checkedEntry(CatalogFood food, double grams) {
    if (!validPortion(grams)) {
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
