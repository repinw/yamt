import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_add_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_catalog.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/memory_app_preferences.dart';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

Future<ProviderContainer> _pump(WidgetTester tester) async {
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
          body: SingleChildScrollView(
            child: DiaryDashboardAddTile(tiles: diaryDashboardCatalog),
          ),
        ),
      ),
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(DiaryDashboardAddTile)),
  );
  // Keeps the layout alive between the tap and the pick.
  final keep = container.listen(
    diaryDashboardLayoutControllerProvider,
    (_, _) {},
  );
  addTearDown(keep.close);
  return container;
}

void main() {
  testWidgets('the tile is an empty frame with a "+" and a label for the '
      'screen reader', (tester) async {
    await _pump(tester);

    expect(find.byKey(DiaryTileEditKeys.plusTile), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(DiaryTileEditKeys.plusTile),
        matching: find.byIcon(Icons.add_rounded),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(_l10n.diaryDashboardAddTile), findsOneWidget);
  });

  testWidgets('a tap lists the hidden tiles; a pick shows it at the end and '
      'closes the sheet', (tester) async {
    final container = await _pump(tester);

    await tester.tap(find.byKey(DiaryTileEditKeys.plusTile));
    await tester.pumpAndSettle();

    expect(find.byKey(DiaryTileEditKeys.addSheet), findsOneWidget);
    expect(
      find.byKey(DiaryDashboardKeys.addTile(DiaryTileIds.kcal)),
      findsOneWidget,
    );
    // A shown tile is not on the list.
    expect(
      find.byKey(DiaryDashboardKeys.addTile(DiaryTileIds.budget)),
      findsNothing,
    );

    await tester.tap(find.byKey(DiaryDashboardKeys.addTile(DiaryTileIds.kcal)));
    await tester.pumpAndSettle();

    expect(find.byKey(DiaryTileEditKeys.addSheet), findsNothing);
    final layout = container.read(diaryDashboardLayoutControllerProvider);
    expect(layout.tiles.last.id, DiaryTileIds.kcal);
    expect(layout.hidden, isNot(contains(DiaryTileIds.kcal)));
  });
}
