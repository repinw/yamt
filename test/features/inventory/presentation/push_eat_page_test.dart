import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
        overrides: [memory.provide],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: const [
            ...appLocalizationsDelegates,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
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
}
