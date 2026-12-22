// Shared drive for the acceptance tests of the tile edit mode (#1061, D1 ff.
// in lib/features/diary/CRITERIA.md): finding tiles, holding, dragging,
// reading the tile menu, and pumping the real home shell. The expectations
// live in the test files.
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/rendering.dart' show MatrixUtils, RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/home_shell_routes.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_day_navigator.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/data/receipt_gateway_providers.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_accelerometer.dart';
import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../scanner/fakes/fake_receipt_ai_repository.dart';
import '../../scanner/fakes/fake_receipt_product_resolver.dart';
import '../../scanner/fakes/in_memory_draft_repository.dart';
import 'acceptance_harness.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _SignedInUser extends Mock implements User {
  @override
  String get uid => 'user-1';
}

/// The German names of the tiles, as the menu title shows them (D10).
const tileNames = <String, String>{
  DiaryTileIds.budget: 'Tagesbudget',
  DiaryTileIds.week: 'Wochenzielbalance',
  DiaryTileIds.steps: 'Schritte',
  DiaryTileIds.entries: 'Essensliste',
  DiaryTileIds.weight: 'Gewicht',
  DiaryTileIds.kcal: 'Kalorien',
  DiaryTileIds.macros: 'Nährwerte',
  DiaryTileIds.tdee: 'Verbrauch',
  DiaryTileIds.dayType: 'Tagesart',
  DiaryTileIds.meals: 'Mahlzeiten',
  DiaryTileIds.overdue: 'Offene Pläne',
};

/// The slot of tile [id]; a stack's slot has the key of its bottom tile.
Finder tileSlot(String id) => find.byKey(DiaryDashboardKeys.tile(id));

/// The on-screen rectangle of the slot of [id].
Rect slotRect(WidgetTester tester, String id) =>
    tester.getRect(tileSlot(id).first);

/// Ids of the shown slots (a stack once), top to bottom, then left to
/// right.
List<String> shownSlotIds(WidgetTester tester) {
  final ids =
      <(String, Rect)>[
        for (final id in tileNames.keys)
          if (tileSlot(id).evaluate().isNotEmpty) (id, slotRect(tester, id)),
      ]..sort((a, b) {
        final byTop = a.$2.top.compareTo(b.$2.top);
        return byTop != 0 ? byTop : a.$2.left.compareTo(b.$2.left);
      });
  return [for (final (id, _) in ids) id];
}

/// Holds the slot of [id] until edit mode starts (D4).
Future<void> holdTile(WidgetTester tester, String id) async {
  await tester.longPress(tileSlot(id).first);
  await settle(tester);
}

/// A point on the slot of [id] that an open tile menu does not cover (D11: the
/// menu is drawn over the tiles toward the middle of the page); the top left
/// corner when no menu is open.
Offset pointOnTile(WidgetTester tester, String id, {double inset = 6}) {
  final rect = slotRect(tester, id);
  final candidates = [
    rect.topLeft + Offset(inset, inset),
    rect.topRight + Offset(-inset, inset),
    rect.bottomLeft + Offset(inset, -inset),
    rect.bottomRight + Offset(-inset, -inset),
    rect.center,
  ];
  if (!menuOpen(tester)) {
    return candidates.first;
  }
  final menu = menuRect(tester).inflate(2);
  return candidates.firstWhere(
    (point) => !menu.contains(point),
    orElse: () => candidates.first,
  );
}

/// Taps the slot of [id], at a point the menu does not cover.
Future<void> tapTile(WidgetTester tester, String id) async {
  await tester.tapAt(pointOnTile(tester, id));
  await settle(tester);
}

/// The bottom sheet that is open, the root of a tile's settings sheet.
Finder get openSheet => find.byType(BottomSheet);

/// The menu card by its key, or an empty finder. Most tests do not depend
/// on it: they read the menu by its words ([menuActions], [menuTitled]), so
/// that a missing key fails one test (D10) and not all of them.
Finder get tileMenu => find.byKey(TileEditKeys.menu);

