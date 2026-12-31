import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_quick_entry_label.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/diary_quick_entry_test_support.dart';

// Source: K39 in lib/features/inventory/CRITERIA.md (#942), for
// the quick entry page of the diary. Today is Wednesday 2026-12-09, 12:30.
void main() {
  const arrow = Key('eat_page_plan_days_button');
  const planButton = Key('eat_page_plan_button');
  late FakeCalorieLogRepository calorieLog;
  late FakePlannedEntryRepository plans;

  setUp(() {
    calorieLog = FakeCalorieLogRepository();
    plans = FakePlannedEntryRepository();
  });
  tearDown(() => calorieLog.dispose());

  Future<void> openPage(WidgetTester tester, {DateTime? loggedAt}) async {
    final now = DateTime(2026, 12, 9, 12, 30);
    await tester.pumpWidget(
      ProviderScope(
        overrides: quickEntryOverrides(
          calorieLog,
          plans: plans,
          clock: () => now,
        ),
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open'),
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DiaryQuickEntryPage(
                      initialLoggedAt: loggedAt ?? now,
                      initialMealType: MealType.lunch,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('K39: a later day at the top: no "Planen" part, no arrow', (
    tester,
  ) async {
    await openPage(tester, loggedAt: DateTime(2026, 12, 11, 12, 30));

    expect(find.byKey(planButton), findsNothing);
    expect(find.byKey(arrow), findsNothing);
    // GP3 in lib/features/diary/CRITERIA.md: not eaten yet.
    expect(find.text('Geplant'), findsOneWidget);
    expect(find.text('Gegessen'), findsNothing);
  });

  testWidgets('GP19: the page opens with the keyboard on the calories', (
    tester,
  ) async {
    await openPage(tester);
    final field = tester.widget<TextField>(
      find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
    );
    expect(field.focusNode!.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(
      tester
          .widget<TextField>(find.byKey(DiaryQuickEntryPage.nameKey))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('GP3: today the values stand under "Gegessen"', (tester) async {
    await openPage(tester);
    expect(find.text('Gegessen'), findsOneWidget);
    expect(find.text('Geplant'), findsNothing);
  });

  /// Opens a small phone with text size [scale].
  void useSmallPhone(WidgetTester tester, double scale) {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Gives the keyboard its room and expects [field] and the button above it.
  Future<void> expectAboveKeyboard(WidgetTester tester, Finder field) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final button = tester.getRect(find.byKey(DiaryQuickEntryPage.confirmKey));
    expect(button.bottom, lessThanOrEqualTo(480));
    expect(tester.getRect(field).bottom, lessThanOrEqualTo(button.top));
    expect(tester.getRect(field).top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'inventory K44: the open keyboard covers neither the button nor the '
      'field (text size $scale)',
      (tester) async {
        useSmallPhone(tester, scale);
        await openPage(tester, loggedAt: DateTime(2026, 12, 11, 12, 30));
        final field = find.byKey(
          DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.protein),
        );
        await tester.showKeyboard(field);
        await expectAboveKeyboard(tester, field);
      },
    );

    testWidgets(
      'GP19: today the keyboard that opens by itself covers neither the '
      'button nor the calories (text size $scale)',
      (tester) async {
        useSmallPhone(tester, scale);
        await openPage(tester);
        await expectAboveKeyboard(
          tester,
          find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
        );
      },
    );
  }
}
