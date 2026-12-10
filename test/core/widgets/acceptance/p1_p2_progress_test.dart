import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_progress_box.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';

import 'acceptance_harness.dart';

bool _isScrim(Widget w) =>
    w is ModalBarrier && w.color != null && w.color!.a > 0;

void main() {
  group('P1', () {
    Widget button({required bool busy, required VoidCallback? onPressed}) =>
        AppProgressButton(
          onPressed: onPressed,
          busy: busy,
          child: const Text('Rezept lesen'),
        );

    testWidgets('P1: a busy button shows a spinner before its label', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(
        tester,
        Scaffold(
          body: Center(child: button(busy: true, onPressed: () {})),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final spinner = find.descendant(
        of: find.byType(AppProgressButton),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(spinner, findsOneWidget);
      expect(find.text('Rezept lesen'), findsOneWidget);
      expect(
        tester.getRect(spinner).right,
        lessThanOrEqualTo(tester.getRect(find.text('Rezept lesen')).left + 1),
      );
    });

    testWidgets('P1: a busy button ignores taps', (tester) async {
      setScreen(tester);
      var taps = 0;
      await pumpGermanApp(
        tester,
        Scaffold(
          body: Center(child: button(busy: true, onPressed: () => taps++)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byType(AppProgressButton), warnIfMissed: false);
      await tester.pump();

      expect(taps, 0);
    });

    testWidgets('P1: an idle button shows no spinner and takes taps', (
      tester,
    ) async {
      setScreen(tester);
      var taps = 0;
      await pumpGermanApp(
        tester,
        Scaffold(
          body: Center(child: button(busy: false, onPressed: () => taps++)),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.byType(AppProgressButton));
      expect(taps, 1);
    });

    testWidgets('P1: the page stays readable, no scrim and no dialog', (
      tester,
    ) async {
      setScreen(tester);
      await pumpGermanApp(
        tester,
        Scaffold(
          body: Column(
            children: [
              const Text('Seite bleibt lesbar'),
              AppProgressButton(
                onPressed: () {},
                busy: true,
                child: const Text('Rezept lesen'),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(Dialog), findsNothing);
      expect(find.byWidgetPredicate(_isScrim), findsNothing);
      expect(find.text('Seite bleibt lesbar'), findsOneWidget);
    });
  });

  group('P2', () {
    late Outcome<String> outcome;
    late Completer<String> work;

    Future<void> open(WidgetTester tester) async {
      setScreen(tester);
      outcome = Outcome<String>();
      work = Completer<String>();
      await pumpOpener(
        tester,
        onOpen: (context) => outcome.track(
          showAppProgressBox<String>(
            context,
            label: 'Wir lesen das Rezept',
            work: work.future,
          ),
        ),
      );
      await tester.tap(find.byKey(openKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
      'P2: a small box in the middle shows spinner, line, Abbrechen',
      (tester) async {
        await open(tester);

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Wir lesen das Rezept'), findsOneWidget);
        expect(
          find.ancestor(
            of: find.text('Abbrechen'),
            matching: find.byType(TextButton),
          ),
          findsOneWidget,
        );
        expect(find.byKey(AppProgressBox.cancelKey), findsOneWidget);
        expect(find.byWidgetPredicate(_isScrim), findsWidgets);
        final box = tester
            .getRect(find.byType(CircularProgressIndicator))
            .expandToInclude(tester.getRect(find.text('Wir lesen das Rezept')))
            .expandToInclude(
              tester.getRect(find.byKey(AppProgressBox.cancelKey)),
            );
        expect((box.center - const Offset(200, 400)).distance, lessThan(80));
        expect(box.width, lessThan(360));
      },
    );

    testWidgets('P2: "Abbrechen" closes the box and returns null', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.byKey(AppProgressBox.cancelKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Wir lesen das Rezept'), findsNothing);
      expect(outcome.done, isTrue);
      expect(outcome.value, isNull);
    });

    testWidgets('P2: tapping the scrim does nothing', (tester) async {
      await open(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Wir lesen das Rezept'), findsOneWidget);
      expect(outcome.done, isFalse);
    });

    testWidgets('P2: system back acts like "Abbrechen"', (tester) async {
      await open(tester);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Wir lesen das Rezept'), findsNothing);
      expect(outcome.done, isTrue);
      expect(outcome.value, isNull);
    });

    testWidgets('P2: when the work ends the box closes by itself', (
      tester,
    ) async {
      await open(tester);

      work.complete('Gulasch');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Wir lesen das Rezept'), findsNothing);
      expect(outcome.value, 'Gulasch');
    });

    // A box whose result and error are both observed, for a failing work.
    Future<({List<String> events, List<Object> errors})> openObserved(
      WidgetTester tester,
    ) async {
      setScreen(tester);
      work = Completer<String>();
      final events = <String>[];
      final errors = <Object>[];
      await pumpOpener(
        tester,
        onOpen: (context) => unawaited(
          showAppProgressBox<String>(
            context,
            label: 'Wir lesen das Rezept',
            work: work.future,
          ).then((v) => events.add('value: $v'), onError: errors.add),
        ),
      );
      await tester.tap(find.byKey(openKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      return (events: events, errors: errors);
    }

    testWidgets('P2: a failing work closes the box; the caller gets the same '
        'error, not null', (tester) async {
      final seen = await openObserved(tester);

      final error = StateError('Seite kaputt');
      work.completeError(error);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Wir lesen das Rezept'), findsNothing);
      expect(seen.errors, [same(error)]);
      expect(seen.events, isEmpty);
      expect(find.byKey(openKey), findsOneWidget);
    });

    testWidgets('P2: the work ends after "Abbrechen": nothing more happens', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byKey(AppProgressBox.cancelKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      work.complete('zu spät');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(outcome.value, isNull);
      // The page below is still the only route.
      expect(find.byKey(openKey), findsOneWidget);
    });

    testWidgets('P2: the work fails after "Abbrechen": no unhandled error', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.byKey(AppProgressBox.cancelKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      work.completeError(StateError('zu spät kaputt'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(outcome.value, isNull);
      expect(find.byKey(openKey), findsOneWidget);
    });

    testWidgets('P2: a route above the box stays when the work ends', (
      tester,
    ) async {
      await open(tester);
      Navigator.of(
        tester.element(find.byKey(openKey)),
        rootNavigator: true,
      ).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Oben')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Oben'), findsOneWidget);

      work.complete('fertig');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Oben'), findsOneWidget);
      expect(outcome.value, 'fertig');
      // Going back lands on the page, the box is gone.
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('Oben'), findsNothing);
      expect(find.text('Wir lesen das Rezept'), findsNothing);
      expect(find.byKey(openKey), findsOneWidget);
    });
  });
}
