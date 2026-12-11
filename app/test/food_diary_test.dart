import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/family_diary.dart';
import 'package:nutri_orbit/food_diary.dart';
import 'package:nutri_orbit/food_diary_page.dart';
import 'package:nutri_orbit/indian_menu.dart';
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

  testWidgets(
    'browse regional meals and log milk tea with live sugar calories',
    (tester) async {
      final catalog = await tester.runAsync(
        () => rootBundle.load('assets/sr_legacy_foods.json'),
      );
      final diary = FoodDiary();
      final date = DateTime(2026, 12, 11);
      final recordIds = CatalogFood.decodeCatalog(
        utf8.decode(
          catalog!.buffer.asUint8List(
            catalog.offsetInBytes,
            catalog.lengthInBytes,
          ),
        ),
      ).map((food) => food.id).toSet();
      expect(
        indianMenu
            .expand((item) => item.drinkWeights.keys)
            .every(recordIds.contains),
        isTrue,
      );
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _CatalogBundle(catalog),
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FoodDiaryPage(date: date, diary: diary),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Browse Indian menus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('South India'));
      await tester.tap(find.text('Dinner'));
      await tester.pumpAndSettle();
      expect(find.text('Adai'), findsOneWidget);
      expect(find.text('Rava dosa'), findsOneWidget);
      expect(find.text('Egg poriyal with chapati'), findsNothing);
      expect(find.text('Rice noodles with coconut'), findsNothing);
      await tester.tap(find.text('Breakfast'));
      await tester.pumpAndSettle();
      expect(find.text('Rava idli'), findsOneWidget);
      expect(find.text('Besan chilla'), findsNothing);
      await tester.tap(find.text('Drinks'));
      await tester.pumpAndSettle();
      expect(find.text('Milk coffee'), findsOneWidget);
      await tester.tap(find.text('Milk tea'));
      await tester.pumpAndSettle();
      expect(find.text('Estimated 32 kcal · 200.0 g'), findsOneWidget);
      await tester.ensureVisible(find.text('1 tsp sugar'));
      await tester.tap(find.text('1 tsp sugar'));
      await tester.pumpAndSettle();
      expect(find.text('Estimated 48 kcal · 204.2 g'), findsOneWidget);
      await tester.tap(find.text('Log serving'));
      await tester.pumpAndSettle();
      expect(
        diary.entriesFor(date).single.amount(Nutrient.energyKcal),
        closeTo(48.254, 0.001),
      );
      expect(find.text('Milk tea'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'adai');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adai'));
      await tester.pumpAndSettle();
      expect(find.text('Recipe reference from Raks Kitchen'), findsOneWidget);
      expect(find.textContaining('Estimated '), findsNothing);
      await tester.tap(find.text('Build weighed recipe'));
      await tester.pumpAndSettle();
      expect(find.text('New weighed recipe'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .initialValue,
        'Adai',
      );
    },
  );

  testWidgets('Tamil okra search preserves the source half-cup weight', (
    tester,
  ) async {
    final catalog = await tester.runAsync(
      () => rootBundle.load('assets/sr_legacy_foods.json'),
    );
    final diary = FoodDiary();
    final date = DateTime(2026, 12, 11);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _CatalogBundle(catalog!),
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FoodDiaryPage(date: date, diary: diary),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'வெண்டைக்காய்');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boiled okra'));
    await tester.pumpAndSettle();
    expect(find.textContaining('FDC 169261'), findsOneWidget);
    await tester.tap(find.text('0.5 cup slices · 80 g'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log food'));
    await tester.pumpAndSettle();
    final entry = diary.entriesFor(date).single;
    expect(entry.grams, 80);
    expect(entry.amount(Nutrient.energyKcal), closeTo(17.6, 0.001));
    expect(entry.food.portions.first.id, 84555);
    expect(entry.food.portions.first.amount, 0.5);
  });

  testWidgets(
    'repeat previews an earlier day and copies independent portions once',
    (tester) async {
      final catalog = await tester.runAsync(
        () => rootBundle.load('assets/sr_legacy_foods.json'),
      );
      final foods = CatalogFood.decodeCatalog(
        utf8.decode(
          catalog!.buffer.asUint8List(
            catalog.offsetInBytes,
            catalog.lengthInBytes,
          ),
        ),
      );
      final food = foods.singleWhere((food) => food.id == 172437);
      final diary = FoodDiary();
      final source = DateTime(2026, 11, 1, 23);
      final target = DateTime(2026, 11, 3, 12);
      diary.add(DateTime(2026, 10, 30), food, 10);
      diary.add(source, food, 168);
      diary.add(target.add(const Duration(days: 1)), food, 30);
      expect(diary.mostRecentDayBefore(target), DateTime(2026, 11, 1));
      expect(diary.repeatDay(source, source), isFalse);
      expect(diary.repeatDay(target, source), isFalse);
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _CatalogBundle(catalog),
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FoodDiaryPage(date: target, diary: diary),
              ),
            ),
          ),
        ),
      );
      final repeat = find.text('Repeat last logged day');
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      expect(find.text('Boiled pigeon peas · 168.0 g'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(diary.entriesFor(target), isEmpty);
      await tester.tap(repeat);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy entries'));
      await tester.pumpAndSettle();
      expect(repeat, findsNothing);
      expect(find.text('168.0 g · 203 kcal'), findsOneWidget);
      expect(diary.repeatDay(source, target), isFalse);
      final copied = diary.entriesFor(target).single;
      expect(diary.editPortion(target, copied, 100), isTrue);
      expect(diary.entriesFor(source).single.grams, 168);
    },
  );

  test(
    'USDA records scale by portion and stay in their profile and date',
    () async {
      final catalog = CatalogFood.decodeCatalog(
        await rootBundle.loadString('assets/sr_legacy_foods.json'),
      );
      expect(catalog.map((food) => food.id).toSet(), hasLength(40));
      final egg = catalog.singleWhere((food) => food.id == 173424);
      expect(egg.matches('boiled eggs'), isTrue);
      expect(egg.matches('வேகவைத்த முட்டை'), isTrue);
      expect(
        egg.portions.singleWhere((portion) => portion.id == 92500).grams,
        50,
      );
      expect(egg.per100G[Nutrient.energyKcal], 155);
      expect(egg.per100G[Nutrient.proteinG], 12.58);
      final food = catalog.singleWhere((food) => food.id == 172437);
      expect(food.matches('துவரம் பருப்பு'), isTrue);
      expect(food.matches('RED GRAM'), isTrue);
      expect(food.per100G[Nutrient.energyKcal], 121);
      expect(food.per100G[Nutrient.proteinG], 6.76);
      expect(food.portions.single.id, 90621);
      expect(food.portions.single.unit, 'cup');
      expect(food.portions.single.grams, 168);
      expect(catalog.expand((food) => food.portions), hasLength(94));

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
      expect(log.editPortion(DateTime(2026, 12, 10), entry, 168), isFalse);
      expect(
        family.foodDiary(FamilyDiary.self.id).editPortion(date, entry, 168),
        isFalse,
      );
      expect(() => log.editPortion(date, entry, -1), throwsArgumentError);
      expect(log.entriesFor(date).single, same(entry));
      expect(log.editPortion(date, entry, 168), isTrue);
      expect(log.editPortion(date, entry, 200), isFalse);
      final updated = log.entriesFor(date).single;
      expect(updated.amount(Nutrient.energyKcal), closeTo(203.28, 0.001));
      log.remove(date, updated);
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
      await tester.tap(find.byTooltip('Edit portion for Boiled pigeon peas'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField))
            .controller!
            .text,
        '175',
      );
      await tester.tap(find.text('1 cup · 168 g'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField))
            .controller!
            .text,
        '168',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save portion'));
      await tester.pumpAndSettle();
      expect(find.text('168.0 g · 203 kcal'), findsOneWidget);
      expect(find.text('175.0 g · 212 kcal'), findsNothing);
      await tester.tap(find.byTooltip('Remove Boiled pigeon peas'));
      await tester.pumpAndSettle();
      expect(find.text('No food logged for this date.'), findsOneWidget);
    },
  );

  testWidgets(
    'weighed recipe retains USDA ingredients and scales by cooked yield',
    (tester) async {
      final catalog = await tester.runAsync(
        () => rootBundle.load('assets/sr_legacy_foods.json'),
      );
      final family = FamilyDiary();
      final date = DateTime(2026, 12, 11);
      final diary = family.foodDiary(FamilyDiary.self.id);
      final other = family.add(
        name: 'Other',
        role: ProfileRole.adult,
        hasConsent: true,
      );
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _CatalogBundle(catalog!),
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: FoodDiaryPage(date: date, diary: diary),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create recipe'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Rice with sesame oil',
      );
      final dropdowns = find.byType(DropdownButtonFormField<CatalogFood>);
      await tester.tap(dropdowns.first);
      await tester.pumpAndSettle();
      final riceOption = find.text('Cooked white rice').hitTestable();
      await tester.scrollUntilVisible(
        riceOption,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(riceOption);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(1), '158');
      await tester.ensureVisible(find.text('Add ingredient'));
      await tester.tap(find.text('Add ingredient'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(dropdowns.at(1));
      await tester.tap(dropdowns.at(1));
      await tester.pumpAndSettle();
      final oilOption = find.text('Sesame cooking oil').hitTestable();
      await tester.scrollUntilVisible(
        oilOption,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(oilOption);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextFormField).at(2));
      await tester.enterText(find.byType(TextFormField).at(2), '4.5');
      await tester.ensureVisible(find.byType(TextFormField).at(3));
      await tester.enterText(find.byType(TextFormField).at(3), '162.5');
      await tester.tap(find.text('Save recipe'));
      await tester.pumpAndSettle();
      final recipe = diary.recipes.single;
      expect(family.foodDiary(other.id).recipes, isEmpty);
      expect(recipe.ingredients.map((item) => item.food.id), [169757, 171016]);
      expect(recipe.per100G[Nutrient.energyKcal], closeTo(150.88, 0.001));
      expect(() => diary.add(date, recipe, 163), throwsArgumentError);
      await tester.tap(find.text(recipe.title));
      await tester.pumpAndSettle();
      expect(find.textContaining('FDC 171016'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '81.25');
      await tester.tap(find.text('Log food'));
      await tester.pumpAndSettle();
      expect(
        diary.entriesFor(date).single.amount(Nutrient.energyKcal),
        closeTo(122.59, 0.001),
      );
      expect(diary.repeatDay(date, DateTime(2026, 12, 12)), isTrue);
      diary.removeRecipe(recipe);
      expect(diary.recipes, isEmpty);
      expect(diary.entriesFor(date).single.food, same(recipe));
    },
  );
}
