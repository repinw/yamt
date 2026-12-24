// G1 of lib/features/cookbook_new/CRITERIA.md, "the portions, the Behälter
// and the weight stay", over the real household chain: a renewed sign-in
// reloads the household key, and the Behälter come through the same key.
// The chosen Behälter keeps its value, the weight field stays with its focus
// and text, and a save during the key load never stores the meal without its
// weight.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_pot_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'g01_real_chain_harness.dart';

final Finder _gross = find.byKey(CookedMealPotSection.grossKey);
final Finder _grossEditable = find.descendant(
  of: _gross,
  matching: find.byType(EditableText),
);

/// Picks the Behälter "Topf" and types 1500 g into the focused weight field.
Future<void> _setUp(WidgetTester tester) async {
  await tester.tap(find.byKey(CookedMealPotSection.utensilKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CookedMealPotSection.utensilOptionKey('u-1')));
  await tester.pumpAndSettle();
  await tester.tap(_gross);
  await tester.pump();
  await tester.enterText(_gross, '1500');
  await tester.pump();
  expect(
    tester.widget<EditableText>(_grossEditable).focusNode.hasFocus,
    isTrue,
    reason: 'the weight field is focused before the sign-in is renewed',
  );
}

void _expectSettingsStay(WidgetTester tester, int frame) {
  final when = 'in frame $frame';
  expect(g1PageIsOpen(), isTrue, reason: 'page open $when');
  expect(
    find.descendant(
      of: find.byKey(CookedMealPotSection.utensilKey),
      matching: find.text('Topf · 500 g'),
    ),
    findsOneWidget,
    reason: 'the Behälter shows its value $when',
  );
  expect(_gross, findsOneWidget, reason: 'the weight field is there $when');
  expect(
    tester.widget<TextField>(_gross).controller!.text,
    '1500',
    reason: 'the weight text stays $when',
  );
  expect(
    tester.widget<EditableText>(_grossEditable).focusNode.hasFocus,
    isTrue,
    reason: 'the weight field keeps its focus $when',
  );
}

Future<PreparedMeal> _stored(WidgetTester tester, G1RealChain chain) async {
  final meals = await tester.runAsync(
    () => chain.container.read(preparedMealRepositoryProvider).readAll(),
  );
  return meals!.single;
}

void main() {
  testWidgets('G1: the name changes, so the profile loads again, the '
      'Behälter and the weight field keep their value and focus', (
    tester,
  ) async {
    final chain = await G1RealChain.open(tester);
    await _setUp(tester);

    final keyReadsBefore = chain.keyReads;
    chain.newUserObject(displayName: 'Anna');
    await chain.frames(
      tester,
      50,
      each: (frame) => _expectSettingsStay(tester, frame),
    );
    expect(
      chain.keyReads,
      greaterThan(keyReadsBefore),
      reason: 'the household key was reloaded, so the test tests something',
    );
  });

  testWidgets('G1: saving during the key load never stores the meal without '
      'its weight', (tester) async {
    final chain = await G1RealChain.open(tester);
    await _setUp(tester);

    final keyReadsBefore = chain.keyReads;
    chain.newUserObject(displayName: 'Anna');
    await chain.frames(tester, 2);
    expect(
      chain.keyReads,
      greaterThan(keyReadsBefore),
      reason: 'the household key reload is under way when the save is tried',
    );
    final save = find.byKey(CookedMealSaveBar.saveKey);
    if (save.evaluate().isNotEmpty) {
      await tester.ensureVisible(save);
      await tester.tap(save, warnIfMissed: false);
    }
    await chain.frames(tester, 50);

    var meal = await _stored(tester, chain);
    if (meal.isInPot && g1PageIsOpen()) {
      // The save during the load was not taken; saving now works.
      await tester.ensureVisible(save);
      await tester.tap(save);
      await chain.frames(tester, 30);
      meal = await _stored(tester, chain);
    }
    expect(meal.isInPot, isFalse, reason: 'the meal is cooked in the end');
    expect(meal.finalNetWeight, 1000, reason: '1500 g minus the 500 g pot');
    expect(meal.potTareWeight, 500);
  });
}
