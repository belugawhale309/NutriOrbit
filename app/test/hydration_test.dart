import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_orbit/hydration_log.dart';
import 'package:nutri_orbit/main.dart';

void main() {
  test('hydration is isolated by local calendar day and bounded at zero', () {
    final log = HydrationLog();
    final first = DateTime(2026, 10, 31, 23, 59);
    final second = DateTime(2026, 11, 1, 0, 1);
    log.adjust(first, 200);
    log.adjust(second, 500);
    log.adjust(first, -400);
    expect(log.totalFor(first), 0);
    expect(log.totalFor(second), 500);
    expect(log.totalFor(second.toUtc()), 500);
  });

  for (final width in [320.0, 375.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('hydration works at width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const NutriOrbit());
      await tester.tap(find.text('Log water'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add 500 mL'));
      await tester.pumpAndSettle();
      expect(find.text('500 mL'), findsOneWidget);
      await tester.tap(find.text('Remove up to 200 mL'));
      await tester.pumpAndSettle();
      expect(find.text('300 mL'), findsOneWidget);
      await tester.tap(
        find.widgetWithIcon(OutlinedButton, Icons.calendar_month_outlined),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hydration controls remain operable with enlarged text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const NutriOrbit());
      final logWater = find.text('Log water');
      await tester.scrollUntilVisible(logWater.hitTestable(), 120);
      await tester.pumpAndSettle();
      await tester.tap(logWater);
      await tester.pumpAndSettle();
      final addWater = find.text('Add 200 mL');
      await tester.scrollUntilVisible(addWater.hitTestable(), 120);
      await tester.pumpAndSettle();
      await tester.tap(addWater);
      await tester.pumpAndSettle();

      expect(find.text('200 mL'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
