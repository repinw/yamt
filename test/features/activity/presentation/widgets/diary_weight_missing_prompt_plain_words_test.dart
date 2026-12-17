import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/activity/application/diary_activity_weight_data_provider.dart';
import 'package:yamt/features/activity/domain/diary_activity_weight_models.dart';
import 'package:yamt/features/activity/presentation/widgets/diary_weight_missing_prompt_section.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../helpers/app_font_test_utils.dart';
import '../../../../helpers/memory_app_preferences.dart';
import '../../../../helpers/plain_words_layout.dart';

void main() {
  setUpAll(loadAppFonts);

  final day = DateTime(2026, 4, 27);

  for (final scale in plainWordsTextScales) {
    testWidgets('K52: "Jetzt eintragen" fits the weight card on a 360 dp '
        'phone at text size $scale', (tester) async {
      usePhone360(tester, scale);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
            authStateChangesProvider.overrideWith(
              (ref) => const Stream.empty(),
            ),
            diaryActivityWeightDataProvider(day).overrideWith(
              (ref) async => const DiaryActivityWeightData(
                profileWeightKg: 78.4,
                hasSelectedDayWeight: false,
                weightTrend: [],
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: DiaryWeightMissingPromptSection(day: day)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expectTextWhole(tester, find.text('Jetzt eintragen'));
    });
  }
}
