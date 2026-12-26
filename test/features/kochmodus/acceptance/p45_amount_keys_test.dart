import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_cooking_edit_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../amount_keypad.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import '../presentation/kochmodus_sheet_pump.dart';
import 'review_harness.dart';
import 'vorbereiten_harness.dart';

// P45: "Menge für dieses Kochen" has the keys of "Wiegen" (K41): the number,
// the keys 0 to 9 and ⌫ and the main button; the phone's keyboard never
// opens. The sheet opens from "Menge ändern" (P9), from "Für dieses Kochen
// ändern" (F16) and from "Andere Menge" of "Wie viel nimmst du?" (K18).

Finder get _sheet => find.byType(BottomSheet);

bool _applyEnabled(WidgetTester tester) =>
    tester
        .widget<FilledButton>(find.byKey(KochmodusAmountSheet.applyKey))
        .onPressed !=
    null;

// "500 g Rinderhack" on 500 g of the Vorrat, shown by "Menge ändern".
Future<Vorbereiten> _openFromRow(
  WidgetTester tester, {
  int? own,
  String text = '500 g Rinderhack',
}) async {
  final v = await Vorbereiten.open(
    tester,
    run: vorbereitenRun([pickedLine('l', text, 'hack', 500, own: own)]),
    stock: [food('hack', 'Rinderhack', 1000)],
  );
  await v.tapRow('l');
  await v.tapInSheet('Menge ändern');
  return v;
}

void _expectNoPhoneKeyboard(WidgetTester tester) {
  expect(amountSheetHasTextInput(), isFalse, reason: 'no text input');
  expect(tester.testTextInput.isVisible, isFalse, reason: 'no keyboard');
  expect(
    FocusManager.instance.primaryFocus?.context?.widget is EditableText,
    isFalse,
    reason: 'no focused text input',
  );
}

