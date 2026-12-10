import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/core/widgets/app_hint_card.dart';

import 'acceptance_harness.dart';

const _text = 'Wir haben einen Entwurf deines Belegs gespeichert.';

AppHintAction _action(String label) => (label: label, onPressed: () {});

Future<void> _pump(
  WidgetTester tester, {
  String text = _text,
  AppHintTone tone = AppHintTone.info,
  bool busy = false,
  List<AppHintAction>? actions,
  double width = 360,
}) async {
  setScreen(tester);
  await pumpGermanApp(
    tester,
    Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: AppHintCard(
            text: text,
            icon: Icons.info_rounded,
            tone: tone,
            busy: busy,
            actions: actions ?? [_action('Weiter'), _action('Verwerfen')],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

Color? _backgroundOf(WidgetTester tester, Finder button) {
  final material = find.descendant(of: button, matching: find.byType(Material));
  return tester.widget<Material>(material.first).color;
}

bool _hasSurface(WidgetTester tester, Color color) {
  final inside = find.descendant(
    of: find.byType(AppHintCard),
    matching: find.byWidgetPredicate((_) => true),
    matchRoot: true,
  );
  for (final element in inside.evaluate()) {
    final w = element.widget;
    if (w is Material && w.color == color) return true;
    if (w is Card && w.color == color) return true;
    if (w is DecoratedBox) {
      final d = w.decoration;
      if (d is BoxDecoration && d.color == color) return true;
    }
    if (w is Container && w.color == color) return true;
  }
  return false;
}

void main() {
  testWidgets('H1: icon column left, text right of it, buttons below', (
    tester,
  ) async {
    await _pump(tester);

    final icon = tester.getRect(find.byKey(AppHintCard.iconKey));
    final text = tester.getRect(find.byKey(AppHintCard.textKey));
    final first = tester.getRect(find.byKey(AppHintCard.actionKey(0)));
    expect(icon.right, lessThanOrEqualTo(text.left));
    expect(first.top, greaterThanOrEqualTo(text.bottom));
  });

  testWidgets('H1: the first button lines up with the left edge of the text', (
    tester,
  ) async {
    await _pump(tester);

    final text = tester.getRect(find.byKey(AppHintCard.textKey));
    final first = tester.getRect(find.byKey(AppHintCard.actionKey(0)));
    expect(first.left, closeTo(text.left, 1));
  });

  testWidgets('H1: a long text wraps and is never cut with an ellipsis', (
    tester,
  ) async {
    final long = List.filled(6, _text).join(' ');
    await _pump(tester, text: long);

    final paragraph = tester.renderObject<RenderParagraph>(
      find
          .descendant(
            of: find.byKey(AppHintCard.textKey),
            matching: find.byType(RichText),
            matchRoot: true,
          )
          .first,
    );
    expect(paragraph.maxLines, isNull);
    expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.height, greaterThan(60));
  });

  testWidgets('H2: none, one or two buttons show', (tester) async {
    await _pump(tester, actions: const []);
    expect(find.byKey(AppHintCard.actionKey(0)), findsNothing);

    await _pump(tester, actions: [_action('Weiter')]);
    expect(find.byKey(AppHintCard.actionKey(0)), findsOneWidget);
    expect(find.byKey(AppHintCard.actionKey(1)), findsNothing);

    await _pump(tester);
    expect(find.text('Weiter'), findsOneWidget);
    expect(find.text('Verwerfen'), findsOneWidget);
    expect(find.byKey(AppHintCard.actionKey(1)), findsOneWidget);
  });

  testWidgets(
    'H2: the first button is filled in the accent, the second tonal',
    (tester) async {
      await _pump(tester);

      expect(
        _backgroundOf(tester, find.byKey(AppHintCard.actionKey(0))),
        scheme.primary,
      );
      expect(
        _backgroundOf(tester, find.byKey(AppHintCard.actionKey(1))),
        scheme.secondaryContainer,
      );
    },
  );

  testWidgets('H2: a button row too wide for the card wraps', (tester) async {
    await _pump(
      tester,
      width: 220,
      actions: [_action('Beleg jetzt prüfen'), _action('Entwurf verwerfen')],
    );

    final first = tester.getRect(find.byKey(AppHintCard.actionKey(0)));
    final second = tester.getRect(find.byKey(AppHintCard.actionKey(1)));
    expect(second.top, greaterThanOrEqualTo(first.bottom));
    expect(second.right, lessThanOrEqualTo(220 + (400 - 220) / 2));
  });

  testWidgets('H3: info is a card with the text colour and an accent button', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      find.descendant(
        of: find.byType(AppHintCard),
        matching: find.byType(AppCard),
      ),
      findsOneWidget,
    );
    final icon = find.descendant(
      of: find.byKey(AppHintCard.iconKey),
      matching: find.byType(Icon),
      matchRoot: true,
    );
    final color =
        tester.widget<Icon>(icon).color ??
        IconTheme.of(tester.element(icon)).color;
    expect(color, scheme.onSurface);
    expect(
      _backgroundOf(tester, find.byKey(AppHintCard.actionKey(0))),
      scheme.primary,
    );
  });

  testWidgets('H3: error is red tinted with a red icon and a red main button', (
    tester,
  ) async {
    await _pump(tester, tone: AppHintTone.error);

    expect(_hasSurface(tester, scheme.errorContainer), isTrue);
    final icon = find.descendant(
      of: find.byKey(AppHintCard.iconKey),
      matching: find.byType(Icon),
      matchRoot: true,
    );
    final color =
        tester.widget<Icon>(icon).color ??
        IconTheme.of(tester.element(icon)).color;
    expect(color, scheme.error);
    expect(
      _backgroundOf(tester, find.byKey(AppHintCard.actionKey(0))),
      scheme.error,
    );
  });

  testWidgets('H4: a running hint shows the spinner in place of the icon', (
    tester,
  ) async {
    await _pump(tester);
    final icon = tester.getRect(find.byKey(AppHintCard.iconKey));
    final text = tester.getRect(find.byKey(AppHintCard.textKey));
    final action = tester.getRect(find.byKey(AppHintCard.actionKey(0)));

    await _pump(tester, busy: true);

    expect(find.byKey(AppHintCard.iconKey), findsNothing);
    final spinner = tester.getRect(find.byKey(AppHintCard.spinnerKey));
    expect(spinner.width, greaterThanOrEqualTo(20));
    expect(spinner.height, greaterThanOrEqualTo(20));
    expect(spinner.center.dx, closeTo(icon.center.dx, 2));
    expect(spinner.center.dy, closeTo(icon.center.dy, 2));
    expect(spinner.right, lessThanOrEqualTo(text.left));
    expect(tester.getRect(find.byKey(AppHintCard.textKey)), text);
    expect(tester.getRect(find.byKey(AppHintCard.actionKey(0))), action);
  });

  testWidgets('H4: a hint that is not running shows no spinner', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(AppHintCard.spinnerKey), findsNothing);
    expect(find.byKey(AppHintCard.iconKey), findsOneWidget);
  });
}
