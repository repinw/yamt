import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/router/hero_sheet_page.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_entry_details_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';

class _MockUser extends Mock implements User;

class _Open extends StatefulWidget {
  const new();

  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          context.push<void>(AppRoutes.homeCaloriesEntryDetailsPath('e1')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  testWidgets('L15: the detail view of an entry keeps the decimal', (
    tester,
  ) async {
    final entry = CalorieEntry.create(
      id: 'e1',
      userId: 'user-1',
      name: 'Lachs-Fenchel-Kartoffel-Eintopf',
      mealType: MealType.lunch,
      consumedAmount: 100,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 600,
      per100Protein: 33.6,
      per100Carbs: 42.6,
      per100Fat: 31.7,
      loggedAt: DateTime(2026, 2, 25, 12),
      createdAt: DateTime(2026, 2, 25, 12),
      updatedAt: DateTime(2026, 2, 25, 12),
    );
    final log = FakeCalorieLogRepository(initialEntries: [entry]);
    final settings = FakeCalorieSettingsRepository();
    addTearDown(log.dispose);
    addTearDown(settings.dispose);
    final user = _MockUser();
    when(() => user.uid).thenReturn('user-1');
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const _Open()),
        GoRoute(
          path: AppRoutes.homeCaloriesEntryDetails,
          pageBuilder: (context, state) => HeroSheetPage<void>(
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
        authStateChangesProvider.overrideWith(
          (ref) => Stream<User?>.value(user),
        ),
        firebaseFirestoreProvider.overrideWith((ref) => null),
        userProfileProvider.overrideWith((ref) => Stream.value(null)),
        clockProvider.overrideWithValue(() => DateTime(2026, 2, 25, 13)),
        calorieLogRepositoryProvider.overrideWithValue(log),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('de'),
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DiaryEntryDetailsPage), findsOneWidget);
    final texts = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        text.data ?? text.textSpan?.toPlainText() ?? '',
    ].join(' | ');
    expect(texts, contains('33,6'));
    expect(texts, contains('42,6'));
    expect(texts, contains('31,7'));
  });
}
