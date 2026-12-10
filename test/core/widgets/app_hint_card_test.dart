import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_hint_card.dart';

import 'acceptance/acceptance_harness.dart';

Future<void> _pump(
  WidgetTester tester, {
  AppHintTone tone = AppHintTone.info,
  bool busy = false,
  List<AppHintAction> actions = const [],
}) async {
  setScreen(tester);
  await pumpGermanApp(
    tester,
    Scaffold(
      body: AppHintCard(
        text: 'Wir lesen deinen Beleg.',
        icon: Icons.info_rounded,
        tone: tone,
        busy: busy,
        actions: actions,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('busy error hint: spinner in the icon column, error surface', (
    tester,
  ) async {
    await _pump(
      tester,
      tone: AppHintTone.error,
      busy: true,
      actions: [(label: 'Weiter', onPressed: () {})],
    );

    expect(find.byKey(AppHintCard.spinnerKey), findsOneWidget);
    expect(find.byKey(AppHintCard.iconKey), findsNothing);
    final spinner = tester.getRect(find.byKey(AppHintCard.spinnerKey));
    final text = tester.getRect(find.byKey(AppHintCard.textKey));
    expect(spinner.right, lessThanOrEqualTo(text.left));
    final surfaces = find
        .descendant(
          of: find.byType(AppHintCard),
          matching: find.byType(DecoratedBox),
        )
        .evaluate()
        .map((e) => (e.widget as DecoratedBox).decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.color);
    expect(surfaces, contains(scheme.errorContainer));
  });

  testWidgets('zero actions renders no button row', (tester) async {
    await _pump(tester);

    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(Wrap), findsNothing);
    expect(find.byKey(AppHintCard.textKey), findsOneWidget);
  });

  testWidgets('a tap on an action calls its callback', (tester) async {
    var taps = 0;
    await _pump(tester, actions: [(label: 'Weiter', onPressed: () => taps++)]);

    await tester.tap(find.byKey(AppHintCard.actionKey(0)));

    expect(taps, 1);
  });
}
