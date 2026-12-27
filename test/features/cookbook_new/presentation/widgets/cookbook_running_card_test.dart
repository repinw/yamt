import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_card.dart';

import '../../../../helpers/app_font_test_utils.dart';
import '../../../../helpers/look_text_checks.dart';

const _button = Key('running-card-action');
const _longName = 'Spaghetti Bolognese mit frischen Tomaten und Parmesan';

Future<void> _pump(
  WidgetTester tester, {
  required String name,
  required double scale,
  String? detail = 'du · seit 24. Nov.',
}) async {
  tester.view
    ..physicalSize = const Size(360, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topLeft,
            child: CookbookRunningCard(
              picture: const SizedBox(width: 48, height: 48),
              name: name,
              status: 'Läuft',
              detail: detail,
              action: 'Weiter',
              actionKey: _button,
              attention: false,
              onAction: () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  // Real glyph widths: with the test font every word of the name is wider
  // than the card, and the name would show broken at syllables.
  setUpAll(loadAppFonts);

  for (final scale in [1.3, 2.0]) {
    testWidgets('large text puts the button under the text, the name is '
        'not cut (text scale $scale)', (tester) async {
      await _pump(tester, name: _longName, scale: scale);

      final name = paragraphOf(_longName);
      expectShownInFull(tester, name);
      final nameRect = tester.getRect(name);
      final buttonRect = tester.getRect(find.byKey(_button));
      expect(
        buttonRect.top,
        greaterThanOrEqualTo(nameRect.bottom),
        reason: 'the button sits under the text, not beside it',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a short name keeps the button beside the text '
      '(text scale 1.0)', (tester) async {
    await _pump(tester, name: 'Pasta', scale: 1, detail: null);

    final nameRect = tester.getRect(paragraphOf('Pasta'));
    final buttonRect = tester.getRect(find.byKey(_button));
    expect(buttonRect.left, greaterThanOrEqualTo(nameRect.right));
    expect(buttonRect.top, lessThan(nameRect.bottom));
    expect(tester.takeException(), isNull);
  });
}
