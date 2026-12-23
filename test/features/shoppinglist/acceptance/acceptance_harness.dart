import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_import_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/data/shopping_shelf_choice_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/shopping_list_page.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../support/fake_shopping_list_repository.dart';

export 'home_shop_harness.dart';

/// A fixed "now" for every acceptance test: Monday, 16 November 2026, noon.
final acceptanceNow = DateTime(2026, 11, 16, 12);

/// The time of the app in a test: fixed, until the test moves it forward with
/// [advance] (for example between two adds, so that they differ in time).
class AcceptanceClock {
  new(this.now);

  DateTime now;

  DateTime call() => now;

  /// Moves the time forward by [by].
  void advance(Duration by) => now = now.add(by);
}

/// An entry as it is stored.
ShoppingListItem entry(
  String name, {
  String? id,
  String? brand,
  String? note,
  int quantity = 1,
  bool isDone = false,
  bool isFavorite = false,
  bool isArchived = false,
  bool isPrivate = false,
  ShoppingPlannedMeal? plannedFor,
  int repeatEveryDays = 0,
  int repeatQuantity = 1,
  DateTime? nextDueDate,
}) => ShoppingListItem(
  id: id ?? name,
  name: name,
  brand: brand,
  note: note,
  plannedFor: plannedFor,
  normalizedName: name.toLowerCase(),
  normalizedBrand: (brand ?? '').toLowerCase(),
  quantity: quantity,
  estimatedUnitPrice: 0,
  isDone: isDone,
  isFavorite: isFavorite,
  isArchived: isArchived,
  isPrivate: isPrivate,
  repeatEveryDays: repeatEveryDays,
  repeatQuantity: repeatQuantity,
  nextDueDate: nextDueDate,
);

/// Everything a test needs to drive the shopping list page and to look at
/// what is stored. Only the data layer is faked, with real asynchronous
/// streams.
class ShoppingAcceptance {
  new _({
    required this.repository,
    required this.preferences,
    required this.container,
    required this.clock,
    required this._app,
  });

  final FakeShoppingListRepository repository;
  final AcceptanceClock clock;
  final Widget _app;
  final MemoryAppPreferences preferences;
  final ProviderContainer container;

  /// Leaves the page and opens it again, as when I go to another page and
  /// come back. The stored data and the clock stay.
  Future<void> leaveAndReopen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester);
    await tester.pumpWidget(_app);
    await settle(tester);
  }

  /// What is stored now.
  Future<List<ShoppingListItem>> stored() => repository.readAll();

  /// What is stored for the entry called [name], or null.
  Future<ShoppingListItem?> storedNamed(String name) async {
    final all = await stored();
    return all.where((item) => item.name == name).firstOrNull;
  }
}

/// Opens the shopping list page in German with [items] stored.
///
/// [members] is the size of the household; with one member the household
/// is alone. [aiAnswer] is what the list import template answers.
///
/// [clock] is the time of the app; without it the time stands at
/// [acceptanceNow]. [phone] is the logical size of the screen; without it the
/// screen of the test stays as it is. [textScale] is the text size set in
/// the phone settings. [appTheme] draws the page with the theme of the app
/// (its font); load the fonts with `loadAppFonts` in `setUpAll` for it.
/// [overrides] are more provider overrides, for example the fake icon server.
Future<ShoppingAcceptance> pumpShoppingPage(
  WidgetTester tester, {
  List<ShoppingListItem> items = const [],
  int members = 1,
  AsyncValue<List<ShoppingSuggestion>> suggestions = const AsyncData([]),
  String? aiAnswer,
  Widget Function(Widget page)? wrap,
  AcceptanceClock? clock,
  Size? phone,
  double textScale = 1,
  bool appTheme = false,
  List<Override> overrides = const [],
}) async {
  final appClock = clock ?? AcceptanceClock(acceptanceNow);
  if (phone != null) {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final repository = FakeShoppingListRepository(initialItems: items);
  final preferences = MemoryAppPreferences();
  final container = ProviderContainer(
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repository),
      shoppingShelfChoiceRepositoryProvider.overrideWithValue(
        ShoppingShelfChoiceRepository(firestore: null, householdCipher: null),
      ),
      appPreferencesProvider.overrideWithValue(preferences),
      clockProvider.overrideWithValue(appClock.call),
      ...householdMembersOverrides(memberCount: members),
      ...overrides,
      if (aiAnswer != null)
        shoppingListImportRepositoryProvider.overrideWithValue(
          ShoppingListImportRepository(templateClient: (_) async => aiAnswer),
        ),
    ],
  );
  addTearDown(repository.dispose);
  addTearDown(container.dispose);
  final page = ShoppingListPage(suggestions: suggestions);
  final app = UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: appTheme ? AppTheme.light() : null,
      home: wrap == null ? page : wrap(page),
    ),
  );
  await tester.pumpWidget(app);
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return ShoppingAcceptance._(
    repository: repository,
    preferences: preferences,
    container: container,
    clock: appClock,
    app: app,
  );
}

