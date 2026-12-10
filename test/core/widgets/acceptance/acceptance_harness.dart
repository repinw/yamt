import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The phone screen of the acceptance tests, one logical pixel per pixel.
const phoneSize = Size(400, 800);

/// Key of the button that runs the `onOpen` callback of [pumpOpener].
const openKey = Key('acceptance_open');

/// Key of the bottom bar of [pumpOpener] with `withBottomBar`.
const bottomBarKey = Key('acceptance_bottom_bar');

/// How often the bottom bar was tapped since the last [pumpOpener].
int bottomBarTaps = 0;

/// The way out of a sheet, one per row of criterion S2.
enum WayOut { closeButton, scrim, back, dragHandle }

/// Collects what a `show...` future returns.
class Outcome<T> {
  bool done = false;
  T? value;

  /// Starts to listen to [result].
  void track(Future<T?> result) {
    unawaited(
      result.then((v) {
        done = true;
        value = v;
      }),
    );
  }
}

/// Sets the screen size and the safe areas for this test.
void setScreen(
  WidgetTester tester, {
  Size size = phoneSize,
  double top = 0,
  double bottom = 0,
  double keyboard = 0,
}) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = FakeViewPadding(top: top, bottom: bottom)
    ..viewPadding = FakeViewPadding(top: top, bottom: bottom)
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

/// Pumps [home] in the German light theme with real navigation.
Future<void> pumpGermanApp(
  WidgetTester tester,
  Widget home, {
  List<Override> overrides = const [],
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: home,
      ),
    ),
  );
}

/// Pumps a page with one button that calls [onOpen]. With [withBottomBar] the
/// button lives in a nested navigator above a bottom bar, like a tab page.
Future<void> pumpOpener(
  WidgetTester tester, {
  required void Function(BuildContext context) onOpen,
  bool withBottomBar = false,
  List<Override> overrides = const [],
}) {
  bottomBarTaps = 0;
  final opener = Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: ElevatedButton(
          key: openKey,
          onPressed: () => onOpen(context),
          child: const Text('Öffnen'),
        ),
      ),
    ),
  );
  if (!withBottomBar) {
    return pumpGermanApp(tester, opener, overrides: overrides);
  }
  return pumpGermanApp(
    tester,
    Scaffold(
      body: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => opener),
      ),
      bottomNavigationBar: GestureDetector(
        key: bottomBarKey,
        behavior: HitTestBehavior.opaque,
        onTap: () => bottomBarTaps++,
        child: const SizedBox(height: 80, child: Center(child: Text('Leiste'))),
      ),
    ),
    overrides: overrides,
  );
}

/// Taps the open button and lets the opening animation finish.
Future<void> tapOpen(WidgetTester tester) async {
  await tester.tap(find.byKey(openKey));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Leaves a sheet by [way]. [closeKey] and [handleKey] come from the block.
Future<void> leaveBy(
  WidgetTester tester,
  WayOut way, {
  required Key closeKey,
  required Key handleKey,
}) async {
  switch (way) {
    case WayOut.closeButton:
      await tester.tap(find.byKey(closeKey));
    case WayOut.scrim:
      await tester.tapAt(const Offset(200, 20));
    case WayOut.back:
      await tester.binding.handlePopRoute();
    case WayOut.dragHandle:
      await tester.fling(find.byKey(handleKey), const Offset(0, 500), 2000);
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// The colour a text finder is painted in.
Color? textColor(WidgetTester tester, Finder text) {
  final paragraph = find.descendant(
    of: text,
    matching: find.byType(RichText),
    matchRoot: true,
  );
  return tester
      .renderObject<RenderParagraph>(paragraph.first)
      .text
      .style
      ?.color;
}

/// The font weight a text finder is painted in.
FontWeight? textWeight(WidgetTester tester, Finder text) {
  final paragraph = find.descendant(
    of: text,
    matching: find.byType(RichText),
    matchRoot: true,
  );
  return tester
      .renderObject<RenderParagraph>(paragraph.first)
      .text
      .style
      ?.fontWeight;
}

/// The theme colours of the test app.
ColorScheme get scheme => AppTheme.light().colorScheme;

/// The rows `row-0` ... `row-<count - 1>`, each 56 high.
List<Widget> rows(int count, {void Function(int index)? onTap}) => [
  for (var i = 0; i < count; i++)
    GestureDetector(
      key: ValueKey('row-$i'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null ? null : () => onTap(i),
      child: SizedBox(
        height: 56,
        child: Align(alignment: Alignment.centerLeft, child: Text('Zeile $i')),
      ),
    ),
];

/// The small control that a screen reader announces as "Schließen". The
/// full-screen scrim carries the same label, so it is left out by its size.
Finder closeButtonBySemantics(WidgetTester tester) {
  final matches = find.bySemanticsLabel('Schließen').evaluate().where((e) {
    final box = e.renderObject;
    return box is RenderBox &&
        box.size.width <= 100 &&
        box.size.height <= 100 &&
        box.localToGlobal(box.size.center(Offset.zero)).dx > 300;
  }).toSet();
  return find.byElementPredicate(matches.contains);
}
