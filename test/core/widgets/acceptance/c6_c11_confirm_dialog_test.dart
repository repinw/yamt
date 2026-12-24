import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';

// C6 to C11 in lib/core/widgets/CRITERIA.md: the confirm dialog. German
// texts. It is driven through the two public entries: askConfirmation and
// AppLeaveGuard.

const _title = 'Linsensuppe entfernen?';
const _sentence = 'Wir löschen das Rezept aus dem Kochbuch.';

late Outcome<bool> _outcome;

Future<void> _ask(
  WidgetTester tester, {
  String title = _title,
  String deed = 'Entfernen',
  String sentence = _sentence,
  Size size = phoneSize,
}) async {
  setScreen(tester, size: size);
  _outcome = Outcome<bool>();
  await pumpOpener(
    tester,
    onOpen: (context) => _outcome.track(
      askConfirmation(context, title: title, deed: deed, consequence: sentence),
    ),
  );
  await tapOpen(tester);
}

Rect _surface(WidgetTester tester) => tester.getRect(
  find.descendant(of: questionDialog, matching: find.byType(Material)).first,
);

void main() {
  // Real glyph widths: the placeholder font is as wide as it is high.
  setUpAll(loadAppFonts);

  group('C6: a dialog in the middle', () {
    testWidgets('C6: title, one sentence below, over a dim scrim', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final title = find.descendant(
        of: questionDialog,
        matching: find.text(_title),
      );
      final sentence = find.descendant(
        of: questionDialog,
        matching: find.text(_sentence),
      );
      expect(title, findsOneWidget);
      expect(sentence, findsOneWidget);
      expect(
        tester.getRect(sentence).top,
        greaterThanOrEqualTo(tester.getRect(title).bottom - 1),
      );
      final dim = tester
          .widgetList<ModalBarrier>(find.byType(ModalBarrier))
          .where((b) => b.color != null && b.color!.a > 0);
      expect(dim, isNotEmpty, reason: 'a dim scrim');
    });

    testWidgets('C6: it stands in the middle of the screen', (tester) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final box = _surface(tester);
      expect(box.center.dx, closeTo(200, 2));
      expect(box.center.dy, closeTo(400, 80));
      expect(box.width, lessThan(400));
      expect(box.top, greaterThan(40));
      expect(box.bottom, lessThan(760));
    });

    testWidgets('C6: rounded corners of 24 and an inner padding of 24', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final material = tester.widget<Material>(
        find
            .descendant(of: questionDialog, matching: find.byType(Material))
            .first,
      );
      final shape = material.shape;
      expect(shape, isA<RoundedRectangleBorder>());
      expect(
        (shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(24),
      );
      final box = _surface(tester);
      final title = tester.getRect(find.text(_title));
      expect(title.left - box.left, closeTo(24, 1));
      expect(title.top - box.top, closeTo(24, 1));
      final buttons = questionButtons();
      expect(
        box.right - tester.getRect(buttons.last).right,
        closeTo(24, 1),
        reason: 'the right button ends 24 before the dialog edge',
      );
      expect(box.bottom - tester.getRect(buttons.last).bottom, closeTo(24, 1));
    });

    testWidgets('C6: no sheet from below, no handle', (tester) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      expect(find.byType(AppSheet), findsNothing);
      expect(find.byKey(AppSheet.handleKey), findsNothing);
    });
  });

  group('C7: two buttons side by side', () {
    testWidgets('C7: deed left, safe choice right, one row', (tester) async {
      await _ask(tester);

      expectQuestion(
        tester,
        title: _title,
        deed: 'Entfernen',
        sentence: _sentence,
        safe: safeKeep,
      );
    });

    testWidgets('C7: each button is half of the content, at least 48 high', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final box = _surface(tester);
      final content = box.width - 48;
      final buttons = questionButtons();
      expect(buttons, hasLength(2));
      final left = tester.getRect(buttons.first);
      final right = tester.getRect(buttons.last);
      expect(left.width, closeTo(right.width, 1));
      expect(left.width, greaterThan(content * 0.4));
      expect(left.width, lessThanOrEqualTo(content / 2 + 1));
      expect(left.height, greaterThanOrEqualTo(48));
      expect(right.height, greaterThanOrEqualTo(48));
      expect(left.right, lessThan(right.left + 1));
    });

    testWidgets('C7: no "OK", "Ja", "Nein", "Abbrechen", no third button', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      expect(questionButtons(), hasLength(2));
      for (final word in ['OK', 'Ja', 'Nein', 'Abbrechen']) {
        expect(find.text(word), findsNothing);
      }
    });
  });

  group('C8: the look of the two buttons', () {
    testWidgets('C8: the deed has its label in the error colour', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final deed = find.descendant(
        of: questionButtons().first,
        matching: find.text('Entfernen'),
      );
      expect(paintedColor(tester, deed), scheme.error);
    });

    testWidgets('C8: the deed button has a grey background', (tester) async {
      await _ask(tester);

      final deed = find.byKey(AppConfirmDialog.deedKey);
      expect(deed, findsOneWidget);
      final material = tester.widget<Material>(
        find.descendant(of: deed, matching: find.byType(Material)).first,
      );
      final color = material.color!;
      final channels = [color.r, color.g, color.b];
      final spread = channels.reduce(math.max) - channels.reduce(math.min);
      expect(spread, lessThan(0.05), reason: 'a grey: no accent tint');
      expect(color.a, 1);
      expect(color.r, greaterThan(0.6), reason: 'a light tonal grey');
      expect(color.r, lessThan(0.97), reason: 'not the white of the dialog');
    });

    testWidgets('C8: the safe button is filled, the deed button is not', (
      tester,
    ) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final safe = find.descendant(
        of: questionButtons().last,
        matching: find.text(safeKeep),
      );
      // The label of a filled accent button is in the colour on the accent.
      expect(paintedColor(tester, safe), scheme.onPrimary);
      final deed = find.descendant(
        of: questionButtons().first,
        matching: find.text('Entfernen'),
      );
      expect(paintedColor(tester, deed), isNot(scheme.onPrimary));
    });
  });

  group('C9: no X; the scrim and back act like the safe button', () {
    testWidgets('C9: the deed button returns true', (tester) async {
      await _ask(tester);

      await tapDeed(tester);

      expect(_outcome.done, isTrue);
      expect(_outcome.value, isTrue);
      expect(questionIsOpen(), isFalse);
    });

    for (final way in QuestionWayOut.values) {
      testWidgets('C9: ${way.name} closes it and does nothing', (tester) async {
        await _ask(tester);
        expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');

        await leaveQuestionBy(tester, way);

        expect(questionIsOpen(), isFalse);
        expect(_outcome.done, isTrue);
        expect(_outcome.value, isFalse);
      });
    }

    testWidgets('C9: there is no X in the dialog', (tester) async {
      await _ask(tester);

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      expect(
        find.descendant(of: questionDialog, matching: find.byType(IconButton)),
        findsNothing,
      );
      expect(find.byKey(AppSheet.closeKey), findsNothing);
      expect(find.byIcon(Icons.close), findsNothing);
    });
  });

  group("C10: the safe button's label", () {
    testWidgets('C10: a deed on saved data: "Behalten"', (tester) async {
      await _ask(tester);

      expect(
        find.descendant(
          of: questionButtons().last,
          matching: find.text(safeKeep),
        ),
        findsOneWidget,
      );
    });

    testWidgets('C10: the leave guard of an editor: "Weiter bearbeiten"', (
      tester,
    ) async {
      setScreen(tester);
      await pumpOpener(
        tester,
        onOpen: (context) => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const AppLeaveGuard(
              isDirty: true,
              title: 'Schnelleintrag verwerfen?',
              consequence: 'Wir speichern den Eintrag nicht.',
              child: Scaffold(body: Text('Editor')),
            ),
          ),
        ),
      );
      await tapOpen(tester);
      await tester.binding.handlePopRoute();
      await settleQuestion(tester);

      expectQuestion(
        tester,
        title: 'Schnelleintrag verwerfen?',
        deed: 'Verwerfen',
        sentence: 'Wir speichern den Eintrag nicht.',
        safe: safeContinue,
      );
    });
  });

  group('C11: a long button label wraps', () {
    testWidgets('C11: "Von der Liste nehmen" wraps, is not cut, buttons '
        'stay equal', (tester) async {
      await _ask(
        tester,
        title: 'Eier von der Liste nehmen?',
        deed: 'Von der Liste nehmen',
        sentence: 'Wir löschen den Eintrag von der Einkaufsliste.',
        size: const Size(320, 640),
      );

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final buttons = questionButtons();
      expect(buttons, hasLength(2));
      final label = find.descendant(
        of: buttons.first,
        matching: find.text('Von der Liste nehmen'),
      );
      expect(label, findsOneWidget, reason: 'the whole label, not cut');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: label, matching: find.byType(RichText)).first,
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      final safe = find.descendant(
        of: buttons.last,
        matching: find.text(safeKeep),
      );
      expect(
        tester.getRect(label).height,
        greaterThan(tester.getRect(safe).height * 1.5),
        reason: 'the long label stands on two lines',
      );
      final left = tester.getRect(buttons.first);
      final right = tester.getRect(buttons.last);
      expect(left.width, closeTo(right.width, 1), reason: 'half the width');
      expect(left.height, closeTo(right.height, 1), reason: 'same height');
    });
  });

  group('C7, C11: a word that does not fit stacks the buttons', () {
    // Changed 2026-12-24 (product_search_hub K31, round 5 B5).
    testWidgets('C7: text size 2.0, "Verwerfen" does not fit into half the '
        'width: the deed on top, each button the full width, 48 high, no '
        'word broken', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _ask(
        tester,
        title: 'Verwerfen?',
        deed: 'Verwerfen',
        sentence: 'Wir speichern den Eintrag nicht.',
        size: const Size(360, 800),
      );

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      final buttons = questionButtons();
      expect(buttons, hasLength(2));
      final deed = tester.getRect(buttons.first);
      final safe = tester.getRect(buttons.last);
      expect(deed.bottom, lessThanOrEqualTo(safe.top), reason: 'deed on top');
      final content = _surface(tester).width - 48;
      expect(deed.width, closeTo(content, 1), reason: 'the full width');
      expect(safe.width, closeTo(content, 1), reason: 'the full width');
      expect(deed.height, greaterThanOrEqualTo(48));
      expect(safe.height, greaterThanOrEqualTo(48));
      final word = find.descendant(
        of: buttons.first,
        matching: find.text('Verwerfen'),
      );
      expect(word, findsOneWidget, reason: 'the whole word');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: word, matching: find.byType(RichText)).first,
      );
      final tops = {
        for (final box in paragraph.getBoxesForSelection(
          TextSelection(
            baseOffset: 0,
            extentOffset: paragraph.text.toPlainText().length,
          ),
        ))
          box.top.round(),
      };
      expect(tops, hasLength(1), reason: 'the word is not broken inside');
      expect(tester.takeException(), isNull);
    });

    testWidgets('C7: text size 1.0: the same words stay in one row', (
      tester,
    ) async {
      await _ask(
        tester,
        title: 'Verwerfen?',
        deed: 'Verwerfen',
        sentence: 'Wir speichern den Eintrag nicht.',
        size: const Size(360, 800),
      );

      final buttons = questionButtons();
      final deed = tester.getRect(buttons.first);
      final safe = tester.getRect(buttons.last);
      expect(safe.top, closeTo(deed.top, 1), reason: 'one row');
      expect(safe.left, greaterThan(deed.right - 1));
    });
  });

  group('the dialog stays usable', () {
    testWidgets('at text scale 2.0 on 320x640 nothing overflows and both '
        'buttons stay visible', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _ask(
        tester,
        title: 'Eier von der Liste nehmen?',
        deed: 'Von der Liste nehmen',
        sentence:
            'Wir löschen den Eintrag von der Einkaufsliste und alles, was '
            'du dazu notiert hast.',
        size: const Size(320, 640),
      );

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      expect(tester.takeException(), isNull, reason: 'no overflow');
      const screen = Rect.fromLTWH(0, 0, 320, 640);
      for (final button in questionButtons()) {
        final rect = tester.getRect(button);
        expect(rect.isEmpty, isFalse);
        expect(screen.contains(rect.topLeft), isTrue);
        expect(screen.contains(rect.bottomRight), isTrue);
      }
      await leaveQuestionBy(tester, QuestionWayOut.safeButton);
      expect(_outcome.value, isFalse);
    });

    testWidgets('on a wide screen the dialog is at most 560 wide', (
      tester,
    ) async {
      await _ask(tester, size: const Size(1200, 800));

      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');
      expect(_surface(tester).width, lessThanOrEqualTo(560));
      expect(_surface(tester).center.dx, closeTo(600, 2));
    });

    testWidgets('the dialog names itself with the title for a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _ask(tester);
      expect(safeLabel, findsOneWidget, reason: 'a confirm dialog is open');

      final named = <SemanticsNode>[];
      void walk(SemanticsNode node) {
        final data = node.getSemanticsData();
        if (data.flagsCollection.scopesRoute && data.label.contains(_title)) {
          named.add(node);
        }
        node.visitChildren((child) {
          walk(child);
          return true;
        });
      }

      walk(
        tester
            .binding
            .renderViews
            .first
            .owner!
            .semanticsOwner!
            .rootSemanticsNode!,
      );
      expect(named, isNotEmpty, reason: 'a route node with the title as name');
      semantics.dispose();
    });
  });
}