/// Lets the asynchronous streams and the animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Taps [finder] and lets everything finish, also the short moment a ticked
/// tile stays at its place.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget, reason: 'the widget to tap is there');
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

/// Presses and holds [finder] until the sheet it opens is there.
Future<void> longPressAndSettle(WidgetTester tester, Finder finder) async {
  expect(finder, findsOneWidget, reason: 'the widget to press is there');
  await tester.ensureVisible(finder);
  await tester.longPress(finder);
  await settle(tester);
}

/// The tile of the entry with [id] (its name unless the test said more).
Finder tileOf(String id) => find.byKey(ShoppingListPageKeys.tile(id));

/// The text [text] inside [of].
Finder textIn(Finder of, String text) =>
    find.descendant(of: of, matching: find.text(text));

/// The add line: the place where "Artikel hinzufügen" grows into the input.
///
/// Assumed key (the builder provides it): the container of the open add line
/// with its input, its hit rows, the rows of added items and its close
/// button. "Fertig" stands beside it, not inside; "Import" stands in the
/// head in place of the sort button (K70).
const addLineKey = Key('shopping_list_add_line');

/// The open add line.
Finder get addLine => find.byKey(addLineKey);

/// The input of the open add line; the page has no other text field.
Finder get addInput => find.byType(TextField);

/// Types [text] into the input of the add line.
Future<void> typeInAddField(WidgetTester tester, String text) async {
  expect(addInput, findsOneWidget, reason: 'the add line has its input');
  await tester.enterText(addInput, text);
  await settle(tester);
}

final Finder _closeIcon = find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      (widget.icon == Icons.close || widget.icon == Icons.close_rounded),
  description: 'a close icon',
);

/// The close icon inside [of].
Finder closeIconIn(Finder of) => find.descendant(of: of, matching: _closeIcon);

/// The icons that read as a plus.
final plusIcons = <IconData>{
  Icons.add,
  Icons.add_rounded,
  Icons.add_circle_outline,
  Icons.add_circle_outline_rounded,
  Icons.add_circle,
  Icons.add_circle_rounded,
};

/// A plus, as an icon or as the character "+", inside [of].
Finder plusIn(Finder of) => find.descendant(
  of: of,
  matching: find.byWidgetPredicate(
    (widget) =>
        (widget is Icon && plusIcons.contains(widget.icon)) ||
        (widget is Text && (widget.data ?? '').trim().startsWith('+')),
    description: 'a plus',
  ),
);

/// Types [text] into the add line and presses Enter.
Future<void> typeAndSubmit(WidgetTester tester, String text) async {
  await typeInAddField(tester, text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await settle(tester);
}

/// The rows of the add line (its hits, its offers, the row that adds the
/// typed text), top to bottom. Assumed: each row is a [ListTile].
Finder get addLineRows =>
    find.descendant(of: addLine, matching: find.byType(ListTile));

/// The row of the add line that shows [name] as its title.
Finder addLineRow(String name) =>
    find.descendant(of: addLine, matching: find.widgetWithText(ListTile, name));

/// The titles of the rows of the add line, top to bottom.
List<String> addLineRowTitles(WidgetTester tester) => [
  for (final tile in tester.widgetList<ListTile>(addLineRows))
    ((tile.title as Text?)?.data ?? ''),
];

/// The label of an item just added: "+ Bananen", above the input.
Finder addedLabel(String name) => find.text('+ $name');

/// The text in the input of the add line.
String addInputText(WidgetTester tester) =>
    tester.widget<TextField>(addInput).controller?.text ?? '';

/// Whether a sheet or a dialog is open.
bool sheetOrDialogOpen() =>
    find.byType(BottomSheet).evaluate().isNotEmpty ||
    find.byType(Dialog).evaluate().isNotEmpty;

/// Opens the tab with the label [label], for example "Vorschläge · 4".
Future<void> openTab(WidgetTester tester, String label) async {
  expect(
    textWords(label).hitTestable(),
    findsOneWidget,
    reason: 'a tab "$label" is there',
  );
  await tapAndSettle(tester, textWords(label).hitTestable());
}

/// The vertical position of the first widget of [finder].
double topOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder.first).dy;

