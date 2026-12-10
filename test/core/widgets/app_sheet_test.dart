import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';

import 'acceptance/acceptance_harness.dart';

void main() {
  testWidgets('keyboard open: tall sheet below status bar, footer above keys', (
    tester,
  ) async {
    setScreen(tester, top: 40, keyboard: 300);
    await pumpOpener(
      tester,
      onOpen: (context) => showAppSheet<void>(
        context,
        builder: (_) => AppSheet(
          title: 'Hoch',
          child: Column(children: rows(40)),
        ),
      ),
    );
    await tester.tap(find.byKey(openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);

    final sheet = tester.getRect(find.byType(AppSheet));
    expect(sheet.top, greaterThanOrEqualTo(40));
    expect(sheet.bottom, lessThanOrEqualTo(800 - 300));
  });

  testWidgets('keyboard open: the footer stays above the keyboard', (
    tester,
  ) async {
    setScreen(tester, top: 40, keyboard: 300);
    const footerKey = Key('footer');
    await pumpGermanApp(
      tester,
      Builder(
        builder: (context) => Scaffold(
          resizeToAvoidBottomInset: false,
          body: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: AppSheet(
                title: 'Hoch',
                footer: const SizedBox(key: footerKey, height: 48),
                child: Column(children: rows(40)),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final footer = tester.getRect(find.byKey(footerKey));
    expect(footer.bottom, lessThanOrEqualTo(800 - 300));
    expect(tester.getRect(find.byType(AppSheet)).top, greaterThanOrEqualTo(40));
  });

  testWidgets('text scale 2.0 does not overflow the header row', (
    tester,
  ) async {
    setScreen(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpOpener(
      tester,
      onOpen: (context) => showAppSheet<void>(
        context,
        builder: (_) => const AppSheet(
          title: 'Ein ziemlich langer Titel für das Blatt',
          child: Text('Inhalt'),
        ),
      ),
    );
    await tester.tap(find.byKey(openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.byKey(AppSheet.closeKey), findsOneWidget);
  });

  testWidgets('a very short window with the keyboard open throws nothing', (
    tester,
  ) async {
    setScreen(tester, size: const Size(320, 240), keyboard: 150);
    await pumpOpener(
      tester,
      onOpen: (context) => showAppSheet<void>(
        context,
        builder: (_) => AppSheet(
          title: 'Hoch',
          footer: FilledButton(onPressed: () {}, child: const Text('Los')),
          child: Column(children: rows(40)),
        ),
      ),
    );
    await tester.tap(find.byKey(openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'compact: a window below the frame height scrolls the whole sheet',
    (tester) async {
      setScreen(tester, size: const Size(320, 240), keyboard: 150);
      await pumpOpener(
        tester,
        onOpen: (context) => showAppSheet<void>(
          context,
          builder: (_) => AppSheet(
            title: 'Hoch',
            footer: FilledButton(onPressed: () {}, child: const Text('Los')),
            child: Column(children: rows(40)),
          ),
        ),
      );
      await tester.tap(find.byKey(openKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(tester.takeException(), isNull);
      final sheet = tester.getRect(find.byType(AppSheet));
      expect(sheet.height, lessThan(AppSheetTokens.frameHeight));
      // The scroll view holds the title as well: the whole sheet scrolls.
      final scroll = find.byKey(AppSheet.scrollKey);
      expect(
        find.descendant(of: scroll, matching: find.text('Hoch')),
        findsOneWidget,
      );
      await tester.dragUntilVisible(
        find.text('Los'),
        scroll,
        const Offset(0, -100),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Los'), findsOneWidget);
    },
  );

  testWidgets('the error shows above the footer', (tester) async {
    setScreen(tester);
    await pumpGermanApp(
      tester,
      const Scaffold(
        body: AppSheet(
          title: 'T',
          error: 'Das hat nicht geklappt.',
          footer: SizedBox(key: Key('footer'), height: 48),
          child: Text('Inhalt'),
        ),
      ),
    );

    final error = tester.getRect(find.byKey(AppSheet.errorKey));
    final footer = tester.getRect(find.byKey(const Key('footer')));
    expect(find.text('Das hat nicht geklappt.'), findsOneWidget);
    expect(error.bottom, lessThanOrEqualTo(footer.top));
  });
}