void main() {
  group('P45: the keys of "Wiegen" on "Menge für dieses Kochen"', () {
    testWidgets('P45: from "Menge ändern": the keypad, the number, the '
        'presets and "Übernehmen" are there from the start, no keyboard', (
      tester,
    ) async {
      await _openFromRow(tester, own: 400);

      for (final digit in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]) {
        expect(amountDigitKey(digit), findsOneWidget, reason: 'key $digit');
      }
      expect(amountBackspaceKey, findsOneWidget);
      expect(shownAmount(tester), '400');
      expect(find.byKey(KochmodusAmountSheet.fewerKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.moreKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.availableKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.recipeKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.applyKey), findsOneWidget);
      expect(find.text('Rezept: 500\u00A0g für 4'), findsOneWidget);
      // Whole numbers only: no comma key.
      expect(find.text(','), findsNothing);
      expect(find.text('.'), findsNothing);
      _expectNoPhoneKeyboard(tester);
    });

    testWidgets('P45: the keypad stands in the same places as in "Wiegen"', (
      tester,
    ) async {
      await _openFromRow(tester);
      final amountKeys = {
        for (var d = 0; d < 10; d++) d: tester.getCenter(amountDigitKey(d)),
      };
      Navigator.of(tester.element(_sheet)).pop();
      await tester.pumpAndSettle();
      // The same grid: three keys in a row, 0 in the middle of the last row.
      expect(amountKeys[1]!.dy, amountKeys[2]!.dy);
      expect(amountKeys[2]!.dy, amountKeys[3]!.dy);
      expect(amountKeys[1]!.dx, lessThan(amountKeys[2]!.dx));
      expect(amountKeys[2]!.dx, lessThan(amountKeys[3]!.dx));
      expect(amountKeys[0]!.dx, amountKeys[2]!.dx);
      expect(amountKeys[0]!.dy, greaterThan(amountKeys[7]!.dy));
    });

    group('the table', () {
      final rows = <(String, String, String)>[
        ('4, 0, 0', '400', '400 g (the first digit replaces the number)'),
        ('4, 0, 0, ⌫', '40', '40 g'),
        ('1, 2, 3, 4, 5, 6', '12345', '12345 g (five digits at most)'),
        ('0, 7', '7', '7 g (no leading 0)'),
      ];
      for (final (taps, digits, meaning) in rows) {
        testWidgets('P45: the sheet shows 500 g, I tap $taps: $meaning', (
          tester,
        ) async {
          final v = await _openFromRow(tester);
          expect(shownAmount(tester), '500');

          for (final key in taps.split(', ')) {
            if (key == '⌫') {
              await tapAmountBackspace(tester);
            } else {
              await tapAmountDigits(tester, key);
            }
          }

          expect(shownAmount(tester), digits);
          expect(_applyEnabled(tester), isTrue);
          _expectNoPhoneKeyboard(tester);
          await v.tap(find.byKey(KochmodusAmountSheet.applyKey));
          expect((await v.stored()).lineOf('l')!.amount, int.parse(digits));
        });
      }

      testWidgets('P45: the sheet shows 500 g, I tap ⌫: empty, "Übernehmen" '
          'is off', (tester) async {
        await _openFromRow(tester);

        await tapAmountBackspace(tester);

        expect(shownAmount(tester), noAmountShown);
        expect(_applyEnabled(tester), isFalse);
      });

      testWidgets('P45: ⌫ on every digit empties it, a digit then starts '
          'again', (tester) async {
        await _openFromRow(tester);

        await clearAmount(tester);
        expect(shownAmount(tester), noAmountShown);
        await tapAmountDigits(tester, '9');

        expect(shownAmount(tester), '9');
        expect(_applyEnabled(tester), isTrue);
      });

      testWidgets('P45: the sheet shows 500 g, I tap +: 550 g; a digit '
          'after it replaces that number again', (tester) async {
        await _openFromRow(tester);

        await tester.tap(find.byKey(KochmodusAmountSheet.moreKey));
        await tester.pumpAndSettle();
        expect(shownAmount(tester), '550');
        await tapAmountDigits(tester, '7');

        expect(shownAmount(tester), '7');
      });

      testWidgets('P45: the sheet shows 400 g, I tap "Rezept": the recipe\'s '
          'amount, 500 g', (tester) async {
        final v = await _openFromRow(tester, own: 400);
        expect(shownAmount(tester), '400');

        await tester.tap(find.byKey(KochmodusAmountSheet.recipeKey));
        await tester.pumpAndSettle();

        expect(shownAmount(tester), '500');
        await v.tap(find.byKey(KochmodusAmountSheet.applyKey));
        expect((await v.stored()).lineOf('l')!.amount, isNull);
      });
    });

    testWidgets('P45: pulling the sheet down changes nothing', (tester) async {
      final v = await _openFromRow(tester);
      await tapAmountDigits(tester, '400');

      await tester.fling(_sheet, const Offset(0, 600), 2000);
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect((await v.stored()).lineOf('l')!.amount, isNull);
    });

    testWidgets('P45: going back changes nothing', (tester) async {
      final v = await _openFromRow(tester);
      await tapAmountDigits(tester, '400');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_sheet, findsNothing);
      expect((await v.stored()).lineOf('l')!.amount, isNull);
    });

    testWidgets('P45: from "Für dieses Kochen ändern": the same keys, no '
        'keyboard, 400 g reaches the line', (tester) async {
      final w = await ReviewPage.open(
        tester,
        run: vorbereitenRun([
          pickedLine('a', '500 g Hackfleisch', 'hack', 500),
        ]),
        stock: [food('hack', 'Hackfleisch', 1000)],
      );
      await w.openEdit();
      await w.tap(find.byKey(KochmodusCookingEditRow.amountKey('a')));

      expect(amountDigitKey(4), findsOneWidget);
      expect(amountBackspaceKey, findsOneWidget);
      expect(shownAmount(tester), '500');
      _expectNoPhoneKeyboard(tester);
      await tapAmountDigits(tester, '400');
      expect(shownAmount(tester), '400');
      await w.tap(find.byKey(KochmodusAmountSheet.applyKey));
      await w.tap(find.text('Für dieses Kochen übernehmen'));

      expect((await w.stored()).lineOf('a')!.amount, 400);
    });
  });

  group('P45: from "Andere Menge" of "Wie viel nimmst du?" (K18)', () {
    late KochmodusCookingHarness harness;

    setUp(() async => harness = await KochmodusCookingHarness.open());

    Future<void> openThrough(
      WidgetTester tester,
      String text,
      String name,
    ) async {
      await harness.stock(tester, [food('f', name, 500)]);
      await harness.store(
        tester,
        buildCookRun(
          pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
          steps: const [],
          lines: [textLine('a', text), textLine('b', 'Milch')],
        ),
      );
      await openPage(
        tester,
        harness,
        const KochmodusAssignPage(recipeId: 't1'),
        locale: const Locale('de'),
        routes: [
          GoRoute(
            path: AppRoutes.homeCookRun,
            builder: (context, state) =>
                KochmodusPage.run(runId: state.pathParameters['runId']!),
          ),
        ],
      );
      await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
      await harness.idle(tester);
      await tester.tap(find.byKey(pickRowKey('f')));
      await harness.idle(tester);
      await tester.tap(
        find.byKey(KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.other)),
      );
      await harness.idle(tester);
    }

    testWidgets('P45: "400 g Hackfleisch" on 500 g: the amount sheet with '
        'the keys of "Wiegen", no keyboard', (tester) async {
      await openThrough(tester, '400 g Hackfleisch', 'Hackfleisch');

      expect(find.byKey(KochmodusAmountSheet.applyKey), findsOneWidget);
      expect(find.byKey(KochmodusWeighSheet.confirmKey), findsNothing);
      expect(amountDigitKey(5), findsOneWidget);
      expect(amountBackspaceKey, findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.fewerKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.moreKey), findsOneWidget);
      _expectNoPhoneKeyboard(tester);

      await tapAmountDigits(tester, '300');

      expect(shownAmount(tester), '300');
    });

    testWidgets('P45: "1 Zwiebel": "Andere Menge" still opens "Wiegen" '
        '(K18)', (tester) async {
      await openThrough(tester, '1 Zwiebel', 'Zwiebel rot');

      expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
      expect(find.byKey(KochmodusAmountSheet.applyKey), findsNothing);
    });
  });

  group('P45: parts of a unit and a small phone', () {
    KochmodusLineView view(String text) {
      final run = buildCookRun(
        pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
        lines: [textLine('a', text)],
      );
      return buildKochmodusView(
        run: run,
        saved: true,
        ended: false,
        busy: false,
        reopened: false,
        finished: null,
        tab: null,
        items: const [],
        otherReservations: const {},
        utensils: const [],
        parser: const TemplateIngredientParser(),
      ).lines.single;
    }

    Future<List<KochmodusAmountChoice?>> open(
      WidgetTester tester,
      String text, {
      double width = 800,
      double height = 1200,
      double textScale = 1,
    }) async {
      final results = <KochmodusAmountChoice?>[];
      await pumpSheet<KochmodusAmountChoice>(
        tester,
        (context) =>
            KochmodusAmountSheet.show(context, line: view(text), portions: 4),
        results,
        width: width,
        height: height,
        textScale: textScale,
        locale: const Locale('de'),
      );
      return results;
    }

    testWidgets('P45: "1/4 Zwiebel" shows its part, no rounded number; the '
        'keys are there; "Übernehmen" untouched changes nothing', (
      tester,
    ) async {
      final results = await open(tester, '1/4 Zwiebel');

      expect(shownAmount(tester), noAmountShown);
      expect(
        find.descendant(of: _sheet, matching: find.text('1/4')),
        findsOneWidget,
      );
      expect(amountDigitKey(1), findsOneWidget);
      _expectNoPhoneKeyboard(tester);
      await tester.tap(find.byKey(KochmodusAmountSheet.applyKey));
      await tester.pumpAndSettle();

      expect(results, [null]);
    });

    testWidgets('P45: "1/4 Zwiebel", I tap 1: the whole number 1, '
        '"Übernehmen" gives it', (tester) async {
      final results = await open(tester, '1/4 Zwiebel');

      await tapAmountDigits(tester, '1');
      expect(shownAmount(tester), '1');
      await tester.tap(find.byKey(KochmodusAmountSheet.applyKey));
      await tester.pumpAndSettle();

      expect(results, [(own: 1)]);
    });

    testWidgets('P45: 360 x 640 at text size 2.0: no overflow, the whole '
        'sheet fits or scrolls, "Übernehmen" can be reached', (tester) async {
      final results = await open(
        tester,
        '300 g Reis',
        width: 360,
        height: 640,
        textScale: 2,
      );

      await tapAmountDigits(tester, '99999');
      expect(shownAmount(tester), '99999');
      await tester.ensureVisible(find.byKey(KochmodusAmountSheet.applyKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(KochmodusAmountSheet.applyKey));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(results, [(own: 99999)]);
    });
  });
}
