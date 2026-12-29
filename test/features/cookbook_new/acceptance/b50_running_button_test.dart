// B50 (Look) of lib/features/cookbook_new/CRITERIA.md (user, phone test
// 2026-12-24): the button of a card in "Läuft" stands at the right of its
// card, vertically centred; only at very large text it stands under the
// texts, then in every card alike, whatever the length of the name.
//
// Red for the right reason today: a long name pushes the button under the
// texts while the card with a short name keeps it beside them.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/cookbook_running_section.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../../../helpers/look_text_checks.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _short = 'Chili';
const _long = 'Spaghetti Bolognese mit frischen Tomaten und Parmesan';
const _open = 'Linseneintopf';

CookbookRun _run(String id, String name) => CookbookRun(
  run: CookRun.fromJson({
    ...buildCookRun(id: id, startedAt: DateTime(2026, 11, 24, 9)).toJson(),
    'name': name,
  }),
  startedByMe: true,
  nextTimer: null,
);

Future<void> _pump(WidgetTester tester, {required double scale}) async {
  tester.view
    ..physicalSize = const Size(360, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [clockProvider.overrideWithValue(() => acceptanceNow)],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: CookbookRunningSection(
              runs: [_run('short', _short), _run('long', _long)],
              openMeals: [
                preparedMealTestData(id: 'open', name: _open).copyWith(
                  inPot: false,
                  pendingRecipeIngredients: const ['40 g Butter'],
                ),
              ],
              onContinueMeal: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// The card, the texts and the button of the meal [name].
({Rect card, Rect texts, Rect button}) _rects(
  WidgetTester tester,
  String name,
) {
  final title = paragraphOf(name);
  final card = find.ancestor(of: title, matching: find.byType(AppCard));
  return (
    card: tester.getRect(card),
    texts: tester.getRect(
      find.ancestor(of: title, matching: find.byType(Column)).first,
    ),
    button: tester.getRect(
      find.descendant(of: card, matching: find.byType(FilledButton)),
    ),
  );
}

bool _isUnder(({Rect card, Rect texts, Rect button}) rects) =>
    rects.button.top >= rects.texts.bottom;

void _expectAtTheRight(({Rect card, Rect texts, Rect button}) rects) {
  // One pixel for the hairline of the card.
  expect(
    rects.card.right - rects.button.right,
    lessThanOrEqualTo(AppInsets.card.right + 1),
    reason: 'the button stands at the right of its card',
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('B50: every button stands at the right of its card, centred, '
      'beside the texts', (tester) async {
    await _pump(tester, scale: 1);

    for (final name in [_short, _long, _open]) {
      final rects = _rects(tester, name);
      _expectAtTheRight(rects);
      expect(
        rects.button.left,
        greaterThanOrEqualTo(rects.texts.right),
        reason: '$name: the button is beside the texts',
      );
      expect(
        rects.button.center.dy,
        moreOrLessEquals(rects.card.center.dy, epsilon: 1),
        reason: '$name: the button is vertically centred',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('B50: at very large text every button stands under its texts, '
      'at the right', (tester) async {
    await _pump(tester, scale: 2);

    for (final name in [_short, _long, _open]) {
      final rects = _rects(tester, name);
      expect(_isUnder(rects), isTrue, reason: '$name: under the texts');
      _expectAtTheRight(rects);
      expectShownInFull(tester, paragraphOf(name));
    }
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 1.15, 1.3, 1.5]) {
    testWidgets('B50: the cards look alike at text scale $scale', (
      tester,
    ) async {
      await _pump(tester, scale: scale);

      expect({
        for (final name in [_short, _long, _open])
          _isUnder(_rects(tester, name)),
      }, hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('B54: neither a running cooking nor an open meal has a kcal '
      'bar', (tester) async {
    await _pump(tester, scale: 1);

    expect(paragraphOf(_open), findsOneWidget);
    expect(kcalBarsIn(), findsNothing);
  });
}
