import 'package:flutter/material.dart';

import 'food_diary.dart';
import 'hydration_log.dart';

enum _TrendRange {
  day('Day', 1),
  week('7 days', 7),
  month('30 days', 30);

  const _TrendRange(this.label, this.days);
  final String label;
  final int days;
}

class NutritionDay {
  NutritionDay(this.date, List<FoodEntry> entries)
    : hasEntries = entries.isNotEmpty,
      totals = Map.unmodifiable({
        for (final nutrient in Nutrient.values)
          nutrient: entries.fold<double>(
            0,
            (sum, entry) => sum + entry.amount(nutrient),
          ),
      });

  final DateTime date;
  final bool hasEntries;
  final Map<Nutrient, double> totals;
}

List<NutritionDay> nutritionHistory(
  FoodDiary diary, {
  required DateTime endDate,
  required int days,
}) {
  final end = localCalendarDay(endDate);
  return [
    for (var offset = days - 1; offset >= 0; offset--)
      _dayFor(diary, DateTime(end.year, end.month, end.day - offset)),
  ];
}

NutritionDay _dayFor(FoodDiary diary, DateTime date) =>
    NutritionDay(date, diary.entriesFor(date));

class NutritionTrends extends StatefulWidget {
  const NutritionTrends({
    super.key,
    required this.diary,
    required this.endDate,
  });
  final FoodDiary diary;
  final DateTime endDate;

  @override
  State<NutritionTrends> createState() => _NutritionTrendsState();
}

class _NutritionTrendsState extends State<NutritionTrends> {
  _TrendRange _range = _TrendRange.week;
  Nutrient _nutrient = Nutrient.energyKcal;
  DateTime? _selectedDate;

  @override
  void didUpdateWidget(NutritionTrends oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.diary != widget.diary ||
        oldWidget.endDate != widget.endDate) {
      _selectedDate = null;
    }
  }

  String _amount(Nutrient nutrient, double amount) =>
      '${amount.toStringAsFixed(nutrient.unit == 'g' ? 1 : 0)} ${nutrient.unit}';

  @override
  Widget build(BuildContext context) {
    final days = nutritionHistory(
      widget.diary,
      endDate: widget.endDate,
      days: _range.days,
    );
    final logged = days.where((day) => day.hasEntries).toList();
    final selected = days.firstWhere(
      (day) => day.date == _selectedDate,
      orElse: () => logged.isEmpty ? days.last : logged.last,
    );
    final peak = logged.fold<double>(0, (max, day) {
      final value = day.totals[_nutrient]!;
      return value > max ? value : max;
    });
    final total = logged.fold<double>(
      0,
      (sum, day) => sum + day.totals[_nutrient]!,
    );
    final dates = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final range in _TrendRange.values)
              ChoiceChip(
                label: Text(range.label),
                selected: _range == range,
                onSelected: (_) => setState(() {
                  _range = range;
                  _selectedDate = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<Nutrient>(
          initialValue: _nutrient,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Nutrient'),
          items: [
            for (final nutrient in Nutrient.values)
              DropdownMenuItem(value: nutrient, child: Text(nutrient.label)),
          ],
          onChanged: (nutrient) {
            if (nutrient != null) setState(() => _nutrient = nutrient);
          },
        ),
        const SizedBox(height: 12),
        Text(
          '${logged.length} of ${days.length} ${days.length == 1 ? 'day' : 'days'} with food entries',
        ),
        if (logged.isEmpty)
          const Text('No food logged in this period.')
        else ...[
          Text(
            '${_nutrient.label} average on logged days · ${_amount(_nutrient, total / logged.length)}',
          ),
          const SizedBox(height: 8),
          Text(
            dates.formatFullDate(selected.date),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (selected.hasEntries)
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final nutrient in Nutrient.values)
                  Text(
                    '${nutrient.label} · ${_amount(nutrient, selected.totals[nutrient]!)}',
                  ),
              ],
            )
          else
            const Text('No food logged on this day.'),
          const SizedBox(height: 12),
          Text(
            '${_nutrient.label} by date',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final day in days.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: day == selected,
              title: Text(dates.formatFullDate(day.date)),
              trailing: Text(
                day.hasEntries
                    ? _amount(_nutrient, day.totals[_nutrient]!)
                    : 'No log',
              ),
              subtitle: day.hasEntries
                  ? ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: peak == 0 ? 0 : day.totals[_nutrient]! / peak,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    )
                  : null,
              onTap: () => setState(() => _selectedDate = day.date),
            ),
        ],
      ],
    );
  }
}
