import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/family_diary.dart';
import 'package:nutri_orbit/main.dart';

void main() {
  test('consent, hydration and child habits are isolated per profile', () {
    final diary = FamilyDiary();
    final day = DateTime(2026, 12, 11);
    expect(
      () =>
          diary.add(name: 'Guest', role: ProfileRole.adult, hasConsent: false),
      throwsStateError,
    );
    expect(diary.profiles, [FamilyDiary.self]);
    final adult = diary.add(
      name: 'Guest',
      role: ProfileRole.adult,
      hasConsent: true,
    );
    final child = diary.add(
      name: 'Guest',
      role: ProfileRole.child,
      hasConsent: true,
    );

    diary.adjustWater(adult.id, day, 500);
    diary.setWaterHabit(child.id, day, true);

    expect(diary.waterTotal(FamilyDiary.self.id, day), 0);
    expect(diary.waterTotal(adult.id, day), 500);
    expect(diary.waterHabit(child.id, day), isTrue);
    expect(diary.waterHabit(child.id, DateTime(2026, 12, 12)), isFalse);
    expect(() => diary.adjustWater(child.id, day, 200), throwsStateError);
    expect(() => diary.waterHabit(adult.id, day), throwsStateError);

    diary.remove(adult.id);
    expect(diary.profiles, [FamilyDiary.self, child]);
    expect(() => diary.waterTotal(adult.id, day), throwsStateError);
  });

  testWidgets('caregiver can add and remove a child habits profile', (
    tester,
  ) async {
    await tester.pumpWidget(const NutriOrbit());
    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Orbit test');
    await tester.tap(find.text('Adult'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Child').last);
    await tester.pumpAndSettle();

    final create = find.widgetWithText(FilledButton, 'Create profile');
    expect(tester.widget<FilledButton>(create).onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Estimate resting energy'), findsNothing);
    expect(find.text('Trends'), findsNothing);
    await tester.tap(find.text('Hydration'));
    await tester.pumpAndSettle();
    expect(find.text('Add 500 mL'), findsNothing);
    expect(find.text('Orbit test'), findsOneWidget);
    await tester.tap(find.text('Drank water'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );

    await tester.tap(find.text('Family'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Orbit test'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove profile'));
    await tester.pumpAndSettle();
    expect(find.text('Orbit test'), findsNothing);
    await tester.tap(find.text('Hydration'));
    await tester.pumpAndSettle();
    expect(find.text('My diary'), findsOneWidget);
    expect(find.text('0 mL'), findsOneWidget);
  });
}
