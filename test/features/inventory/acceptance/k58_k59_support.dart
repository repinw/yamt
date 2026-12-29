import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/router/fade_sheet_page.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';
import 'acceptance_harness.dart';

/// The food of K58 and K59.
const k57Name =
    'Test Eiweissbrot Proteinkorn mit Leinsamen und Sonnenblumenkernen';

/// The brand of the food of K58 and K59.
const k57Brand = 'Alnatura';

/// The three text sizes of the criteria.
const k57Scales = [1.0, 1.3, 2.0];

/// The "today" of both pages.
final k57Now = DateTime(2026, 12, 12, 12);

/// The day and meal pill; on the diary entry page the button "Verschieben".
final Finder whenPill = find.byKey(EatWhenMenu.buttonKey);

/// The day above the meal on the diary entry page.
final Finder whenText = find.byKey(EatWhenText.textKey);

/// The header with the large name.
final Finder eatHeader = find.byType(EatPageHeader);

/// The close button of the top row.
final Finder closeButton = find.byIcon(Icons.close_rounded);

class _MockUser extends Mock implements User;

/// Sets a phone-sized screen and the text size of the criteria.
void useScreen(WidgetTester tester, double scale, {double width = 360}) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The eat page "Aus Vorrat essen" of [k57Name] with a brand.
Future<void> openVorratEatPage(WidgetTester tester, double scale) async {
  useScreen(tester, scale);
  final item = pack('long-1', 500, name: k57Name).copyWith(brand: k57Brand);
  await pumpVorrat(tester, items: [item], openItemId: item.id, now: k57Now);
  await openEatPage(tester);
  expect(eatHeader, findsOneWidget, reason: 'the eat page is open');
}

/// The diary entry details page of [k57Name] eaten today at lunch.
Future<void> openDetailsPage(
  WidgetTester tester,
  double scale, {
  double width = 360,
  ThemeData? theme,
  CalorieEntry? entryOverride,
  Locale locale = const Locale('de'),
  List<Override> moreOverrides = const [],
}) async {
  useScreen(tester, scale, width: width);
  final loggedAt = DateTime(2026, 12, 12, 12);
  final entry =
      entryOverride ??
      CalorieEntry.create(
        id: 'entry-1',
        userId: 'user-1',
        name: k57Name,
        brand: k57Brand,
        mealType: MealType.lunch,
        consumedAmount: 200,
        consumedUnit: ConsumedUnit.grams,
        per100Kcal: 100,
        per100Protein: 10,
        per100Carbs: 5,
        per100Fat: 1,
        loggedAt: loggedAt,
        createdAt: loggedAt,
        updatedAt: loggedAt,
      );
  final log = FakeCalorieLogRepository(initialEntries: [entry]);
  final settings = FakeCalorieSettingsRepository();
  addTearDown(log.dispose);
  addTearDown(settings.dispose);
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const _OpenDetails()),
      GoRoute(
        path: AppRoutes.homeCaloriesEntryDetails,
        pageBuilder: (context, state) => FadeSheetPage<void>(
          key: state.pageKey,
          child: DiaryEntryDetailsPage(
            entryId: state.pathParameters['entryId']!,
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      authStateChangesProvider.overrideWith((ref) => Stream<User?>.value(user)),
      firebaseFirestoreProvider.overrideWith((ref) => null),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      clockProvider.overrideWithValue(() => k57Now),
      calorieLogRepositoryProvider.overrideWithValue(log),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      ...moreOverrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: locale,
        theme: theme,
        routerConfig: router,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await settle(tester);
  expect(eatHeader, findsOneWidget, reason: 'the details page is open');
}

class _OpenDetails extends StatefulWidget {
  const new();

  @override
  State<_OpenDetails> createState() => _OpenDetailsState();
}

class _OpenDetailsState extends State<_OpenDetails> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          context.push<void>(AppRoutes.homeCaloriesEntryDetailsPath('entry-1')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox());
}
