import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/family_diary.dart';
import 'package:nutri_orbit/food_diary.dart';
import 'package:nutri_orbit/main.dart';

class _CatalogBundle extends CachingAssetBundle {
  _CatalogBundle(this.catalog);
  final ByteData catalog;

  @override
  Future<ByteData> load(String key) => key == 'assets/sr_legacy_foods.json'
      ? SynchronousFuture(catalog)
      : rootBundle.load(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'USDA records scale by portion and stay in their profile and date',
    () async {
      final catalog = CatalogFood.decodeCatalog(
        await rootBundle.loadString('assets/sr_legacy_foods.json'),
      );
      expect(catalog.map((food) => food.id).toSet(), hasLength(9));
      final food = catalog.singleWhere((food) => food.id == 172437);
      expect(food.matches('துவரம் பருப்பு'), isTrue);
      expect(food.matches('RED GRAM'), isTrue);
      expect(food.per100G[Nutrient.energyKcal], 121);
      expect(food.per100G[Nutrient.proteinG], 6.76);

      final family = FamilyDiary();
      final guest = family.add(
        name: 'Adult test',
        role: ProfileRole.adult,
        hasConsent: true,
      );
      final child = family.add(
        name: 'Child test',
        role: ProfileRole.child,
        hasConsent: true,
      );
      final log = family.foodDiary(guest.id);
      final date = DateTime(2026, 12, 11);
      log.add(date, food, 175);
      final entry = log.entriesFor(date).single;
      expect(entry.amount(Nutrient.energyKcal), 211.75);
      expect(entry.amount(Nutrient.proteinG), closeTo(11.83, 0.001));
      expect(family.foodDiary(FamilyDiary.self.id).entriesFor(date), isEmpty);
      expect(log.entriesFor(DateTime(2026, 12, 10)), isEmpty);
      expect(() => family.foodDiary(child.id), throwsStateError);
      expect(() => log.add(date, food, double.infinity), throwsArgumentError);
      log.remove(date, entry);
      expect(log.entriesFor(date), isEmpty);
    },
  );

  testWidgets(
    'Tamil search locates licensed food and logs a measured portion',
    (tester) async {
      final catalog = await tester.runAsync(
        () => rootBundle.load('assets/sr_legacy_foods.json'),
      );
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _CatalogBundle(catalog!),
          child: const NutriOrbit(),
        ),
      );
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'துவரம்');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Boiled pigeon peas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('FDC 172437'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '175');
      await tester.tap(find.widgetWithText(FilledButton, 'Log food'));
      await tester.pumpAndSettle();
      expect(find.text('175.0 g · 212 kcal'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove Boiled pigeon peas'));
      await tester.pumpAndSettle();
      expect(find.text('No food logged for this date.'), findsOneWidget);
    },
  );
}