Finder _word(TileMenuAction action) => tileMenu.evaluate().isNotEmpty
    ? find.descendant(of: tileMenu, matching: find.text(action.label))
    : find.text(action.label);

/// The action words that the menu shows, left to right.
List<TileMenuAction> menuActions(WidgetTester tester) {
  final found = <(TileMenuAction, double)>[
    for (final action in TileMenuAction.values)
      if (_word(action).evaluate().isNotEmpty)
        (action, tester.getRect(_word(action).first).left),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (action, _) in found) action];
}

/// Whether a tile menu is open (any action word is on the screen).
bool menuOpen(WidgetTester tester) => menuActions(tester).isNotEmpty;

/// The action words in the menu, as text, in order.
List<String> menuActionLabels(WidgetTester tester) => [
  for (final action in menuActions(tester)) action.label,
];

/// The rectangle of the menu: its card when it has the key, else the box
/// around its words.
Rect menuRect(WidgetTester tester) {
  if (tileMenu.evaluate().isNotEmpty) {
    return tester.getRect(tileMenu);
  }
  var box = tester.getRect(_word(menuActions(tester).first).first);
  for (final action in menuActions(tester)) {
    box = box.expandToInclude(tester.getRect(_word(action).first));
  }
  return box;
}

/// Whether the menu is headed with [name]: the name stands above the actions,
/// in the same card.
bool menuTitled(WidgetTester tester, String name) {
  final actions = menuActions(tester);
  if (actions.isEmpty) {
    return false;
  }
  final card = menuRect(tester).inflate(60);
  final firstAction = tester.getRect(_word(actions.first).first);
  final titles = tileMenu.evaluate().isNotEmpty
      ? find.descendant(of: tileMenu, matching: find.text(name))
      : find.text(name);
  for (final title in titles.evaluate()) {
    final rect = tester.getRect(find.byWidget(title.widget).first);
    if (rect.top < firstAction.top && card.overlaps(rect)) {
      return true;
    }
  }
  return false;
}

/// Taps [action] in the open tile menu.
Future<void> tapMenuAction(WidgetTester tester, TileMenuAction action) async {
  final target = _word(action);
  expect(target, findsOneWidget, reason: '"${action.label}" is in the menu');
  await tester.tap(target);
  await settle(tester);
}

/// Taps "Fertig" of the edit bar.
Future<void> tapDone(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryDashboardKeys.done));
  await settle(tester);
}

/// Taps "Zurücksetzen" of the edit bar.
Future<void> tapReset(WidgetTester tester) async {
  await tester.tap(find.byKey(DiaryDashboardKeys.reset));
  await settle(tester);
}

/// Answers the open question of "Zurücksetzen" (an own layout asks first,
/// D3) with its one row.
Future<void> confirmReset(WidgetTester tester) async {
  await tapDeed(tester);
  await settle(tester);
}

/// Whether edit mode is on: the edit bar's "Fertig" is on the screen.
bool inEditMode() => find.byKey(DiaryDashboardKeys.done).evaluate().isNotEmpty;

/// Holds [from] briefly (long press), then drags the finger by [delta] in
/// steps, and lets go (D14).
Future<void> dragTile(
  WidgetTester tester,
  Offset from,
  Offset delta, {
  int steps = 12,
}) async {
  final gesture = await tester.startGesture(from);
  await tester.pump(const Duration(milliseconds: 700));
  for (var i = 1; i <= steps; i += 1) {
    await gesture.moveBy(delta / steps.toDouble());
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 200));
  await gesture.up();
  await settle(tester);
}

/// Drags the tile [id], held near its top left corner, so that its top left
/// corner lands on [target]; lets go there. The tile must not be selected,
/// or the finger would grab its resize corner.
Future<void> dragTileTo(WidgetTester tester, String id, Offset target) async {
  final rect = slotRect(tester, id);
  final grab = pointOnTile(tester, id, inset: 12);
  await dragTile(tester, grab, target - rect.topLeft);
}

