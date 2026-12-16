import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_edit_controller.dart';
import 'package:yamt/features/diary/presentation/controllers/diary_dashboard_layout_controller.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/memory_app_preferences.dart';

class _MockUser extends Mock implements User;

String _label(AppLocalizations l10n) => 'Tile';

Widget _build(DiaryTileArgs args) {
  final text = Text('${args.mode} ${args.size.name}', maxLines: 1);
  return args.size.isWide ? SizedBox(height: 120, child: text) : text;
}

/// A plain tile for each real spec, so the grid runs without tile data.
final List<DiaryDashboardTile> _tiles = [
  for (final spec in diaryDashboardTileSpecs)
    DiaryDashboardTile(
      spec: spec,
      icon: Icons.circle,
      label: _label,
      modes: [
        for (final mode in spec.modes)
          DiaryTileMode(id: mode, icon: Icons.circle, label: _label),
      ],
      builder: _build,
    ),
];

/// The order the tests start from: the budget card, and the weight and meals
/// tiles that a user added. The other default tiles are hidden.
const List<String> _startOrder = [
  DiaryTileIds.budget,
  DiaryTileIds.weight,
  DiaryTileIds.meals,
];

/// The layout saved before the dashboard opens.
final DiaryDashboardLayout _startLayout = DiaryDashboardLayout(
  tiles: [
    for (final id in _startOrder)
      DiaryTilePlacement.of(
        diaryDashboardTileSpecs.firstWhere((spec) => spec.id == id),
      ),
  ],
  hidden: [
    for (final spec in diaryDashboardTileSpecs)
      if (!_startOrder.contains(spec.id)) spec.id,
  ],
);

/// The tiles of the default layout (D1), after a reset.
const List<String> _defaultOrder = [
  DiaryTileIds.budget,
  DiaryTileIds.week,
  DiaryTileIds.steps,
  DiaryTileIds.entries,
];

const _prefsKey = 'diary_dashboard_layout_v1:anna';

final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

Future<(ProviderContainer, AppPreferences, ScrollController)> _pump(
  WidgetTester tester, {
  bool signedIn = true,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final user = _MockUser();
  when(() => user.uid).thenReturn('anna');
  final preferences = MemoryAppPreferences(
    initialStrings: {_prefsKey: jsonEncode(_startLayout.toJson())},
  );
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(preferences),
        authStateChangesProvider.overrideWithValue(
          AsyncData(signedIn ? user : null),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DiaryDashboard(day: DateTime(2026, 10, 31), tiles: _tiles),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(DiaryDashboard)),
  );
  return (container, preferences, scroll);
}

List<String> _order(ProviderContainer container) => [
  for (final t in container.read(diaryDashboardLayoutControllerProvider).tiles)
    t.id,
];

Finder _tile(String id) => find.byKey(DiaryDashboardKeys.tile(id));

Future<void> _enterEditMode(WidgetTester tester) async {
  await tester.longPress(_tile(DiaryTileIds.weight));
  await tester.pumpAndSettle();
}

bool _editing(ProviderContainer container) =>
    container.read(diaryDashboardEditControllerProvider);

Finder _menu() => find.byKey(DiaryTileEditKeys.menu);

/// Holds tile [id] in edit mode until it follows the finger.
Future<TestGesture> _holdInEditMode(WidgetTester tester, String id) async {
  final gesture = await tester.startGesture(tester.getCenter(_tile(id)));
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  return gesture;
}

