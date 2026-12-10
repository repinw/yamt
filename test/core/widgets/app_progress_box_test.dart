import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_progress_box.dart';

import 'acceptance/acceptance_harness.dart';

Future<void> _open<T>(
  WidgetTester tester,
  Outcome<T> outcome,
  Future<T> work,
) async {
  setScreen(tester);
  await pumpOpener(
    tester,
    onOpen: (context) => outcome.track(
      showAppProgressBox<T>(context, label: 'Wir lesen das Rezept', work: work),
    ),
  );
  await tapOpen(tester);
}

void main() {
  testWidgets('cancel, then the work completes while the box animates out', (
    tester,
  ) async {
    final completer = Completer<String>();
    final outcome = Outcome<String>();
    await _open(tester, outcome, completer.future);

    await tester.tap(find.byKey(AppProgressBox.cancelKey));
    await tester.pump();
    completer.complete('fertig');
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(outcome.done, isTrue);
    expect(outcome.value, isNull);
    expect(find.byType(AppProgressBox<String>), findsNothing);
    expect(find.byKey(openKey), findsOneWidget);
  });

  testWidgets('a work that throws closes the box and rethrows to the caller', (
    tester,
  ) async {
    final completer = Completer<String>();
    Object? seen;
    var value = 'unset';
    setScreen(tester);
    await pumpOpener(
      tester,
      onOpen: (context) => unawaited(
        showAppProgressBox<String>(
          context,
          label: 'Wir lesen das Rezept',
          work: completer.future,
        ).then((v) => value = 'value: $v', onError: (Object e) => seen = e),
      ),
    );
    await tapOpen(tester);

    final error = StateError('boom');
    completer.completeError(error);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(seen, same(error));
    expect(value, 'unset');
    expect(find.byType(AppProgressBox<String>), findsNothing);
  });

  testWidgets('back cancels once and closes the box', (tester) async {
    final completer = Completer<String>();
    final outcome = Outcome<String>();
    await _open(tester, outcome, completer.future);

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(outcome.done, isTrue);
    expect(outcome.value, isNull);
    expect(find.byType(AppProgressBox<String>), findsNothing);

    completer.complete('spät');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the box returns the value of the work', (tester) async {
    final completer = Completer<int>();
    final outcome = Outcome<int>();
    await _open(tester, outcome, completer.future);

    completer.complete(42);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(outcome.value, 42);
  });
}