/// Swipes sideways from [from] by [dx].
Future<void> swipeSideways(WidgetTester tester, Offset from, double dx) async {
  await tester.flingFrom(from, Offset(dx, 0), 1200);
  await settle(tester);
}

/// Whether [finder] stands inside the slot [slot], by its centre.
bool standsIn(WidgetTester tester, Finder finder, Finder slot) {
  if (finder.evaluate().isEmpty) {
    return false;
  }
  final centre = tester.getCenter(finder.first);
  return tester.getRect(slot.first).contains(centre);
}

/// The index of the marked dot of the stack in the slot of [id].
int? markedDot(WidgetTester tester, String id) {
  final dots = find.descendant(
    of: tileSlot(id),
    matching: find.byKey(TileEditKeys.stackDots),
  );
  if (dots.evaluate().isEmpty) {
    return null;
  }
  for (var i = 0; i < 12; i += 1) {
    final dot = find.descendant(
      of: dots,
      matching: find.byKey(TileEditKeys.stackDot(i)),
    );
    if (dot.evaluate().isEmpty) {
      return null;
    }
    if (find
        .descendant(of: dot, matching: find.byKey(TileEditKeys.stackDotMarked))
        .evaluate()
        .isNotEmpty) {
      return i;
    }
  }
  return null;
}

/// The number of dots of the stack in the slot of [id].
int dotCount(WidgetTester tester, String id) {
  var count = 0;
  while (find
      .descendant(
        of: tileSlot(id),
        matching: find.byKey(TileEditKeys.stackDot(count)),
      )
      .evaluate()
      .isNotEmpty) {
    count += 1;
  }
  return count;
}

/// Makes a stack of [bottom] and [onTop] through the menu (D20), leaving
/// edit mode on with [bottom] selected.
Future<void> makeStack(
  WidgetTester tester, {
  required String bottom,
  required String onTop,
}) async {
  if (!inEditMode()) {
    await holdTile(tester, bottom);
  } else {
    await tapTile(tester, bottom);
  }
  if (tileMenu.evaluate().isEmpty) {
    await tapTile(tester, bottom);
  }
  final action = menuActions(tester).contains(TileMenuAction.addToStack)
      ? TileMenuAction.addToStack
      : TileMenuAction.createStack;
  await tapMenuAction(tester, action);
  await tester.tap(find.text(tileNames[onTop]!).last);
  await settle(tester);
}

/// The key under which the harness's account saves its layout.
const savedLayoutKey = 'diary_dashboard_layout_v1:user-1';

/// The placement of tile [id] at its default size and view, or at [size],
/// [mode] and [column] when given.
DiaryTilePlacement place(
  String id, {
  DiaryTileSize? size,
  String? mode,
  int? column,
  List<String> stack = const [],
  Map<String, String> stackModes = const {},
}) {
  final spec = diaryDashboardTileSpecs.firstWhere((s) => s.id == id);
  return DiaryTilePlacement(
    id: id,
    size: size ?? spec.defaultSize,
    mode: mode ?? spec.defaultMode,
    column: column,
    stack: stack,
    stackModes: stackModes,
  );
}

/// Saves a layout of the account before the diary opens, as a user's
/// earlier change would have.
Future<void> saveLayout(
  DiaryAcceptanceHarness harness, {
  required List<DiaryTilePlacement> tiles,
  List<String> hidden = const [],
}) async {
  final layout = DiaryDashboardLayout(tiles: tiles, hidden: hidden);
  await harness.preferences.setString(
    savedLayoutKey,
    jsonEncode(layout.toJson()),
  );
}

/// A day with food logged on today (Thursday), so the food list has
/// something to show.
DiaryAcceptanceHarness dashboardDay({double eatenToday = 800}) =>
    DiaryAcceptanceHarness(
      now: morningOf(runDay(3)),
      eaten: {
        runDay(0): 2200,
        runDay(1): 1900,
        runDay(2): 2000,
        if (eatenToday > 0) runDay(3): eatenToday,
      },
    );

