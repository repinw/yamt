import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/presentation/widgets/'
    'calorie_goal_start_dialog.dart';
import 'package:yamt/features/calories/presentation/widgets/calories_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

Widget _buildHarness({
  required SaveCalorieGoalStart onSaveGoalStart,
  String locale = 'en',
}) {
  return MaterialApp(
    locale: Locale(locale),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) {
          return Center(
            child: FilledButton(
              onPressed: () {
                unawaited(
                  showCalorieGoalStartDialog(
                    context: context,
                    initialGoalStartDate: DateTime(2026, 4, 10, 16, 30),
                    onSaveGoalStart: onSaveGoalStart,
                  ),
                );
              },
              child: const Text('Open'),
            ),
          );
        },
      ),
    ),
  );
}

void main() {
  for (final (locale, message) in [
    ('de', 'Das Datum konnte nicht geändert werden.'),
    ('en', 'Could not change the date.'),
  ]) {
    testWidgets('E10 (settings), $locale: a failed save says so', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHarness(locale: locale, onSaveGoalStart: (_) async => false),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(CalorieGoalStartDialogKeys.saveButton));
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('change date picker keeps future official starts selectable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: FilledButton(
                  onPressed: () {
                    unawaited(
                      showCalorieGoalStartDialog(
                        context: context,
                        initialGoalStartDate: addLocalDays(DateTime.now(), 2),
                        onSaveGoalStart: (_) async => true,
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(CalorieGoalStartDialogKeys.changeDateButton));
    await tester.pumpAndSettle();

    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.lastDate.isAfter(addLocalDays(DateTime.now(), 2)), isTrue);
  });
}
