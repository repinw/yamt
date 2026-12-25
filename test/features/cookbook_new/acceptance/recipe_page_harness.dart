// Shared setup of the widget tests of the recipe page's body (#1028, step 4):
// the real `RecipePage` in German over the fakes of `ShownApp`, a router with
// stand-ins for the pages a tap opens, and finders that read texts the way
// a cook sees them. The page head (bar, photo, title) is not tested here.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/presentation/recipe_page.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import 'recipe_page_fixtures.dart';
import 'shown_harness.dart';
import 'shown_page.dart';

export 'recipe_page_fixtures.dart';
export 'shown_harness.dart';
export 'shown_page.dart';

/// A key by its name.
Key key(String name) => ValueKey<String>(name);

/// [text] with every kind of narrow or fixed space as a plain space.
String plain(String text) =>
    text.replaceAll(RegExp('[\u00a0\u202f\u2009]'), ' ');

Finder _rich(bool Function(String) test, Finder? within) {
  final all = find.byWidgetPredicate(
    (widget) => widget is RichText && test(plain(widget.text.toPlainText())),
  );
  return within == null ? all : find.descendant(of: within, matching: all);
}

/// The texts that read exactly [text] (spaces of any width alike).
Finder txt(String text, {Finder? within}) =>
    _rich((read) => read.trim() == text, within);

/// The texts that contain [text].
Finder txtHas(String text, {Finder? within}) =>
    _rich((read) => read.contains(text), within);

/// The texts that read [text] in any case (headings are drawn in capitals).
Finder txtCi(String text, {Finder? within}) =>
    _rich((read) => read.trim().toLowerCase() == text.toLowerCase(), within);

/// Every text under [root], in tree order, joined by one space.
String textOf(Finder root) => [
  for (final element
      in find.descendant(of: root, matching: find.byType(RichText)).evaluate())
    plain((element.widget as RichText).text.toPlainText()).trim(),
].where((read) => read.isNotEmpty).join(' ');

/// The menu "⋯" in the head of the recipe page (R8); the key the builder must
/// give it.
Finder recipeMenu() => find.byKey(key('recipe-menu'));

/// Opens the menu "⋯" of the recipe page and taps its entry [label]
/// ("Bearbeiten" or "Entfernen"); no pencil and no trash stand on the photo.
Future<void> tapPageMenuItem(WidgetTester tester, String label) async {
  expect(
    recipeMenu(),
    findsOneWidget,
    reason: 'Expected the menu "⋯" in the head of the recipe page (R8).',
  );
  await tester.tap(recipeMenu());
  await settlePage(tester);
  expect(find.text(label), findsOneWidget, reason: 'Expected "$label" in it.');
  await tester.tap(find.text(label));
  await settlePage(tester);
}

/// The app's one nutrition table on the page (R4, changed 2026-12-25): the
/// table of the diary's meal page and the eat page, not a table of its own.
Finder get nutritionTable => find.byType(EatLabelTable);

/// The row names of that table, in its order (R4: "where that table writes a
/// row's name otherwise, its way holds here too").
const tableLabels = [
  'Brennwert',
  'Fett',
  'davon gesättigte Fettsäuren',
  'Kohlenhydrate',
  'davon Zucker',
  'Ballaststoffe',
  'Eiweiß',
  'Salz',
];

/// The value that stands on each row of the table, by its label. The energy
/// row reads as its kcal part ("≈ 400 kcal"): the table writes kJ above it.
Map<String, String> tableRows(WidgetTester tester) {
  final texts = <(String, Offset, Size)>[
    for (final element
        in find
            .descendant(of: nutritionTable, matching: find.byType(RichText))
            .evaluate())
      (
        plain((element.widget as RichText).text.toPlainText()).trim(),
        (element.renderObject! as RenderBox).localToGlobal(Offset.zero),
        (element.renderObject! as RenderBox).size,
      ),
  ];
  final rows = <String, String>{};
  final found = <double>[];
  for (final label in tableLabels) {
    final at = texts.where((text) => text.$1 == label).toList();
    expect(at, hasLength(1), reason: 'Row "$label" in the table.');
    final centre = at.single.$2.dy + at.single.$3.height / 2;
    found.add(centre);
    final band = label == tableLabels.first ? 24 : 8;
    final value = texts
        .where(
          (text) =>
              !tableLabels.contains(text.$1) &&
              (text.$2.dy + text.$3.height / 2 - centre).abs() < band &&
              text.$2.dx > at.single.$2.dx,
        )
        .map((text) => text.$1)
        .join(' ');
    rows[label] = label == tableLabels.first
        ? RegExp(r'(≈ ?)?[\d.,]+ kcal').firstMatch(value)?.group(0) ?? value
        : value;
  }
  expect(
    found,
    orderedEquals([...found]..sort()),
    reason: 'The rows stand in the order of R4.',
  );
  return rows;
}

/// A recipe page that is open.
class PageApp {
  new _(this.app, this.router);

  final ShownApp app;
  final GoRouter router;

  /// Where the router stands now.
  String get location => router.state.uri.toString();
}

