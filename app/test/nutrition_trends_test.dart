import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/food_diary.dart';
import 'package:nutri_orbit/nutrition_trends.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<CatalogFood> sesameOil() async {
    final catalog = await rootBundle.loadString('assets/sr_legacy_foods.json');
    return CatalogFood.decodeCatalog(
      catalog,
    ).singleWhere((food) => food.id == 171016);
  }

  test(
    'history spans calendar boundaries and separates missing from zero',
    () async {
      final food = await sesameOil();
      final diary = FoodDiary()
        ..add(DateTime(2026, 10, 31, 23, 45), food, 10)
        ..add(DateTime(2026, 11, 2), food, 20)
        ..add(DateTime(2026, 11, 3), food, 100);

      final days = nutritionHistory(
        diary,
        endDate: DateTime(2026, 11, 2, 12),
        days: 3,
      );
      expect(days.map((day) => day.date), [
        DateTime(2026, 10, 31),
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 2),
      ]);
      expect(days.map((day) => day.hasEntries), [true, false, true]);
      expect(days.first.totals[Nutrient.sodiumMg], 0);
      expect(days.last.totals[Nutrient.energyKcal], closeTo(176.8, 0.001));
    },
  );

  testWidgets(
    'changes time range, nutrient and date without counting missing days',
    (tester) async {
      final oil = (await tester.runAsync(sesameOil))!;
      final diary = FoodDiary()
        ..add(DateTime(2026, 12, 9), oil, 10)
        ..add(DateTime(2026, 12, 11), oil, 30);

      tester.view.physicalSize = const Size(320, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: NutritionTrends(
                diary: diary,
                endDate: DateTime(2026, 12, 11),
              ),
            ),
          ),
        ),
      );

      expect(find.text('2 of 7 days with food entries'), findsOneWidget);
      expect(
        find.text('Energy average on logged days · 177 kcal'),
        findsOneWidget,
      );
      await tester.tap(find.text('Thursday, December 10, 2026'));
      await tester.pumpAndSettle();
      expect(find.text('No food logged on this day.'), findsOneWidget);

      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 day with food entries'), findsOneWidget);
      expect(
        find.text('Energy average on logged days · 265 kcal'),
        findsOneWidget,
      );

      await tester.tap(find.byType(DropdownButtonFormField<Nutrient>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sodium').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Sodium average on logged days · 0 mg'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
