import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance_harness.dart';

const _status = 40.0;
const _gesture = 34.0;

void main() {
  late Outcome<String> outcome;
  late List<int> tapped;

  Future<void> open(
    WidgetTester tester, {
    required int rowCount,
    bool withBottomBar = false,
    double top = 0,
    double bottom = 0,
  }) async {
    setScreen(tester, top: top, bottom: bottom);
    outcome = Outcome<String>();
    tapped = [];
    await pumpOpener(
      tester,
      withBottomBar: withBottomBar,
      onOpen: (context) => outcome.track(
        showAppSheet<String>(
          context,
          builder: (_) => AppSheet(
            title: 'Auswahl',
            child: Column(children: rows(rowCount, onTap: tapped.add)),
          ),
        ),
      ),
    );
    await tapOpen(tester);
  }

  Finder scrollable() => find.descendant(
    of: find.byKey(AppSheet.scrollKey),
    matching: find.byType(Scrollable),
    matchRoot: true,
  );

  testWidgets('S3: scrolling a long list keeps handle, title and X', (
    tester,
  ) async {
    await open(tester, rowCount: 30);
    final handle = tester.getRect(find.byKey(AppSheet.handleKey));
    final title = tester.getRect(find.text('Auswahl'));
    final close = tester.getRect(find.byKey(AppSheet.closeKey));
    final firstRow = tester.getRect(find.byKey(const ValueKey('row-0')));

    await tester.drag(scrollable().first, const Offset(0, -3000));
    await tester.pump();
    await tester.drag(scrollable().first, const Offset(0, -3000));
    await tester.pump();

    expect(tester.getRect(find.byKey(AppSheet.handleKey)), handle);
    expect(tester.getRect(find.text('Auswahl')), title);
    expect(tester.getRect(find.byKey(AppSheet.closeKey)), close);
    final movedRow = find.byKey(const ValueKey('row-0'));
    expect(
      movedRow.evaluate().isEmpty ||
          tester.getRect(movedRow).top < firstRow.top,
      isTrue,
    );
  });

  testWidgets('S3: the last row of a long list can be reached and tapped', (
    tester,
  ) async {
    await open(tester, rowCount: 30);
    final last = find.byKey(const ValueKey('row-29'));

    await tester.scrollUntilVisible(last, 200, scrollable: scrollable().first);
    await tester.tap(last);

    expect(tapped, [29]);
  });

  testWidgets('S4: a tall sheet is at most 85 % of the screen', (tester) async {
    await open(tester, rowCount: 30, top: _status, bottom: _gesture);

    final sheet = tester.getRect(find.byType(AppSheet));
    expect(sheet.height, lessThanOrEqualTo(800 * 0.85 + 0.5));
  });

  testWidgets('S4: above a tall sheet the scrim shows and closes it', (
    tester,
  ) async {
    await open(tester, rowCount: 30, top: _status, bottom: _gesture);

    final sheet = tester.getRect(find.byType(AppSheet));
    expect(sheet.top, greaterThanOrEqualTo(800 * 0.15 - 0.5));
    expect(
      find.byWidgetPredicate(
        (w) => w is ModalBarrier && w.color != null && w.color!.a > 0,
      ),
      findsWidgets,
    );
    await tester.tapAt(Offset(200, sheet.top / 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(outcome.done, isTrue);
  });

  testWidgets('S4: the handle never sits under the status bar', (tester) async {
    await open(tester, rowCount: 30, top: _status, bottom: _gesture);

    expect(
      tester.getRect(find.byKey(AppSheet.handleKey)).top,
      greaterThanOrEqualTo(_status),
    );
  });

  testWidgets('S5: a short sheet ends below its last row, no empty space', (
    tester,
  ) async {
    await open(tester, rowCount: 5, bottom: _gesture);

    final sheet = tester.getRect(find.byType(AppSheet));
    final last = tester.getRect(find.byKey(const ValueKey('row-4')));
    expect(sheet.bottom, closeTo(800, 1));
    expect(sheet.height, lessThan(800 * 0.6));
    final emptySpace = 800 - _gesture - last.bottom;
    expect(emptySpace, greaterThanOrEqualTo(0));
    expect(emptySpace, lessThanOrEqualTo(24));
    expect(find.text('Fertig'), findsNothing);
  });

  testWidgets(
    'S6: the last row of a short sheet stands above the gesture bar',
    (tester) async {
      await open(tester, rowCount: 5, top: _status, bottom: _gesture);

      expect(
        tester.getRect(find.byKey(const ValueKey('row-4'))).bottom,
        lessThanOrEqualTo(800 - _gesture),
      );
    },
  );

  testWidgets('S6: the end of a long list stands above the gesture bar', (
    tester,
  ) async {
    await open(tester, rowCount: 30, top: _status, bottom: _gesture);
    final last = find.byKey(const ValueKey('row-29'));

    await tester.scrollUntilVisible(last, 200, scrollable: scrollable().first);
    await tester.drag(scrollable().first, const Offset(0, -3000));
    await tester.pump();

    expect(tester.getRect(last).bottom, lessThanOrEqualTo(800 - _gesture));
  });

  testWidgets('S7: the sheet covers the bottom bar and blocks it', (
    tester,
  ) async {
    await open(tester, rowCount: 3, withBottomBar: true);

    final sheet = tester.getRect(find.byType(AppSheet));
    final bar = tester.getRect(find.byKey(bottomBarKey));
    expect(sheet.bottom, closeTo(800, 1));
    expect(sheet.top, lessThan(bar.top));

    await tester.tapAt(bar.center - const Offset(0, 30));
    await tester.pump();
    expect(bottomBarTaps, 0);
  });

  testWidgets('S7: a sheet over the bar closes by the scrim only', (
    tester,
  ) async {
    await open(tester, rowCount: 3, withBottomBar: true);

    await tester.tapAt(const Offset(200, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.done, isTrue);
    expect(bottomBarTaps, 0);
  });

  group('S8 through showAppSheet', () {
    const message = 'Speichern hat nicht geklappt.';
    const buttonKey = ValueKey('main-button');

    Future<void> openFailing(WidgetTester tester, {required int rows}) async {
      setScreen(tester);
      outcome = Outcome<String>();
      await pumpOpener(
        tester,
        onOpen: (context) => outcome.track(
          showAppSheet<String>(
            context,
            builder: (_) => _FailingSheet(rowCount: rows, message: message),
          ),
        ),
      );
      await tapOpen(tester);
    }

    Future<void> tapSave(WidgetTester tester) async {
      await tester.tap(find.byKey(buttonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
      'S8: a failing action shows one error line above the main button',
      (tester) async {
        await openFailing(tester, rows: 3);
        expect(find.byKey(AppSheet.errorKey), findsNothing);

        await tapSave(tester);

        expect(find.text(message), findsOneWidget);
        expect(textColor(tester, find.text(message)), scheme.error);
        final error = tester.getRect(find.byKey(AppSheet.errorKey));
        final button = tester.getRect(find.byKey(buttonKey));
        expect(error.bottom, lessThanOrEqualTo(button.top));
        expect(button.top - error.bottom, lessThanOrEqualTo(16));
        expect(outcome.done, isFalse);
        expect(find.byKey(AppSheet.handleKey), findsOneWidget);
      },
    );

    testWidgets('S8: the sheet stays open and the error is no snackbar', (
      tester,
    ) async {
      await openFailing(tester, rows: 3);

      await tapSave(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(AppSheet), findsOneWidget);
      expect(outcome.done, isFalse);
    });

    testWidgets(
      'S8: with a long list the button and the error stay while it scrolls',
      (tester) async {
        await openFailing(tester, rows: 30);
        await tapSave(tester);
        final error = tester.getRect(find.byKey(AppSheet.errorKey));
        final button = tester.getRect(find.byKey(buttonKey));

        await tester.drag(scrollable().first, const Offset(0, -3000));
        await tester.pump();

        expect(tester.getRect(find.byKey(AppSheet.errorKey)), error);
        expect(tester.getRect(find.byKey(buttonKey)), button);
        expect(button.bottom, lessThanOrEqualTo(800));
        expect(button.top, greaterThan(error.bottom - 1));
        expect(find.byKey(const ValueKey('row-29')), findsOneWidget);
      },
    );
  });

  group('S8', () {
    Future<void> pumpFrame(
      WidgetTester tester, {
      String? error,
      bool withFooter = true,
    }) async {
      setScreen(tester);
      await pumpGermanApp(
        tester,
        Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: AppSheet(
              title: 'Speichern',
              error: error,
              footer: withFooter
                  ? FilledButton(
                      key: const ValueKey('main-button'),
                      onPressed: () {},
                      child: const Text('Speichern'),
                    )
                  : null,
              child: const SizedBox(
                key: ValueKey('content'),
                height: 120,
                width: double.infinity,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('S8: an error line shows directly above the main button', (
      tester,
    ) async {
      await pumpFrame(tester, error: 'Das hat nicht geklappt.');

      final error = tester.getRect(find.byKey(AppSheet.errorKey));
      final button = tester.getRect(find.byKey(const ValueKey('main-button')));
      expect(find.text('Das hat nicht geklappt.'), findsOneWidget);
      expect(error.bottom, lessThanOrEqualTo(button.top));
      expect(button.top - error.bottom, lessThanOrEqualTo(16));
    });

    testWidgets('S8: the error line is in the error colour', (tester) async {
      await pumpFrame(tester, error: 'Das hat nicht geklappt.');

      expect(
        textColor(tester, find.text('Das hat nicht geklappt.')),
        scheme.error,
      );
    });

    testWidgets(
      'S8: without a main button the error stands below the content',
      (tester) async {
        await pumpFrame(
          tester,
          error: 'Das hat nicht geklappt.',
          withFooter: false,
        );

        final error = tester.getRect(find.byKey(AppSheet.errorKey));
        final content = tester.getRect(find.byKey(const ValueKey('content')));
        expect(error.top, greaterThanOrEqualTo(content.bottom));
      },
    );

    testWidgets('S8: without an error no error line shows', (tester) async {
      await pumpFrame(tester);

      expect(find.byKey(AppSheet.errorKey), findsNothing);
    });
  });
}

/// A sheet whose main button always fails: the error line appears inside the
/// frame, the way every sheet shows an error that happens while it is open.
class _FailingSheet extends StatefulWidget {
  const new({required this.rowCount, required this.message});

  final int rowCount;
  final String message;

  @override
  State<_FailingSheet> createState() => _FailingSheetState();
}

class _FailingSheetState extends State<_FailingSheet> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: 'Speichern',
      error: _error,
      footer: FilledButton(
        key: const ValueKey('main-button'),
        onPressed: () => setState(() => _error = widget.message),
        child: const Text('Speichern'),
      ),
      child: Column(children: rows(widget.rowCount)),
    );
  }
}