/// The household of a page test: [recipes] (the Original of the example by
/// default), the stored [versions], the running [runs], and the Vorrat.
Future<ShownApp> openHousehold(
  WidgetTester tester, {
  List<PreparedMeal>? recipes,
  List<RecipeVersion> versions = const [],
  List<CookRun> runs = const [],
  List<InventoryItem> items = const [],
  bool keepDraft = true,
}) async {
  final shopping = FakeShoppingListRepository();
  addTearDown(shopping.dispose);
  final app = await tester.runAsync(
    () => ShownApp.open(
      recipes: recipes ?? [pageOriginal()],
      versions: versions,
      runs: runs,
      items: items,
      keepDraft: keepDraft,
      extraOverrides: [
        appVersionProvider.overrideWith((ref) async => '3.12.0+1'),
        shoppingListRepositoryProvider.overrideWithValue(shopping),
      ],
    ),
  );
  return app!;
}

/// Shows the recipe page of the example recipe on a phone screen of [width];
/// [choose] is the Fassung the cook chose before opening.
Future<PageApp> showPage(
  WidgetTester tester,
  ShownApp app, {
  String? choose,
  double width = 400,
  double height = 3200,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  String location = '',
  bool settle = true,
}) async {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The image cache of product photos asks the platform for a folder.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );
  // The photo cache plans its clean-up in ten seconds; let it run.
  addTearDown(() => tester.pump(const Duration(seconds: 11)));
  if (choose != null) controllerOf(app).showVersion(choose);
  final router = GoRouter(
    initialLocation: location.isEmpty
        ? AppRoutes.homeRecipePath(recipeId)
        : location,
    routes: [
      GoRoute(
        path: AppRoutes.homeRecipe,
        builder: (context, state) =>
            RecipePage(recipeId: state.pathParameters['recipeId']!),
      ),
      GoRoute(
        path: AppRoutes.homeCook,
        builder: (context, state) =>
            Scaffold(body: Text('assign ${state.uri}')),
      ),
      GoRoute(
        path: AppRoutes.homeCookRun,
        builder: (context, state) => Scaffold(body: Text('run ${state.uri}')),
      ),
      GoRoute(
        path: '/away',
        builder: (context, state) => const Scaffold(body: Text('away')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app.container,
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  final page = PageApp._(app, router);
  if (settle) await settlePage(tester);
  return page;
}

/// Opens the household and its page in one go.
Future<PageApp> openRecipePage(
  WidgetTester tester, {
  List<PreparedMeal>? recipes,
  List<RecipeVersion> versions = const [],
  List<CookRun> runs = const [],
  List<InventoryItem> items = const [],
  String? choose,
  double width = 400,
  double height = 3200,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async => await showPage(
  tester,
  await openHousehold(
    tester,
    recipes: recipes,
    versions: versions,
    runs: runs,
    items: items,
  ),
  choose: choose,
  width: width,
  height: height,
  textScale: textScale,
  brightness: brightness,
);

/// Lets the streams of the fakes deliver and the page build.
Future<void> settlePage(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 30));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
  }
}

/// The top of the first widget of [finder], which must exist.
double topOf(WidgetTester tester, Finder finder, {String? what}) {
  expect(finder, findsWidgets, reason: 'Expected ${what ?? finder}.');
  return tester.getTopLeft(finder.first).dy;
}

/// The left edge of the first widget of [finder], which must exist.
double leftOf(WidgetTester tester, Finder finder, {String? what}) {
  expect(finder, findsWidgets, reason: 'Expected ${what ?? finder}.');
  return tester.getTopLeft(finder.first).dx;
}

/// Whether the text [group] stands on one line in a text under [within]: all
/// of its boxes have the same top. A group that is not there fails.
void expectOneLine(WidgetTester tester, Finder within, String group) {
  final pattern = RegExp(
    RegExp.escape(group).replaceAll(' ', r'[ \u00a0\u202f]'),
  );
  for (final element
      in find
          .descendant(of: within, matching: find.byType(RichText))
          .evaluate()) {
    final render = element.renderObject;
    if (render is! RenderParagraph) continue;
    final read = render.text.toPlainText();
    final match = pattern.firstMatch(read);
    if (match == null) continue;
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: match.start, extentOffset: match.end),
    );
    expect(boxes, isNotEmpty);
    expect(
      boxes.map((box) => box.top.round()).toSet(),
      hasLength(1),
      reason: '"$group" breaks over lines.',
    );
    return;
  }
  fail('No text with "$group" under $within.');
}

/// Whether nothing under [root] is cut with "…" or limited in its lines.
void expectNothingCut(Finder root) {
  for (final element
      in find
          .descendant(of: root, matching: find.byType(RichText))
          .evaluate()) {
    final text = element.widget as RichText;
    expect(text.overflow, isNot(TextOverflow.ellipsis));
    expect(text.maxLines, isNull);
  }
}

/// Opens the page, then closes it, and opens it anew.
Future<void> reopen(WidgetTester tester, PageApp page) async {
  page.router.go('/away');
  await settlePage(tester);
  page.router.go(AppRoutes.homeRecipePath(recipeId));
  await settlePage(tester);
}
