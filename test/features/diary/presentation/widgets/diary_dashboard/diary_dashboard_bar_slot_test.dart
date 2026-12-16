import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_bar_slot.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/memory_app_preferences.dart';

const _homeBar = Key('home-bar');

void main() {
  testWidgets('the slot shows the home bar outside edit mode and the edit '
      'bar in it, and the home bar again after "Fertig"', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
          authStateChangesProvider.overrideWithValue(const AsyncData(null)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: DiaryDashboardBarSlot(
                child: SizedBox(key: _homeBar, height: 40),
              ),
            ),
          ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DiaryDashboardBarSlot)),
    );

    expect(find.byKey(_homeBar), findsOneWidget);
    expect(find.byKey(DiaryDashboardKeys.done), findsNothing);
    expect(find.byKey(DiaryTileEditKeys.editBar), findsNothing);

    container.read(diaryDashboardEditControllerProvider.notifier).start();
    await tester.pump();

    expect(find.byKey(_homeBar), findsNothing);
    expect(find.byKey(DiaryTileEditKeys.editBar), findsOneWidget);
    expect(find.byKey(DiaryDashboardKeys.reset), findsOneWidget);

    await tester.tap(find.byKey(DiaryDashboardKeys.done));
    await tester.pump();

    expect(container.read(diaryDashboardEditControllerProvider), isFalse);
    expect(find.byKey(_homeBar), findsOneWidget);
    expect(find.byKey(DiaryTileEditKeys.editBar), findsNothing);
  });
}
