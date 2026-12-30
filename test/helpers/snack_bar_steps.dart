import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';

/// Draws frames until [finder] finds something, and fails after ten seconds.
///
/// A snack bar lives four seconds. On a slow emulator one frame can take that
/// long, so a test looks for it in every frame instead of after the page has
/// settled.
Future<void> pumpUntilShown(WidgetTester tester, Finder finder) async {
  final end = tester.binding.clock.fromNowBy(const Duration(seconds: 10));
  while (finder.evaluate().isEmpty &&
      tester.binding.clock.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsOneWidget);
}

/// The message of the snack bar that is there now, or null.
String? snackBarMessage(WidgetTester tester) => tester
    .widgetList<AppSnackBarCard>(find.byType(AppSnackBarCard))
    .firstOrNull
    ?.message;

/// Taps the button of the snack bar in the first frame in which it takes a
/// tap. With [after], waits for another message than that one.
Future<void> tapSnackBarAction(WidgetTester tester, {String? after}) async {
  final card = find.byWidgetPredicate(
    (widget) => widget is AppSnackBarCard && widget.message != after,
  );
  final action = find
      .descendant(of: card, matching: find.byKey(AppSnackBarCard.actionKey))
      .hitTestable();
  await pumpUntilShown(tester, action);
  await tester.tap(action);
}
