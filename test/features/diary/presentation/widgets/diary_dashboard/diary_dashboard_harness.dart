// Shared drive for the widget tests of the diary dashboard with stacks: plain
// tiles that can have "nothing to show", a saved layout, a signed-in or
// signed-out user and a text scale.
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/memory_app_preferences.dart';

class _MockUser extends Mock implements User;

/// Preferences that refuse every write, so a save fails.
class _RefusingPreferences extends MemoryAppPreferences {
  new({super.initialStrings});

  @override
  Future<bool> setString(String key, String value) async => false;
}

/// The German texts of the dashboard.
final AppLocalizations l10n = lookupAppLocalizations(const Locale('de'));

/// The ids of the tiles that have something to show; the others have
/// nothing. Set before [pumpDashboard].
Set<String>? tilesWithContent;

/// The text of tile [id] in the plain tiles of this harness.
String nameOf(String id) => 'Kachel $id';

/// The body text of tile [id].
String bodyOf(String id) => 'Inhalt $id';

final List<DiaryDashboardTile> _tiles = [
  for (final spec in diaryDashboardTileSpecs)
    DiaryDashboardTile(
      spec: spec,
      icon: Icons.circle,
      label: (_) => nameOf(spec.id),
      modes: [
        for (final mode in spec.modes)
          DiaryTileMode(id: mode, icon: Icons.circle, label: (_) => mode),
      ],
      available: (_, _) => tilesWithContent?.contains(spec.id) ?? true,
      builder: (args) => Text(
        '${bodyOf(spec.id)} ${args.mode} ${args.size.name}',
        maxLines: 1,
      ),
    ),
];

/// Where the tiles stand: a host with its stacked tiles, in the 2x1 size
/// that all offer.
DiaryTilePlacement stackOf(String host, List<String> stacked) =>
    DiaryTilePlacement(
      id: host,
      size: DiaryTileSize.s2x1,
      mode: diaryDashboardTileSpecs.firstWhere((s) => s.id == host).defaultMode,
    ).withStack({
      for (final id in stacked)
        id: diaryDashboardTileSpecs.firstWhere((s) => s.id == id).defaultMode,
    });

/// A layout of [tiles]; every other tile is hidden.
DiaryDashboardLayout layoutOf(List<DiaryTilePlacement> tiles) {
  final shown = {for (final t in tiles) ...t.tileIds};
  return DiaryDashboardLayout(
    tiles: tiles,
    hidden: [
      for (final spec in diaryDashboardTileSpecs)
        if (!shown.contains(spec.id)) spec.id,
    ],
  );
}

/// The saved form of [layout].
String layoutJson(DiaryDashboardLayout layout) => jsonEncode(layout.toJson());

const _prefsKey = 'diary_dashboard_layout_v1:anna';

/// Pumps the dashboard with the [layout] saved before it opens.
Future<ProviderContainer> pumpDashboard(
  WidgetTester tester,
  DiaryDashboardLayout layout, {
  bool signedIn = true,
  bool saveFails = false,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(() => tilesWithContent = null);
  final user = _MockUser();
  when(() => user.uid).thenReturn('anna');
  final initial = {_prefsKey: jsonEncode(layout.toJson())};
  final AppPreferences preferences = saveFails
      ? _RefusingPreferences(initialStrings: initial)
      : MemoryAppPreferences(initialStrings: initial);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        authStateChangesProvider.overrideWithValue(
          AsyncData(signedIn ? user : null),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DiaryDashboard(day: DateTime(2026, 10, 31), tiles: _tiles),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DiaryDashboard)));
}

/// The slot of tile [id].
Finder slotOf(String id) => find.byKey(DiaryDashboardKeys.tile(id));

/// Finds [text] inside the slot of [id].
Finder inSlot(String id, String text) =>
    find.descendant(of: slotOf(id), matching: find.text(text));

/// Holds tile [id] until edit mode starts and its menu opens.
Future<void> holdTile(WidgetTester tester, String id) async {
  await tester.longPress(slotOf(id));
  await tester.pumpAndSettle();
}

/// Taps a word of the open tile menu.
Future<void> tapInMenu(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}
