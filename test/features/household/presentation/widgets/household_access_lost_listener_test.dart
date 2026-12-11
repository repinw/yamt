import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_access_lost_notice.dart';
import 'package:yamt/features/household/presentation/widgets/household_access_lost_listener.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  const title = 'Nicht mehr im Haushalt';
  const body =
      'Du hast keinen Zugang mehr zum geteilten Haushalt. '
      'Wir zeigen dir wieder deinen eigenen Haushalt.';

  Future<ProviderContainer> pump(WidgetTester tester) async {
    final key = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: key,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Start')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateChangesProvider.overrideWith((ref) => const Stream.empty()),
          appRouterProvider.overrideWithValue(router),
          navigatorKeyProvider.overrideWithValue(key),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => HouseholdAccessLostListener(
            child: child ?? const SizedBox.shrink(),
          ),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(HouseholdAccessLostListener)),
    );
  }

  testWidgets('it stays passive without a notice', (tester) async {
    await pump(tester);

    expect(find.text('Start'), findsOneWidget);
    expect(find.text(title), findsNothing);
  });

  testWidgets('a notice opens the dialog once with its texts', (tester) async {
    final container = await pump(tester);

    container
        .read(householdAccessLostNoticeProvider.notifier)
        .raiseUnlessLeft('shared');
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
    expect(find.text(body), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('OK closes the dialog and acknowledges the notice', (
    tester,
  ) async {
    final container = await pump(tester);
    container
        .read(householdAccessLostNoticeProvider.notifier)
        .raiseUnlessLeft('shared');
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsNothing);
    expect(container.read(householdAccessLostNoticeProvider).raised, isFalse);
  });

  testWidgets('a second loss after the first is acknowledged shows again', (
    tester,
  ) async {
    final container = await pump(tester);
    final notice = container.read(householdAccessLostNoticeProvider.notifier)
      ..raiseUnlessLeft('shared');
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    notice.raiseUnlessLeft('shared');
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
  });

  testWidgets('changing only the leave marker while raised keeps one dialog', (
    tester,
  ) async {
    final container = await pump(tester);
    final notice = container.read(householdAccessLostNoticeProvider.notifier)
      ..raiseUnlessLeft('shared');
    await tester.pumpAndSettle();

    notice.markLeaving('other');
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('a notice that is already raised at the first build shows the '
      'dialog once', (tester) async {
    final key = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: key,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Start')),
        ),
      ],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        authStateChangesProvider.overrideWith((ref) => const Stream.empty()),
        appRouterProvider.overrideWithValue(router),
        navigatorKeyProvider.overrideWithValue(key),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(householdAccessLostNoticeProvider.notifier)
        .raiseUnlessLeft('shared');
    expect(container.read(householdAccessLostNoticeProvider).raised, isTrue);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => HouseholdAccessLostListener(
            child: child ?? const SizedBox.shrink(),
          ),
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(title), findsOneWidget);
    expect(find.text(body), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  group('while the router has no navigator context yet', () {
    // The listener sits above the navigator, so the first frame has none:
    // the app root builds the router's navigator one frame later.
    Future<ProviderContainer> pumpWithLateNavigator(
      WidgetTester tester,
      ValueNotifier<bool> navigatorBuilt,
    ) async {
      final key = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: key,
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(body: Text('Start')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateChangesProvider.overrideWith(
              (ref) => const Stream.empty(),
            ),
            appRouterProvider.overrideWithValue(router),
            navigatorKeyProvider.overrideWithValue(key),
          ],
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: HouseholdAccessLostListener(
              child: ValueListenableBuilder<bool>(
                valueListenable: navigatorBuilt,
                builder: (context, built, _) => built
                    ? Router<Object>.withConfig(config: router)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      return ProviderScope.containerOf(
        tester.element(find.byType(HouseholdAccessLostListener)),
      );
    }

    testWidgets('K16: a notice raised before the navigator exists shows '
        'exactly one dialog once it exists', (tester) async {
      final navigatorBuilt = ValueNotifier<bool>(false);
      addTearDown(navigatorBuilt.dispose);
      final container = await pumpWithLateNavigator(tester, navigatorBuilt);

      container
          .read(householdAccessLostNoticeProvider.notifier)
          .raiseUnlessLeft('shared');
      await tester.pump();
      expect(find.byType(AlertDialog), findsNothing);

      navigatorBuilt.value = true;
      await tester.pumpAndSettle();

      expect(find.text(title), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('K16: two raises before the navigator exists show one '
        'dialog', (tester) async {
      final navigatorBuilt = ValueNotifier<bool>(false);
      addTearDown(navigatorBuilt.dispose);
      final container = await pumpWithLateNavigator(tester, navigatorBuilt);
      final notice = container.read(householdAccessLostNoticeProvider.notifier)
        ..raiseUnlessLeft('shared');
      await tester.pump();
      notice
        ..acknowledge()
        ..raiseUnlessLeft('shared');
      await tester.pump();

      navigatorBuilt.value = true;
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });
}