Future<void> _pumpFrames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('shows the tiles without edit chrome', (tester) async {
    final (container, _, _) = await _pump(tester);

    expect(_order(container), _startOrder);
    expect(_editing(container), isFalse);
    expect(find.byKey(DiaryTileEditKeys.plusTile), findsNothing);
    expect(find.byKey(DiaryTileEditKeys.outline), findsNothing);
    expect(_menu(), findsNothing);
    final weight = tester.getRect(_tile(DiaryTileIds.weight));
    final meals = tester.getRect(_tile(DiaryTileIds.meals));
    expect(meals.top, greaterThan(weight.bottom - 1));
    expect(weight.width, lessThan(meals.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long press enters edit mode with the tile selected and '
      'its menu open; the "+" tile and the outlines show', (tester) async {
    final (container, _, _) = await _pump(tester);
    await _enterEditMode(tester);

    expect(_editing(container), isTrue);
    expect(_menu(), findsOneWidget);
    expect(find.byKey(DiaryTileEditKeys.plusTile), findsOneWidget);
    expect(find.byKey(DiaryTileEditKeys.outline), findsWidgets);
    expect(
      find.descendant(
        of: _tile(DiaryTileIds.weight),
        matching: find.byKey(DiaryTileEditKeys.frame),
      ),
      findsOneWidget,
    );
    // Weight offers several sizes, so its frame has thick corners.
    expect(find.byKey(DiaryTileEditKeys.frameCorner(0)), findsOneWidget);

    container.read(diaryDashboardEditControllerProvider.notifier).finish();
    await tester.pumpAndSettle();
    expect(_editing(container), isFalse);
    expect(_menu(), findsNothing);
    expect(find.byKey(DiaryTileEditKeys.plusTile), findsNothing);
  });

  testWidgets('a tile with one size has no frame corners', (tester) async {
    await _pump(tester);
    await tester.longPress(_tile(DiaryTileIds.budget));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: _tile(DiaryTileIds.budget),
        matching: find.byKey(DiaryTileEditKeys.frame),
      ),
      findsOneWidget,
    );
    expect(find.byKey(DiaryTileEditKeys.frameCorner(0)), findsNothing);
  });

  testWidgets('dragging a held tile onto another moves it there and saves', (
    tester,
  ) async {
    final (container, preferences, _) = await _pump(tester);

    final gesture = await tester.startGesture(
      tester.getCenter(_tile(DiaryTileIds.weight)),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(_editing(container), isTrue);

    await gesture.moveTo(tester.getCenter(_tile(DiaryTileIds.meals)));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();

    const moved = [
      DiaryTileIds.budget,
      DiaryTileIds.meals,
      DiaryTileIds.weight,
    ];
    expect(_order(container), moved);
    final saved = preferences.getStringSync(_prefsKey);
    expect(saved, isNotNull);
    final ids = [
      for (final t
          in (jsonDecode(saved!) as Map<String, dynamic>)['tiles']
              as List<dynamic>)
        (t as Map<String, dynamic>)['id'],
    ];
    expect(ids, moved);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tile held at the bottom edge scrolls the page on', (
    tester,
  ) async {
    final (_, _, scroll) = await _pump(tester);
    final start = tester.getCenter(_tile(DiaryTileIds.weight));

    final gesture = await tester.startGesture(start);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveTo(Offset(start.dx, 790));
    await _pumpFrames(tester, 5);
    final first = scroll.offset;
    expect(first, greaterThan(0));

    // The finger rests at the edge, and the page keeps scrolling.
    await _pumpFrames(tester, 20);
    expect(scroll.offset, greaterThan(first + 100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ending edit mode during a drag drops the tile where it is', (
    tester,
  ) async {
    final (container, preferences, _) = await _pump(tester);

    final drag = await _holdInEditMode(tester, DiaryTileIds.weight);
    await tester.pumpAndSettle();
    await drag.moveTo(tester.getCenter(_tile(DiaryTileIds.meals)));
    await tester.pumpAndSettle();
    // A second finger ends edit mode.
    container.read(diaryDashboardEditControllerProvider.notifier).finish();
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();

    expect(_order(container).last, DiaryTileIds.weight);
    expect(preferences.getStringSync(_prefsKey), isNotNull);
    // The drag is over, so a long press arranges again.
    await _enterEditMode(tester);
    expect(_editing(container), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a corner of the frame snaps the tile to a bigger size', (
    tester,
  ) async {
    final (container, _, _) = await _pump(tester);
    await _enterEditMode(tester);

    final corner = tester.getCenter(
      find.byKey(DiaryTileEditKeys.frameCorner(3)),
    );
    final cell = tester.getSize(_tile(DiaryTileIds.weight));
    final gesture = await tester.startGesture(corner);
    await tester.pump(const Duration(milliseconds: 20));
    await gesture.moveBy(Offset(0, cell.height * 1.1));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(
      container
          .read(diaryDashboardLayoutControllerProvider)
          .tiles
          .firstWhere((t) => t.id == DiaryTileIds.weight)
          .size,
      DiaryTileSize.s2x2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Hide" in the tile menu hides the tile', (tester) async {
    final (container, _, _) = await _pump(tester);
    await _enterEditMode(tester);

    await tester.tap(
      find.descendant(
        of: _menu(),
        matching: find.text(_l10n.diaryDashboardHideTile),
      ),
    );
    await tester.pumpAndSettle();

    expect(_order(container), [DiaryTileIds.budget, DiaryTileIds.meals]);
    expect(
      container.read(diaryDashboardLayoutControllerProvider).hidden,
      contains(DiaryTileIds.weight),
    );
  });

  testWidgets('a hidden tile comes back from the "+" tile; reset restores '
      'the default layout', (tester) async {
    final (container, preferences, _) = await _pump(tester);
    await _enterEditMode(tester);

    await tester.tap(find.byKey(DiaryTileEditKeys.plusTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryDashboardKeys.addTile(DiaryTileIds.kcal)));
    await tester.pumpAndSettle();
    expect(_order(container), [..._startOrder, DiaryTileIds.kcal]);

    await container
        .read(diaryDashboardLayoutControllerProvider.notifier)
        .reset();
    await tester.pumpAndSettle();
    expect(_order(container), _defaultOrder);
    expect(preferences.getStringSync(_prefsKey), isNull);
  });

  testWidgets('a change that was not saved says so', (tester) async {
    final (container, _, _) = await _pump(tester, signedIn: false);
    await tester.longPress(_tile(DiaryTileIds.budget));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: _menu(),
        matching: find.text(_l10n.diaryDashboardHideTile),
      ),
    );
    await tester.pumpAndSettle();

    expect(_order(container), isNot(contains(DiaryTileIds.budget)));
    expect(find.text(_l10n.diaryDashboardSaveFailed), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
