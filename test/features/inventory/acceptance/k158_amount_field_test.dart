import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'amount_field_pages.dart';

// Source: K158 in the criteria of the inventory feature (#1062, user
// 2026-12-26): one amount field under the tapped row, on Kombinieren and in
// the meal editor. Every step runs on both pages.

void _eachPage(
  String name,
  Future<void> Function(WidgetTester tester, AmountPage page) body,
) {
  for (final page in bothPages()) {
    testWidgets('K158: ${page.label}: $name', (tester) => body(tester, page));
  }
}

void main() {
  setUpAll(loadAppFonts);

  _eachPage('a tap on the row opens one number field with its amount and "g", '
      'the keyboard is open and the number is selected', (tester, page) async {
    await page.pump(tester);
    expect(
      page.fieldCount,
      0,
      reason: 'no field under a row that is not tapped',
    );

    await page.tapRow(tester, page.food);

    expect(page.fieldOf(page.food), findsOneWidget);
    expect(page.fieldCount, 1, reason: 'one field only');
    final field = tester.widget<TextField>(page.fieldOf(page.food));
    expect(field.controller!.text, page.foodAmount);
    expect(field.focusNode!.hasFocus, isTrue, reason: 'the keyboard is open');
    final selection = field.controller!.selection;
    expect(selection.start, 0);
    expect(selection.end, page.foodAmount.length, reason: 'number selected');
    expect(
      find.descendant(of: page.fieldOf(page.food), matching: find.text('g')),
      findsOneWidget,
      reason: 'the unit "g" belongs to the field',
    );
  });

  _eachPage('typing right after opening replaces the number', (
    tester,
    page,
  ) async {
    await page.pump(tester);
    await page.tapRow(tester, page.food);
    expect(page.fieldOf(page.food), findsOneWidget, reason: 'the field opens');

    tester.testTextInput.enterText('9');
    await tester.pump();

    expect(page.fieldText(tester, page.food), '9');
  });

  _eachPage('a tap on the amount of a closed row does the same as a tap on '
      'the row', (tester, page) async {
    await page.pump(tester);

    await page.tapAmount(tester, page.food, '${page.foodAmount} g');

    expect(page.fieldOf(page.food), findsOneWidget);
    final field = tester.widget<TextField>(page.fieldOf(page.food));
    expect(field.focusNode!.hasFocus, isTrue);
    expect(field.controller!.text, page.foodAmount);
  });

  _eachPage('a tap on the open row closes the field, the row shows its '
      'amount', (tester, page) async {
    await page.pump(tester);
    await page.tapRow(tester, page.food);

    await page.tapRow(tester, page.food);

    expect(page.fieldCount, 0);
    expect(page.amountIn(page.food, '${page.foodAmount} g'), findsOneWidget);
  });

  _eachPage('a tap on the other row closes the open field and opens its own', (
    tester,
    page,
  ) async {
    await page.pump(tester);
    await page.tapRow(tester, page.food);

    await page.tapRow(tester, page.other);

    expect(page.fieldOf(page.food), findsNothing);
    expect(page.fieldOf(page.other), findsOneWidget);
    expect(page.fieldCount, 1, reason: 'one row is open at a time');
    final field = tester.widget<TextField>(page.fieldOf(page.other));
    expect(field.controller!.text, page.otherAmount);
    expect(field.focusNode!.hasFocus, isTrue);
  });

  _eachPage('no ruler, no portion list, no "- 1 +" row under the row', (
    tester,
    page,
  ) async {
    await page.pump(tester);
    await page.tapRow(tester, page.food);

    expect(find.byType(Slider), findsNothing, reason: 'no ruler');
    expect(
      find.descendant(of: page.row(page.food), matching: find.text('+')),
      findsNothing,
    );
    expect(
      find.descendant(of: page.row(page.food), matching: find.byType(Slider)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: page.row(page.food),
        matching: find.byIcon(Icons.arrow_drop_down),
      ),
      findsNothing,
      reason: 'no portion list',
    );
  });

  _eachPage('a food kept in ml shows "ml" in place of "g"', (
    tester,
    page,
  ) async {
    await page.pump(tester, unit: InventoryAmountUnit.milliliter);

    await page.tapRow(tester, page.food);

    expect(
      find.descendant(of: page.fieldOf(page.food), matching: find.text('ml')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page.fieldOf(page.food), matching: find.text('g')),
      findsNothing,
    );
  });

  group('look', () {
    for (final (mode, theme, contrast, line, focus) in [
      ('light', AppTheme.light(), 1.3, lightLine, lightFocus),
      ('dark', AppTheme.dark(), 1.15, darkLine, darkFocus),
    ]) {
      for (final page in bothPages()) {
        testWidgets('K158: ${page.label}: $mode: the field is filled, corners '
            '12, a fine line, green with focus, red with an error', (
          tester,
        ) async {
          await page.pump(tester, theme: theme);
          await page.tapRow(tester, page.food);

          expectFilledLook(
            tester,
            page.fieldOf(page.food),
            contrast: contrast,
            line: line,
            focusLine: focus,
          );
        });
      }
    }

    for (final scale in [1.0, 2.0]) {
      for (final page in bothPages()) {
        testWidgets('K158: ${page.label}: text size $scale: the unit stands on '
            'the line of the number, directly behind it', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await page.pump(tester, theme: AppTheme.light());
          await page.tapRow(tester, page.food);

          final field = page.fieldOf(page.food);
          final number = find.descendant(
            of: field,
            matching: find.byType(EditableText),
          );
          final unit = find.descendant(of: field, matching: find.text('g'));
          expect(unit, findsOneWidget);
          expect(
            baselineOf(tester, unit),
            moreOrLessEquals(baselineOf(tester, number), epsilon: 0.5),
            reason: 'the unit stands on the baseline of the number',
          );
          final box = tester.getRect(field);
          expect(
            tester.getRect(unit).left - tester.getRect(number).right,
            inInclusiveRange(0.5, 12 * scale),
            reason: 'the unit stands directly behind the number (F11)',
          );
          expect(
            box.right - tester.getRect(unit).right,
            greaterThan(box.width / 2),
            reason: 'not at the right end of the field',
          );
        });
      }
    }
  });

  for (final page in bothPages()) {
    testWidgets('K158: ${page.label}: text size 2.0 on 360 x 640: nothing is '
        'cut, the field stands above the keyboard', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await page.pump(tester, theme: AppTheme.light());
      await page.tapRow(tester, page.food);
      // The keyboard comes up under the field, 280 high.
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull, reason: 'nothing overflows');
      final field = page.fieldOf(page.food);
      expect(field, findsOneWidget);
      final box = tester.getRect(field);
      expect(box.left, greaterThanOrEqualTo(0));
      expect(box.right, lessThanOrEqualTo(360), reason: 'whole in the width');
      expect(box.top, greaterThanOrEqualTo(0));
      expect(
        box.bottom,
        lessThanOrEqualTo(640 - 280),
        reason: 'above the keyboard, not behind it',
      );
      final unit = find.descendant(of: field, matching: find.text('g'));
      expect(unit, findsOneWidget, reason: 'the unit stays whole');
      expect(tester.getRect(unit).right, lessThanOrEqualTo(box.right));
      final number = tester.widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      expect(number.controller.text, page.foodAmount);
    });
  }
}