/// The two lines of the day label: the small line and the date line.
List<String> dayLabelLines(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(DiaryDayNavigatorKeys.label),
      matching: find.byType(Text),
    ),
  ))
    text.data ?? '',
];

/// Sets the view so that the dashboard (the grid) is [width] dp wide.
Future<void> setGridWidth(WidgetTester tester, double width) async {
  final ratio = tester.view.devicePixelRatio;
  for (var i = 0; i < 4; i += 1) {
    final view = tester.view.physicalSize.width / ratio;
    final diff = width - dashboardRect(tester).width;
    if (diff.abs() < 0.01) {
      break;
    }
    tester.view.physicalSize = Size(
      (view + diff) * ratio,
      tester.view.physicalSize.height,
    );
    await settle(tester);
  }
  expect(dashboardRect(tester).width, closeTo(width, 0.5));
}

/// The box of the drawn letters of [paragraph] on the screen, not of the room
/// around them, also when a parent scales the text down.
Rect lettersRect(RenderParagraph paragraph) {
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  if (boxes.isEmpty) {
    return MatrixUtils.transformRect(
      paragraph.getTransformTo(null),
      Offset.zero & paragraph.size,
    );
  }
  var rect = boxes.first.toRect();
  for (final box in boxes) {
    rect = rect.expandToInclude(box.toRect());
  }
  return MatrixUtils.transformRect(paragraph.getTransformTo(null), rect);
}

/// Sets the system text scale to [scale] for the rest of the test.
void setTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The frame of the selected tile inside the slot of [id].
Finder frameIn(String id) =>
    find.descendant(of: tileSlot(id), matching: find.byKey(TileEditKeys.frame));

/// The slot of the dashboard.
Rect dashboardRect(WidgetTester tester) =>
    tester.getRect(find.byKey(DiaryDashboardKeys.dashboard));

/// Pumps the real home shell with the diary on top, for the tests that need
/// the bottom bar (D6) or the back key (D28); everything else uses
/// `pumpDiary`.
extension HomeShellDiary on DiaryAcceptanceHarness {
  /// Opens the home shell on the diary, in German. With [signedIn] the
  /// auth service knows the user, which the quick entry needs to save.
  Future<void> pumpHome(
    WidgetTester tester, {
    bool signedIn = false,
    String location = AppRoutes.homeDiary,
    ThemeData? theme,
  }) async {
    tester.view
      ..physicalSize = const Size(1400, 4000)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    FakeAccelerometer();
    final firebaseAuth = _MockFirebaseAuth();
    when(() => firebaseAuth.currentUser)
        .thenReturn(signedIn ? _SignedInUser() : null);
    final routeObserver = RouteObserver<ModalRoute<void>>();
    final router = GoRouter(
      initialLocation: location,
      observers: [routeObserver],
      routes: [buildHomeShellRoute()],
    );
    addTearDown(router.dispose);
    container = ProviderContainer(
      overrides: [
        ...overrides(),
        appRouteObserverProvider.overrideWithValue(routeObserver),
        firebaseAuthProvider.overrideWithValue(firebaseAuth),
        receiptDraftRepositoryProvider.overrideWithValue(InMemoryDraftStore()),
        inventoryItemRepositoryProvider.overrideWithValue(
          FakeInventoryItemRepository([]),
        ),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        receiptAiRepositoryProvider.overrideWithValue(
          FakeReceiptAiRepository(),
        ),
        receiptProductResolverProvider.overrideWithValue(
          FakeReceiptProductResolver(),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: theme,
          locale: const Locale('de'),
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await settle(tester);
  }

  /// Closes the home shell and opens it again on the same phone (a restart
  /// of the app, D6, D14, D15, D22).
  Future<void> restartHome(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester);
    await pumpHome(tester);
  }
}
