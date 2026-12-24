// G1 of lib/features/cookbook_new/CRITERIA.md over the real household chain:
// the same user stays signed in. A new account object of the same user (a
// renewed token) loads nothing again; a changed display name makes the
// profile and the household key load again. Either way the "Gekocht" page,
// its field and the typing stay.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_summary.dart';
import 'package:yamt/features/household/application/'
    'household_access_lost_notice.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';

import 'g01_real_chain_harness.dart';

final Finder _nameField = find.byKey(CookedMealSummary.nameKey);

String _nameText(WidgetTester tester) =>
    tester.widget<TextField>(_nameField).controller!.text;

void _expectPageStays(WidgetTester tester, G1RealChain chain, int frame) {
  final when = 'in frame $frame';
  expect(find.byType(CookedMealPage), findsOneWidget, reason: 'page $when');
  expect(g1PageIsOpen(), isTrue, reason: 'page route active $when');
  expect(_nameField, findsOneWidget, reason: 'name field $when');
  expect(find.byType(AppLoadingView), findsNothing, reason: 'no loading $when');
  expect(
    find.text('Mahlzeit nicht mehr im Vorrat'),
    findsNothing,
    reason: 'no notice $when',
  );
  expect(
    chain.container.read(householdAccessLostNoticeProvider).raised,
    isFalse,
    reason: 'no household notice $when',
  );
}

void main() {
  // Whether the profile and the household key load again for the cause.
  final causes = <String, ({void Function(G1RealChain) emit, bool reloads})>{
    'Firebase reports a new account object of the same user': (
      emit: (chain) => chain.newUserObject(),
      reloads: false,
    ),
    'the display name changes': (
      emit: (chain) => chain.newUserObject(displayName: 'Anna'),
      reloads: true,
    ),
  };

  for (final MapEntry(key: cause, value: (:emit, :reloads)) in causes.entries) {
    testWidgets('G1: $cause, the page stays and the typing is saved', (
      tester,
    ) async {
      final chain = await G1RealChain.open(tester);
      expect(_nameField, findsOneWidget);
      await tester.enterText(_nameField, 'Linsen');
      await tester.pump();
      expect(_nameText(tester), 'Linsen');
      final logBefore = tester.testTextInput.log.length;

      final keyReadsBefore = chain.keyReads;
      emit(chain);
      await chain.frames(
        tester,
        50,
        each: (frame) => _expectPageStays(tester, chain, frame),
      );
      if (reloads) {
        expect(
          chain.keyReads,
          greaterThan(keyReadsBefore),
          reason: 'the household key was reloaded, so the test tests something',
        );
      } else {
        expect(
          chain.keyReads,
          keyReadsBefore,
          reason: 'a new account object of the same user loads nothing again',
        );
      }

      final calls = tester.testTextInput.log
          .skip(logBefore)
          .map((call) => call.method)
          .toList();
      expect(calls, isNot(contains('TextInput.clearClient')));
      expect(calls, isNot(contains('TextInput.hide')));
      expect(_nameText(tester), 'Linsen');
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'Linsensuppe',
          selection: TextSelection.collapsed(offset: 11),
        ),
      );
      await tester.pump();
      expect(_nameText(tester), 'Linsensuppe');

      await tester.ensureVisible(find.byKey(CookedMealSaveBar.saveKey));
      await tester.tap(find.byKey(CookedMealSaveBar.saveKey));
      await chain.frames(tester, 30);
      final meals = await tester.runAsync(
        () => chain.container.read(preparedMealRepositoryProvider).readAll(),
      );
      expect(meals!.single.name, 'Linsensuppe');
    });
  }
}
