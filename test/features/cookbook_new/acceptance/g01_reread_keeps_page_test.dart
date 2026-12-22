// G1 of lib/features/cookbook_new/CRITERIA.md: a background re-read of the
// Vorrat meals never takes the "Gekocht" page away while the cook types.
//
// The re-read only shows when the meals stream takes longer than a frame
// after the first load, so the fake delivers later reads after 60 ms like
// Firestore does.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_pot_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_summary.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'g01_reread_harness.dart';

final Finder _nameField = find.byKey(CookedMealSummary.nameKey);
final Finder _editable = find.descendant(
  of: _nameField,
  matching: find.byType(EditableText),
);

String _nameText(WidgetTester tester) =>
    tester.widget<TextField>(_nameField).controller!.text;

/// Sets portions 3, picks the Behälter and weighs 1500 g, then taps the name
/// field and types "Linsen".
Future<void> _setUpPage(WidgetTester tester) async {
  await tester.tap(find.byKey(CookedMealPotSection.morePortionsKey));
  await tester.pump();
  await tester.tap(find.byKey(CookedMealPotSection.utensilKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CookedMealPotSection.utensilOptionKey('u-1')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(CookedMealPotSection.grossKey), '1500');
  await tester.pump();
  await tester.enterText(_nameField, 'Linsen');
  await tester.pump();
}

void _expectPageIntact(WidgetTester tester, {required String when}) {
  expect(_nameField, findsOneWidget, reason: 'name field present $when');
  expect(find.byType(AppLoadingView), findsNothing, reason: 'no loading $when');
  expect(
    find.byKey(CookedMealSaveBar.saveKey),
    findsOneWidget,
    reason: 'page content present $when',
  );
}

void _expectSettingsStay(WidgetTester tester) {
  expect(
    tester.widget<Text>(find.byKey(CookedMealPotSection.portionsKey)).data,
    '3',
    reason: 'portions stay',
  );
  expect(
    find.descendant(
      of: find.byKey(CookedMealPotSection.utensilKey),
      matching: find.text('Topf · 500 g'),
    ),
    findsOneWidget,
    reason: 'Behälter stays',
  );
  expect(
    tester
        .widget<TextField>(find.byKey(CookedMealPotSection.grossKey))
        .controller!
        .text,
    '1500',
    reason: 'weight stays',
  );
}

void main() {
  testWidgets('G1: my profile changes, the page keeps the meal and the '
      'typing goes on', (tester) async {
    final rig = G1Rig();
    await rig.open(tester);
    _expectPageIntact(tester, when: 'after opening');
    await _setUpPage(tester);
    expect(_nameText(tester), 'Linsen');
    final logBefore = tester.testTextInput.log.length;

    rig.meals.slow = true;
    final readsBefore = rig.meals.watches;
    rig.profile.add(rig.profileWith(displayName: 'Anna'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      _expectPageIntact(tester, when: 'in frame $i of the re-read');
    }
    expect(
      rig.meals.watches,
      greaterThan(readsBefore),
      reason: 'the re-read ran',
    );

    final calls = tester.testTextInput.log
        .skip(logBefore)
        .map((call) => call.method)
        .toList();
    expect(calls, isNot(contains('TextInput.clearClient')));
    expect(calls, isNot(contains('TextInput.hide')));
    expect(tester.testTextInput.isRegistered, isTrue);
    expect(
      tester.widget<EditableText>(_editable).focusNode.hasFocus,
      isTrue,
      reason: 'the name field stays open',
    );
    expect(_nameText(tester), 'Linsen');

    // The keyboard goes on without a new tap on the field.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'Linsensuppe',
        selection: TextSelection.collapsed(offset: 11),
      ),
    );
    await tester.pump();
    expect(_nameText(tester), 'Linsensuppe');
    _expectSettingsStay(tester);

    await tester.ensureVisible(find.byKey(CookedMealSaveBar.saveKey));
    await tester.tap(find.byKey(CookedMealSaveBar.saveKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(rig.meals.meals.single.name, 'Linsensuppe');
    expect(rig.meals.meals.single.totalPortions, 3);
    await rig.close(tester);
  });

  testWidgets('G1: the open Behälter menu stays open during a re-read', (
    tester,
  ) async {
    final rig = G1Rig();
    await rig.open(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(CookedMealPotSection.utensilKey));
    await tester.pumpAndSettle();
    final option = find.byKey(CookedMealPotSection.utensilOptionKey('u-1'));
    expect(option, findsWidgets);

    rig.meals.slow = true;
    rig.profile.add(rig.profileWith(displayName: 'Anna'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(option, findsWidgets, reason: 'menu open in frame $i');
    }
    await rig.close(tester);
  });

  testWidgets('G1: when the page opens it shows the loading view until the '
      'meal arrives', (tester) async {
    final rig = G1Rig();
    final gate = Completer<List<PreparedMeal>>();
    rig.meals.gate = gate;
    await rig.open(tester);
    expect(find.byType(AppLoadingView), findsOneWidget);
    expect(_nameField, findsNothing);

    gate.complete([g1Pot()]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AppLoadingView), findsNothing);
    expect(_nameField, findsOneWidget);
    await rig.close(tester);
  });
}