/// Whether [finder] stands above [other], both being on screen.
bool isAbove(WidgetTester tester, Finder finder, Finder other) =>
    topOf(tester, finder) < topOf(tester, other);

/// Makes the screen tall, so that a long list is built whole.
void useTallScreen(
  WidgetTester tester, {
  double width = 1000,
  double height = 4000,
}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A shelf heading with the text [label], whatever its letter case.
Finder shelfHeading(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.startsWith(
        'shopping_list_shelf_heading_',
      ) &&
      (widget.data ?? '').toLowerCase() == label.toLowerCase(),
  description: 'shelf heading "$label"',
);

/// All shelf headings, top to bottom, as their texts in lower case.
List<String> shelfHeadingsInOrder(WidgetTester tester) {
  final headings = find
      .byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'shopping_list_shelf_heading_',
            ),
      )
      .evaluate()
      .map((element) => element.widget as Text)
      .toList();
  final tops = {
    for (final text in headings)
      text: tester.getTopLeft(find.byWidget(text)).dy,
  };
  headings.sort((a, b) => tops[a]!.compareTo(tops[b]!));
  return [for (final text in headings) (text.data ?? '').toLowerCase()];
}

/// A text with the words [expected], whatever its letter case: the mocks draw
/// headings in capitals by styling, which is look and not text.
Finder textWords(String expected) => find.byWidgetPredicate(
  (widget) =>
      widget is Text &&
      (widget.data ?? '').toLowerCase() == expected.toLowerCase(),
  description: 'text "$expected" (any case)',
);

/// The top left corners of the tiles with [ids], in reading order (rows from
/// top to bottom, inside a row from left to right), as the ids.
List<String> tilesInReadingOrder(WidgetTester tester, List<String> ids) {
  final corners = {for (final id in ids) id: tester.getTopLeft(tileOf(id))};
  return ids.toList()..sort((a, b) {
    final byRow = corners[a]!.dy.compareTo(corners[b]!.dy);
    return byRow != 0 ? byRow : corners[a]!.dx.compareTo(corners[b]!.dx);
  });
}

/// One row of the table of K79: the open entry on the list, the product
/// asked about, and whether it is already on the list. A null name for the
/// entry means nothing is on the list.
typedef OnTheListRow = ({
  String? entryName,
  String? entryBrand,
  String askName,
  String? askBrand,
  bool listed,
});

/// The table of K79 ("Only the name decides"), row by row.
const onTheListTable = <OnTheListRow>[
  (
    entryName: 'Milch',
    entryBrand: null,
    askName: 'Milch',
    askBrand: null,
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: null,
    askName: 'Milch',
    askBrand: 'Weihenstephan',
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: 'Weihenstephan',
    askName: 'Milch',
    askBrand: null,
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: 'Weihenstephan',
    askName: 'Milch',
    askBrand: 'Weihenstephan',
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: 'Alpro',
    askName: 'Milch',
    askBrand: 'Weihenstephan',
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: 'Weihenstephan',
    askName: 'milch',
    askBrand: 'WEIHENSTEPHAN',
    listed: true,
  ),
  (
    entryName: 'MILCH',
    entryBrand: null,
    askName: 'Milch',
    askBrand: 'Alpro',
    listed: true,
  ),
  (
    entryName: '  Milch ',
    entryBrand: null,
    askName: 'Milch',
    askBrand: null,
    listed: true,
  ),
  (
    entryName: 'Milch',
    entryBrand: null,
    askName: 'Milchreis',
    askBrand: null,
    listed: false,
  ),
  (
    entryName: null,
    entryBrand: null,
    askName: 'Milch',
    askBrand: 'Weihenstephan',
    listed: false,
  ),
];

/// The open entries of a row of [onTheListTable], as stored: none for a row
/// with nothing on the list.
List<ShoppingListItem> listOfRow(OnTheListRow row) => [
  if (row.entryName != null)
    entry(row.entryName!, id: 'on-list', brand: row.entryBrand),
];

/// A name for a failure message.
String describeRow(OnTheListRow row) =>
    'on the list ${row.entryName}/${row.entryBrand}, asked '
    '${row.askName}/${row.askBrand}';
