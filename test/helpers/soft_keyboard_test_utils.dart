import 'package:flutter_test/flutter_test.dart';

/// Reports a closed soft keyboard to the app for the rest of the test, whatever
/// the real one does.
///
/// Use it in an integration test whose subject is a flow, not the keyboard.
/// On the emulator the real keyboard comes up and goes away seconds after the
/// focus changes. Every arrival or departure moves the page, so a tap whose
/// position was taken a moment before misses its widget, or lands on a
/// neighbouring row. For the inventory feature (K102, K103, K124 and K138 in
/// its CRITERIA.md) the keyboard itself is checked by widget tests that set
/// the inset themselves.
///
/// The test view reports this inset instead of the real one, so the text
/// fields keep their real connection to the input method. The bottom padding
/// is pinned too: the engine derives it as the view padding minus the inset,
/// so with a navigation bar it would change whenever the real keyboard opens
/// and move every `SafeArea`. The padding is set to the view padding, which is
/// what it is with a closed keyboard.
void pinSoftKeyboardClosed(WidgetTester tester) {
  tester.view.viewInsets = FakeViewPadding.zero;
  tester.view.padding = tester.view.viewPadding;
  addTearDown(tester.view.resetViewInsets);
  addTearDown(tester.view.resetPadding);
}

/// `testWidgets` for a flow test: runs [callback] with
/// [pinSoftKeyboardClosed] already set.
void testWidgetsKeyboardClosed(
  String description,
  WidgetTesterCallback callback,
) {
  testWidgets(description, (tester) async {
    pinSoftKeyboardClosed(tester);
    await callback(tester);
  });
}

/// Waits until the soft keyboard that `enterText` opened is gone again.
///
/// The emulator keyboard can show up seconds after the key or the tap that
/// closes it, so this waits up to [showTimeout] for it to open and then for
/// it to close, at most [timeout] in all. Both are measured on the clock,
/// because each pump on the emulator also waits for a frame. Without a
/// keyboard, as on flutter-tester or on an emulator whose keyboard never
/// comes up, it returns after [showTimeout].
Future<void> waitForKeyboardClosed(
  WidgetTester tester, {
  Duration showTimeout = const Duration(seconds: 8),
  Duration timeout = const Duration(seconds: 20),
}) async {
  const step = Duration(milliseconds: 100);
  final clock = tester.binding.clock;
  final showEnd = clock.fromNowBy(showTimeout);
  final end = clock.fromNowBy(timeout);
  var seenOpen = false;
  while (clock.now().isBefore(end)) {
    if (tester.view.viewInsets.bottom > 0) {
      seenOpen = true;
    } else if (seenOpen || clock.now().isAfter(showEnd)) {
      break;
    }
    await tester.pump(step);
  }
  expect(
    tester.view.viewInsets.bottom,
    0,
    reason: 'The keyboard is still open after $timeout.',
  );
}
