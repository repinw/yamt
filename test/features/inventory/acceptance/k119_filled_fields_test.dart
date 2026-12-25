import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'k58_k59_support.dart' show openDetailsPage;

// Source: K119 (Look) in lib/features/inventory/CRITERIA.md (#1062): the
// number and the fields of "Neue Portion" are filled fields. The colours and
// the contrast limits are the ones the criterion names.

const _lightDock = Color(0xFFFAFAF8);
const _darkDock = Color(0xFF1B1C1C);

double _contrast(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

InputDecoration _decorationOf(WidgetTester tester, Key key) {
  final field = find.byKey(key);
  expect(field, findsOneWidget, reason: '$key stands on the page');
  final inside = find.descendant(
    of: field,
    matching: find.byType(InputDecorator),
  );
  final around = find.ancestor(
    of: field,
    matching: find.byType(InputDecorator),
  );
  final decorator = inside.evaluate().isNotEmpty ? inside : around;
  expect(decorator, findsWidgets, reason: 'the field is a filled input field');
  return tester.widget<InputDecorator>(decorator.first).decoration;
}

void _expectFilled(
  WidgetTester tester,
  Key key, {
  required Color dock,
  required double contrast,
  required Color line,
  required Color focusLine,
}) {
  final decoration = _decorationOf(tester, key);
  expect(
    decoration.filled,
    isTrue,
    reason: 'filled, not a line under the text',
  );
  final fill = decoration.fillColor;
  expect(fill, isNotNull);
  expect(
    _contrast(fill!, dock),
    greaterThanOrEqualTo(contrast),
    reason: 'the fill stands out from the dock',
  );
  expect(fill, isNot(const Color(0xFFFFFFFF)), reason: 'no white fill');
  final border = decoration.enabledBorder ?? decoration.border;
  expect(border, isA<OutlineInputBorder>());
  expect(
    (border! as OutlineInputBorder).borderRadius,
    BorderRadius.circular(12),
    reason: 'corners 12',
  );
  expect(border.borderSide.width, 1);
  expect(border.borderSide.color, line);
  final focused = decoration.focusedBorder ?? decoration.border;
  expect(focused, isA<OutlineInputBorder>());
  expect((focused! as OutlineInputBorder).borderSide.width, 2);
  expect(focused.borderSide.color, focusLine);
  expect(
    decoration.errorBorder?.borderSide.color ??
        decoration.border?.borderSide.color,
    isNotNull,
  );
}

void main() {
  testWidgets('K119: light: the number is a filled field, corners 12, a 1 dp '
      'line "rule", 2 dp green with focus, the fill 1,3 : 1 against the '
      'dock', (tester) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    _expectFilled(
      tester,
      eatDockNumberKey,
      dock: _lightDock,
      contrast: 1.3,
      line: const Color(0xFFC4C4BF),
      focusLine: const Color(0xFF4F6A00),
    );
  });

  testWidgets('K119: light: "Menge" and "Name" of "Neue Portion" are filled '
      'fields too', (tester) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    await openPortionList(tester);
    await pickPortion(tester, '+ Neue Portion');
    for (final key in [eatDockNewPortionAmountKey, eatDockNewPortionNameKey]) {
      _expectFilled(
        tester,
        key,
        dock: _lightDock,
        contrast: 1.3,
        line: const Color(0xFFC4C4BF),
        focusLine: const Color(0xFF4F6A00),
      );
    }
  });

  testWidgets('K119: dark: the number is a filled field, the fill 1,15 : 1 '
      'against the dock, the focus line is "accent"', (tester) async {
    await openDetailsPage(tester, 1, theme: AppTheme.dark());
    expectDock(tester);
    _expectFilled(
      tester,
      eatDockNumberKey,
      dock: _darkDock,
      contrast: 1.15,
      line: const Color(0xFF393A3A),
      focusLine: const Color(0xFFC7F23A),
    );
  });

  testWidgets('K119: the error line is in the error colour of the app', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    final decoration = _decorationOf(tester, eatDockNumberKey);
    final error = Theme.of(tester.element(find.byKey(eatDockKey)))
        .colorScheme
        .error;
    final border = decoration.errorBorder ?? decoration.border;
    expect(border, isA<OutlineInputBorder>());
    expect(border!.borderSide.color, error);
  });
}
