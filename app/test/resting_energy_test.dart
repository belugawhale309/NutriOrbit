import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/resting_energy.dart';
import 'package:nutri_orbit/resting_energy_dialog.dart';

void main() {
  test('uses the Mifflin–St Jeor rounded coefficients', () {
    expect(
      estimateRestingEnergy(
        age: 35,
        kg: 70,
        cm: 175,
        equation: RestingEnergyEquation.male,
      ),
      1624,
    );
    expect(
      estimateRestingEnergy(
        age: 35,
        kg: 70,
        cm: 175,
        equation: RestingEnergyEquation.female,
      ),
      1458,
    );
  });

  test('rejects unsupported age and non-finite measurements', () {
    expect(
      estimateRestingEnergy(
        age: 17,
        kg: 70,
        cm: 175,
        equation: RestingEnergyEquation.male,
      ),
      isNull,
    );
    expect(
      estimateRestingEnergy(
        age: 79,
        kg: 70,
        cm: 175,
        equation: RestingEnergyEquation.female,
      ),
      isNull,
    );
    expect(
      estimateRestingEnergy(
        age: 35,
        kg: double.nan,
        cm: 175,
        equation: RestingEnergyEquation.female,
      ),
      isNull,
    );
  });

  testWidgets('eligibility and valid inputs are required for an estimate', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: RestingEnergyDialog())),
    );
    final calculate = find.widgetWithText(FilledButton, 'Calculate');
    expect(tester.widget<FilledButton>(calculate).onPressed, isNull);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '35');
    await tester.enterText(fields.at(1), '175');
    await tester.enterText(fields.at(2), '70');
    await tester.ensureVisible(
      find.byType(DropdownButtonFormField<RestingEnergyEquation>),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byType(DropdownButtonFormField<RestingEnergyEquation>),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Male').last);
    await tester.pumpAndSettle();
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    expect(
      find.text('Estimated resting energy: 1624 kcal/day'),
      findsOneWidget,
    );
  });
}
