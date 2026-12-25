import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../acceptance/eat_dock_harness.dart';

// pushEatPage reads what is known of the food before the page opens (K122).
// A second tap while it reads opens no second page.

void main() {
  testWidgets('a double tap opens one eat page, and one back leaves it', (
    tester,
  ) async {
    final memory = EatMemory()..readDelay = const Duration(milliseconds: 200);
    final item = stockFood('Skyr Natur', id: 'skyr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...memory.provide],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            ...appLocalizationsDelegates,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  key: const Key('open'),
                  onPressed: () => pushEatPage<void>(
                    context,
                    item,
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(body: Text('eat page')),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open')));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const Key('open')), warnIfMissed: false);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pumpAndSettle();

    expect(find.text('eat page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('eat page'), findsNothing);
    expect(find.byKey(const Key('open')), findsOneWidget);
  });

  testWidgets('the caller leaves with the system back while the food is read: '
      'no eat page opens afterwards and the call returns null', (
    tester,
  ) async {
    final memory = EatMemory()..readDelay = const Duration(milliseconds: 200);
    final item = stockFood('Skyr Natur', id: 'skyr');
    Object? result = 'never';
    var done = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...memory.provide],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            ...appLocalizationsDelegates,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (home) => Scaffold(
              body: FilledButton(
                key: const Key('home_open'),
                onPressed: () => Navigator.of(home).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => Builder(
                      builder: (caller) => Scaffold(
                        body: Column(
                          children: [
                            const Text('caller page'),
                            FilledButton(
                              key: const Key('open'),
                              onPressed: () =>
                                  pushEatPage<Object?>(
                                    caller,
                                    item,
                                    MaterialPageRoute<Object?>(
                                      builder: (_) => const Scaffold(
                                        body: Text('eat page'),
                                      ),
                                    ),
                                  ).then((value) {
                                    result = value;
                                    done = true;
                                  }),
                              child: const Text('open'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                child: const Text('home'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('home_open')));
    await tester.pumpAndSettle();
    expect(find.text('caller page'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open')));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('caller page'), findsNothing, reason: 'the caller left');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pumpAndSettle();

    expect(find.text('eat page'), findsNothing, reason: 'no page opens');
    expect(find.byKey(const Key('home_open')), findsOneWidget);
    expect(done, isTrue, reason: 'the call ends');
    expect(result, isNull);
  });
}
