import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import '../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance/acceptance_harness.dart';

const _pageCloseKey = Key('guarded_page_close');

final _dirty = ValueNotifier<bool>(false);

Widget _guarded(Widget child) => ValueListenableBuilder<bool>(
  valueListenable: _dirty,
  builder: (context, dirty, _) => AppLeaveGuard(
    isDirty: dirty,
    title: 'Änderungen verwerfen?',
    consequence: 'Das Produkt bleibt, wie es war.',
    child: child,
  ),
);

Future<void> _openSheet(WidgetTester tester, {required bool dirty}) async {
  _dirty.value = dirty;
  await pumpOpener(
    tester,
    onOpen: (context) => showAppSheet<void>(
      context,
      builder: (_) => _guarded(
        AppSheet(
          title: 'Bearbeiten',
          child: Column(children: rows(10)),
        ),
      ),
    ),
  );
  await tapOpen(tester);
}

Future<void> _openPage(WidgetTester tester, {required bool dirty}) async {
  _dirty.value = dirty;
  await pumpOpener(
    tester,
    onOpen: (context) => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _guarded(
          Scaffold(
            body: Center(
              child: IconButton(
                key: _pageCloseKey,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tapOpen(tester);
}

bool _questionOpen() => questionIsOpen();

bool _sheetOpen() => find.byKey(AppSheet.handleKey).evaluate().isNotEmpty;

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(() => _dirty.value = false);

  group('a clean sheet', () {
    testWidgets('closes on the X without a question', (tester) async {
      await _openSheet(tester, dirty: false);

      await tester.tap(find.byKey(AppSheet.closeKey));
      await _settle(tester);

      expect(_questionOpen(), isFalse);
      expect(_sheetOpen(), isFalse);
    });

    testWidgets('closes on system back without a question', (tester) async {
      await _openSheet(tester, dirty: false);

      await tester.binding.handlePopRoute();
      await _settle(tester);

      expect(_questionOpen(), isFalse);
      expect(_sheetOpen(), isFalse);
    });
  });

  group('a dirty sheet asks and stays open', () {
    for (final way in WayOut.values) {
      testWidgets('on ${way.name}', (tester) async {
        await _openSheet(tester, dirty: true);

        await leaveBy(
          tester,
          way,
          closeKey: AppSheet.closeKey,
          handleKey: AppSheet.handleKey,
        );

        expect(find.text('Änderungen verwerfen?'), findsOneWidget);
        expect(find.text('Verwerfen'), findsOneWidget);
        expect(find.text('Das Produkt bleibt, wie es war.'), findsOneWidget);
        expect(_questionOpen(), isTrue, reason: '"Weiter bearbeiten" shows');
        expect(find.text(safeContinue), findsOneWidget);
        expect(find.text('Bearbeiten'), findsOneWidget);
      });
    }

    testWidgets('leaving the question keeps the sheet', (tester) async {
      await _openSheet(tester, dirty: true);
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(_questionOpen(), isTrue);

      await leaveQuestionBy(tester, QuestionWayOut.scrim);

      expect(_questionOpen(), isFalse);
      expect(find.text('Bearbeiten'), findsOneWidget);
    });

    testWidgets('"Weiter bearbeiten" keeps the sheet', (tester) async {
      await _openSheet(tester, dirty: true);
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(_questionOpen(), isTrue);

      await leaveQuestionBy(tester, QuestionWayOut.safeButton);

      expect(_questionOpen(), isFalse);
      expect(find.text('Bearbeiten'), findsOneWidget);
    });

    testWidgets('back on the question keeps the sheet', (tester) async {
      await _openSheet(tester, dirty: true);
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(_questionOpen(), isTrue);

      await leaveQuestionBy(tester, QuestionWayOut.back);

      expect(_questionOpen(), isFalse);
      expect(find.text('Bearbeiten'), findsOneWidget);
    });

    testWidgets('the deed button closes the sheet', (tester) async {
      await _openSheet(tester, dirty: true);
      await tester.tap(find.byKey(AppSheet.closeKey));
      await _settle(tester);

      await tapDeed(tester);

      expect(_questionOpen(), isFalse);
      expect(find.text('Bearbeiten'), findsNothing);
      expect(_sheetOpen(), isFalse);
    });

    testWidgets('a fast fling down asks', (tester) async {
      await _openSheet(tester, dirty: true);

      await tester.fling(
        find.byKey(AppSheet.handleKey),
        const Offset(0, 60),
        2000,
      );
      await _settle(tester);

      expect(_questionOpen(), isTrue);
    });

    testWidgets('a long slow drag down asks', (tester) async {
      await _openSheet(tester, dirty: true);

      await tester.timedDrag(
        find.byKey(AppSheet.handleKey),
        const Offset(0, 300),
        const Duration(seconds: 3),
      );
      await _settle(tester);

      expect(_questionOpen(), isTrue);
    });

    testWidgets('a short slow drag neither closes nor asks', (tester) async {
      await _openSheet(tester, dirty: true);

      await tester.timedDrag(
        find.byKey(AppSheet.handleKey),
        const Offset(0, 30),
        const Duration(seconds: 2),
      );
      await _settle(tester);

      expect(_questionOpen(), isFalse);
      expect(find.text('Bearbeiten'), findsOneWidget);
    });
  });

  testWidgets('a clean guard stays silent when another PopScope blocks the '
      'pop', (tester) async {
    _dirty.value = false;
    await pumpOpener(
      tester,
      onOpen: (context) => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => PopScope<void>(
            canPop: false,
            child: _guarded(const Scaffold(body: Center(key: _pageCloseKey))),
          ),
        ),
      ),
    );
    await tapOpen(tester);

    await tester.binding.handlePopRoute();
    await _settle(tester);

    expect(_questionOpen(), isFalse);
    expect(find.byKey(_pageCloseKey), findsOneWidget);
  });

  testWidgets('a sheet field keeps focus and text when the sheet turns '
      'dirty', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    _dirty.value = false;
    await pumpOpener(
      tester,
      onOpen: (context) => showAppSheet<void>(
        context,
        builder: (_) => _guarded(
          AppSheet(
            title: 'Bearbeiten',
            child: TextField(
              key: const Key('guarded_field'),
              controller: controller,
              focusNode: focus,
              onChanged: (text) => _dirty.value = text.isNotEmpty,
            ),
          ),
        ),
      ),
    );
    await tapOpen(tester);
    await tester.tap(find.byKey(const Key('guarded_field')));
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.enterText(find.byKey(const Key('guarded_field')), '72.4');
    await _settle(tester);

    expect(_dirty.value, isTrue);
    expect(focus.hasFocus, isTrue);
    expect(controller.text, '72.4');

    // And back to clean: still the same field.
    await tester.enterText(find.byKey(const Key('guarded_field')), '');
    await _settle(tester);
    expect(_dirty.value, isFalse);
    expect(focus.hasFocus, isTrue);
  });

  group('a page', () {
    testWidgets('clean pops on the close button without a question', (
      tester,
    ) async {
      await _openPage(tester, dirty: false);

      await tester.tap(find.byKey(_pageCloseKey));
      await _settle(tester);

      expect(_questionOpen(), isFalse);
      expect(find.byKey(_pageCloseKey), findsNothing);
    });

    testWidgets('dirty asks on the close button and on back', (tester) async {
      await _openPage(tester, dirty: true);

      await tester.tap(find.byKey(_pageCloseKey));
      await _settle(tester);
      expect(find.text('Änderungen verwerfen?'), findsOneWidget);
      await leaveQuestionBy(tester, QuestionWayOut.scrim);
      expect(find.byKey(_pageCloseKey), findsOneWidget);

      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('Änderungen verwerfen?'), findsOneWidget);
      expect(find.byKey(_pageCloseKey), findsOneWidget);
    });

    testWidgets('dirty: the deed button pops the page', (tester) async {
      await _openPage(tester, dirty: true);
      await tester.binding.handlePopRoute();
      await _settle(tester);

      await tapDeed(tester);

      expect(find.byKey(_pageCloseKey), findsNothing);
      expect(find.byKey(openKey), findsOneWidget);
    });

    testWidgets('a page that turns clean pops again without asking', (
      tester,
    ) async {
      await _openPage(tester, dirty: true);
      _dirty.value = false;
      await tester.pump();

      await tester.binding.handlePopRoute();
      await _settle(tester);

      expect(_questionOpen(), isFalse);
      expect(find.byKey(_pageCloseKey), findsNothing);
    });
  });
}
