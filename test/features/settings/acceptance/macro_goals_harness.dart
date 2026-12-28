// Shared setup of the acceptance tests for the sheet "Nährwert-Verteilung"
// (N1 to N15 of lib/features/settings/CRITERIA.md, #1064).
//
// A whole account runs here, as in the diary's acceptance tests: the real
// providers and the real Einstellungen page; only the repositories are fake.
// The sheet is opened by a tap on the row "Nährwert-Ziele". What a test reads
// is what the user sees (texts, the switch, the thumbs) and what the device
// stores. Every reader finds the preview's values by their label, not by a
// widget class, so that a changed layout fails only the criterion that
// orders the layout (N14, N15).
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/device/local_notifications.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/application/calorie_budget_settings_provider.dart';
import 'package:yamt/features/calories/application/calorie_goal_controller.dart';
import 'package:yamt/features/calories/domain/calorie_calculator_profile.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/calorie_goal_weekly_check_in_snapshot.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/settings/presentation/controllers/profile_training_edit_controller.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_sheet_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_accelerometer.dart';
import '../../../helpers/fake_local_notifications.dart';
import '../../diary/acceptance/acceptance_harness.dart';

export '../../diary/acceptance/acceptance_harness.dart';

/// The device key of the macro settings.
const macroSettingsKey = 'macro_goal_settings_v1';

/// The title of the sheet in German.
const sheetTitleDe = 'Nährwert-Verteilung';

/// Preview title in German.
const previewTitleDe = 'Vorschau Tagesziel';

/// The warning of N7, German.
const warningDe = 'Eiweiß und Fett übersteigen das Tages-Kalorienziel';

/// The three macros of the preview, in the order of N14.
enum Macro { fat, carbs, protein }

const _labels = <Macro, List<String>>{
  Macro.fat: ['Fett', 'Fat'],
  Macro.carbs: ['Kohlenhydrate', 'Kohlenh.', 'Carbs'],
  Macro.protein: ['Eiweiß', 'Protein'],
};

/// A preview value: whole grams and whole percent.
typedef MacroValue = ({int grams, int percent});

/// What the card "Vorschau Tagesziel" shows.
class Preview {
  /// Creates the reading.
  const new({required this.kcal, required this.macros});

  /// The kcal of the card (whole kcal), or null when no kcal shows.
  final int? kcal;

  /// Grams and percent by macro.
  final Map<Macro, MacroValue> macros;

  /// Fat, carbs, protein grams, like the tables of the criteria.
  List<int> get grams => [for (final m in Macro.values) macros[m]!.grams];

  /// Fat, carbs, protein percents.
  List<int> get percents => [for (final m in Macro.values) macros[m]!.percent];

  @override
  String toString() => 'Preview($kcal kcal, $macros)';
}

/// Builds the account's overrides, with the daily Verbrauch [tdee] gives
/// (no move at all by default) and [preferences] as the phone's storage when
/// given, and the overrides that the real Einstellungen page needs beyond the
/// diary account.
List<Override> accountOverrides(
  DiaryAcceptanceHarness account, {
  Future<Map<String, double>> Function()? tdee,
  AppPreferences? preferences,
}) {
  final extra = [
    localNotificationsProvider.overrideWithValue(FakeLocalNotifications()),
    appVersionProvider.overrideWith((ref) async => '1.1.0+2'),
  ];
  account.extraOverrides
    ..clear()
    ..addAll(extra);
  final all = account.overrides();
  // The diary harness lists the clock, then the phone's storage; its daily
  // Verbrauch is the last override before the extra ones. A provider cannot be
  // overridden twice, so these two are replaced in place.
  final tdeeIndex = all.length - extra.length - 1;
  return [
    all[0],
    if (preferences == null)
      all[1]
    else
      appPreferencesProvider.overrideWithValue(preferences),
    ...all.sublist(2, tdeeIndex),
    if (tdee == null)
      all[tdeeIndex]
    else
      goalTdeeOffsetsByDayProvider.overrideWith((ref) async {
        final settings = await ref.watch(calorieGoalControllerProvider.future);
        return GoalTdeeOffsets(settings: settings, byDay: await tdee());
      }),
    ...extra,
  ];
}

/// Pumps the diary of [account] in German (or [locale]) with the overrides of
/// [accountOverrides].
Future<void> pumpAccountDiary(
  WidgetTester tester,
  DiaryAcceptanceHarness account, {
  Locale locale = const Locale('de'),
  Future<Map<String, double>> Function()? tdee,
  AppPreferences? preferences,
}) async {
  tester.view
    ..physicalSize = const Size(1400, 4000)
    ..devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  FakeAccelerometer();
  final container = account.container = ProviderContainer(
    overrides: accountOverrides(account, tdee: tdee, preferences: preferences),
  );
  addTearDown(container.dispose);
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: account.navigatorKey,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: DiaryWithEditBar()),
      ),
    ),
  );
  await settle(tester);
  final l10n = AppLocalizations.of(
    tester.element(find.byType(Scaffold).first),
  )!;
  final later = find.text(l10n.caloriesWeeklyCheckInLaterAction);
  if (later.evaluate().isNotEmpty) {
    await tester.tap(later.last);
    await settle(tester);
  }
}

/// Stores [json] as the macro settings before the app starts: the user has
/// set these values earlier. No call: the device holds nothing (automatic).
Future<void> seedMacroSettings(
  DiaryAcceptanceHarness account,
  Map<String, dynamic> json,
) => account.preferences.setString(macroSettingsKey, jsonEncode(json));

/// The macro settings on the device as stored JSON, or null when nothing is
/// stored.
Future<Map<String, dynamic>?> storedMacroSettings(
  AppPreferences preferences,
) async {
  final raw = await preferences.getString(macroSettingsKey);
  if (raw == null || raw.isEmpty) return null;
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// Opens the diary, then Einstellungen over it (the same app, so what the
/// diary shows and what the sheet shows come from the same providers).
Future<void> openSettings(
  WidgetTester tester,
  DiaryAcceptanceHarness account, {
  Locale locale = const Locale('de'),
  Future<Map<String, double>> Function()? tdee,
  AppPreferences? preferences,
}) async {
  await pumpAccountDiary(
    tester,
    account,
    locale: locale,
    tdee: tdee,
    preferences: preferences,
  );
  await showSettingsPage(tester, account);
}

/// Pushes Einstellungen over what is open.
Future<void> showSettingsPage(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  await account.push(tester, const SettingsPage());
}

/// Taps the row "Nährwert-Ziele" and waits for the sheet.
Future<void> openSheet(WidgetTester tester) async {
  final row = find.byKey(SettingsPageKeys.macroGoalsTile);
  await tester.ensureVisible(row);
  await tester.pump();
  await tester.tap(row);
  await settle(tester);
  expect(
    find.byKey(SettingsMacroGoalsSheetKeys.saveButton),
    findsOneWidget,
    reason: 'a tap on the row "Nährwert-Ziele" opens the sheet',
  );
}

/// Whether the sheet is on the screen.
bool sheetIsOpen() =>
    find.byKey(SettingsMacroGoalsSheetKeys.saveButton).evaluate().isNotEmpty;

/// Closes the sheet without saving, with a tap on the barrier above it.
Future<void> closeSheetWithoutSaving(WidgetTester tester) async {
  await tester.tapAt(const Offset(280, 8));
  await settle(tester);
  expect(sheetIsOpen(), isFalse, reason: 'a tap outside closes the sheet');
}

/// Taps "Speichern".
Future<void> tapSave(WidgetTester tester) async {
  final save = find.byKey(SettingsMacroGoalsSheetKeys.saveButton);
  await tester.ensureVisible(save);
  await tester.pump();
  await tester.tap(save);
  await settle(tester);
}

/// Taps "Auf Empfehlung zurücksetzen".
Future<void> tapReset(WidgetTester tester) async {
  final reset = find.byKey(SettingsMacroGoalsSheetKeys.resetButton);
  await tester.ensureVisible(reset);
  await tester.pump();
  await tester.tap(reset);
  await settle(tester);
}

/// Taps the switch "Sportlich aktiv".
Future<void> tapSportSwitch(WidgetTester tester) async {
  final tile = find.byKey(SettingsMacroGoalsSheetKeys.sportActiveSwitch);
  await tester.ensureVisible(tile);
  await tester.pump();
  await tester.tap(tile);
  await settle(tester);
}

/// Whether the switch "Sportlich aktiv" shows on.
bool sportSwitchOn(WidgetTester tester) => tester
    .widget<Switch>(
      find.descendant(
        of: find.byKey(SettingsMacroGoalsSheetKeys.sportActiveSwitch),
        matching: find.byType(Switch),
      ),
    )
    .value;

/// The value of a slider (g/kg), the position of its thumb.
double sliderValue(WidgetTester tester, Key key) =>
    tester.widget<Slider>(find.byKey(key)).value;

/// The protein thumb.
double proteinThumb(WidgetTester tester) =>
    sliderValue(tester, SettingsMacroGoalsSheetKeys.proteinSlider);

/// The fat thumb.
double fatThumb(WidgetTester tester) =>
    sliderValue(tester, SettingsMacroGoalsSheetKeys.fatSlider);

/// Moves the thumb of [key] to [value] g/kg, the call that a drag makes.
Future<void> setSlider(WidgetTester tester, Key key, double value) async {
  final slider = tester.widget<Slider>(find.byKey(key));
  expect(slider.onChanged, isNotNull, reason: 'the slider can be moved');
  slider.onChanged!(value);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Moves the protein thumb to [value] g/kg.
Future<void> setProtein(WidgetTester tester, double value) =>
    setSlider(tester, SettingsMacroGoalsSheetKeys.proteinSlider, value);

/// Moves the fat thumb to [value] g/kg.
Future<void> setFat(WidgetTester tester, double value) =>
    setSlider(tester, SettingsMacroGoalsSheetKeys.fatSlider, value);

String _plain(Text text) => text.data ?? text.textSpan?.toPlainText() ?? '';

/// The texts under [element], in tree order.
List<String> textsUnder(Element element) {
  final texts = <String>[];
  void visit(Element e) {
    final widget = e.widget;
    if (widget is Text) texts.add(_plain(widget));
    e.visitChildren(visit);
  }

  visit(element);
  return texts;
}

bool _isLabel(String text, Macro macro) => _labels[macro]!.contains(text);

int _labelsUnder(Element element) {
  var count = 0;
  for (final text in textsUnder(element)) {
    for (final macro in Macro.values) {
      if (_isLabel(text, macro)) count += 1;
    }
  }
  return count;
}

/// The element of the sheet: the nearest ancestor of the save button that
/// holds the sheet's title.
Element sheetElement(WidgetTester tester, {String title = sheetTitleDe}) {
  final save = find.byKey(SettingsMacroGoalsSheetKeys.saveButton);
  expect(save, findsOneWidget, reason: 'the sheet is open');
  Element? found;
  save.evaluate().single.visitAncestorElements((ancestor) {
    if (textsUnder(ancestor).contains(title)) {
      found = ancestor;
      return false;
    }
    return true;
  });
  expect(found, isNotNull, reason: 'the sheet shows its title "$title"');
  return found!;
}

/// The texts of the whole sheet.
List<String> sheetTexts(WidgetTester tester, {String title = sheetTitleDe}) =>
    textsUnder(sheetElement(tester, title: title));

/// The card of the preview: the nearest ancestor of its title that holds the
/// three macro labels.
Element previewElement(WidgetTester tester, {String title = previewTitleDe}) {
  final titleFinder = find.text(title);
  expect(
    titleFinder,
    findsOneWidget,
    reason: 'the sheet shows the card "$title"',
  );
  Element? found;
  titleFinder.evaluate().single.visitAncestorElements((ancestor) {
    if (_labelsUnder(ancestor) >= 3) {
      found = ancestor;
      return false;
    }
    return true;
  });
  expect(found, isNotNull, reason: 'the card "$title" lists the three macros');
  return found!;
}

/// All texts of the card of the preview.
List<String> previewTexts(
  WidgetTester tester, {
  String title = previewTitleDe,
}) => textsUnder(previewElement(tester, title: title));

int _whole(String digits) => int.parse(digits.replaceAll(RegExp('[.,]'), ''));

/// What the card "Vorschau Tagesziel" shows: its kcal and, for each macro, the
/// grams and the percent. Lenient about the way a number is written (N15 is
/// strict about it, every other criterion is not).
Preview readPreview(WidgetTester tester, {String title = previewTitleDe}) {
  final card = previewElement(tester, title: title);
  final macros = <Macro, MacroValue>{};
  for (final macro in Macro.values) {
    Element? label;
    void find0(Element e) {
      if (label != null) return;
      final widget = e.widget;
      if (widget is Text && _isLabel(_plain(widget), macro)) {
        label = e;
        return;
      }
      e.visitChildren(find0);
    }

    find0(card);
    expect(label, isNotNull, reason: 'the preview names ${macro.name}');
    var column = label!;
    label!.visitAncestorElements((ancestor) {
      if (identical(ancestor, card) || _labelsUnder(ancestor) > 1) {
        return false;
      }
      column = ancestor;
      return true;
    });
    final text = textsUnder(column).join(' ');
    final grams = RegExp(r'(\d[\d.,]*)\s*g(?![/\w])').firstMatch(text);
    final percent = RegExp(r'(\d+)\s*%').firstMatch(text);
    expect(grams, isNotNull, reason: 'grams of ${macro.name} in "$text"');
    expect(percent, isNotNull, reason: 'percent of ${macro.name} in "$text"');
    macros[macro] = (
      grams: _whole(grams!.group(1)!),
      percent: _whole(percent!.group(1)!),
    );
  }
  final all = textsUnder(card).join(' · ');
  final kcal = RegExp(r'(\d[\d.,]*)\s*kcal').firstMatch(all);
  return Preview(
    kcal: kcal == null ? null : _whole(kcal.group(1)!),
    macros: macros,
  );
}

/// Whether the warning of N7 shows in the sheet.
bool warningShows(WidgetTester tester, {String text = warningDe}) =>
    sheetTexts(tester).contains(text);

/// The text of the card of [slider] (its title, grams and g/kg), joined.
String sliderCardText(WidgetTester tester, Key slider) {
  final element = find.byKey(slider).evaluate().single;
  String? found;
  element.visitAncestorElements((ancestor) {
    final text = textsUnder(ancestor).join(' ');
    if (text.contains('g/kg')) {
      found = text;
      return false;
    }
    return true;
  });
  expect(found, isNotNull, reason: 'the card of $slider shows its g/kg');
  return found!;
}

/// The g/kg beside the grams of [slider], as the text says it (for example
/// "0,8").
String gramsPerKgText(WidgetTester tester, Key slider) {
  final match = RegExp(r'(\d+[.,]?\d*)\s*g/kg')
      .firstMatch(sliderCardText(tester, slider));
  expect(match, isNotNull, reason: 'a g/kg text beside the grams');
  return match!.group(1)!;
}

/// The grams beside the slider [slider], whole.
int gramsBesideSlider(WidgetTester tester, Key slider) {
  final match = RegExp(r'(\d[\d.,]*)\s*g(?![/\w])')
      .firstMatch(sliderCardText(tester, slider));
  expect(match, isNotNull, reason: 'grams beside the slider');
  return _whole(match!.group(1)!);
}

/// "1.234" -> 1234 and "2,480" -> 2480.
int wholeNumber(String digits) => _whole(digits);

/// The kcal of the row of the diary details with label [label], or null.
int? _rowValue(WidgetTester tester, String label) {
  final labelFinder = find.text(label);
  if (labelFinder.evaluate().isEmpty) return null;
  Element? row;
  labelFinder.evaluate().first.visitAncestorElements((ancestor) {
    if (ancestor.widget is Row) {
      row = ancestor;
      return false;
    }
    return true;
  });
  final text = textsUnder(row!).join(' ');
  final match = RegExp(r'(\d[\d.,]*)\s*kcal').firstMatch(text);
  expect(match, isNotNull, reason: 'a kcal value in the row "$text"');
  return _whole(match!.group(1)!);
}

/// Opens the diary's "Tagesbudget-Details" (the budget card's details, then
/// "Alle Tage") and reads the rows of today. The details stay open.
Future<Map<String, int?>> readDiaryRows(
  WidgetTester tester,
  List<String> labels,
) async {
  return {for (final label in labels) label: _rowValue(tester, label)};
}

/// The sort position of [macro]'s label in the preview: by line, then by
/// column.
Offset previewLabelPosition(WidgetTester tester, Macro macro) {
  final card = previewElement(tester);
  Element? label;
  void visit(Element e) {
    if (label != null) return;
    final widget = e.widget;
    if (widget is Text && _isLabel(_plain(widget), macro)) {
      label = e;
      return;
    }
    e.visitChildren(visit);
  }

  visit(card);
  final box = label!.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero);
}

/// Whether [a] is read before [b]: higher up, or on the same line further
/// left.
bool readsBefore(Offset a, Offset b) =>
    a.dy < b.dy - 1 || ((a.dy - b.dy).abs() <= 1 && a.dx < b.dx);

/// What the diary's "Tagesbudget-Details" show for today: the row „Basisziel
/// (Wochenschnitt)“ (null when it does not show) and the row „Basis-Tagesziel“.
typedef DiaryRows = ({int? average, int? base});

/// Opens the diary's budget details and the sheet "Tagesbudget-Details",
/// reads today's rows and closes the sheet again. The diary must be the page
/// in front.
Future<DiaryRows> readDiaryBaseRows(WidgetTester tester) async {
  await toggleDetails(tester);
  final link = find.byKey(DiaryBudgetCardKeys.allDaysLink);
  if (link.evaluate().isEmpty) {
    // Practice days of a goal that has not started have no "Alle Tage": the
    // budget card counts against the goal of the day, "eaten / goal kcal".
    final total = textUnder(tester, find.byKey(DiaryBudgetCardKeys.kcalTotal));
    final goal = RegExp(r'/\s*(\d[\d.,]*)\s*kcal').firstMatch(total);
    expect(goal, isNotNull, reason: 'the budget card shows its goal: "$total"');
    await toggleDetails(tester);
    return (average: null, base: _whole(goal!.group(1)!));
  }
  await tester.ensureVisible(link);
  await tester.pump();
  await tester.tap(link);
  await settle(tester);
  final rows = await readDiaryRows(tester, [
    'Basisziel (Wochenschnitt)',
    'Basis-Tagesziel',
  ]);
  await tester.tapAt(const Offset(280, 8));
  await settle(tester);
  await toggleDetails(tester);
  return (
    average: rows['Basisziel (Wochenschnitt)'],
    base: rows['Basis-Tagesziel'],
  );
}

/// The base goal of today as the diary shows it, by the definition of the
/// criteria: the weekly average when that row shows, else the base row.
int diaryBase(DiaryRows rows) => (rows.average ?? rows.base)!;

/// The goal that is stored for today without the daily Verbrauch (what the
/// sheet showed before #1064).
double? storedGoal(DiaryAcceptanceHarness account) =>
    account.container.read(calorieGoalControllerProvider).value?.dailyKcalGoal;

/// The targets of today that the diary's budget card shows (the part after
/// the "/" of "eaten / target g"), whole grams. Opens the details when they
/// are closed.
Future<Map<Macro, int>> diaryMacroTargets(WidgetTester tester) async {
  final found = find.byKey(
    DiaryBudgetCardKeys.macroTotal(DiaryBudgetMacroKind.fat),
  );
  if (found.evaluate().isEmpty) {
    await toggleDetails(tester);
  }
  int target(DiaryBudgetMacroKind kind) {
    final text = textUnder(
      tester,
      find.byKey(DiaryBudgetCardKeys.macroTotal(kind)),
    );
    final match = RegExp(r'/\s*(\d[\d.,]*)\s*g').firstMatch(text);
    expect(
      match,
      isNotNull,
      reason: 'the diary shows "eaten / target g": "$text"',
    );
    return _whole(match!.group(1)!);
  }

  return {
    Macro.fat: target(DiaryBudgetMacroKind.fat),
    Macro.carbs: target(DiaryBudgetMacroKind.carbs),
    Macro.protein: target(DiaryBudgetMacroKind.protein),
  };
}

/// Opens the sheet of an account with the base goal [goalKcal] (80 kg at
/// 180 cm, no training days) in which the macro settings [seed] are stored
/// before the app starts (nothing stored: protein and fat are automatic).
Future<DiaryAcceptanceHarness> openSheetFor(
  WidgetTester tester, {
  required double goalKcal,
  Map<String, dynamic>? seed,
  Locale locale = const Locale('de'),
  CalorieGoalMode goalMode = CalorieGoalMode.lose,
}) async {
  final account = DiaryAcceptanceHarness(
    now: morningOf(runDay(0)),
    goalKcal: goalKcal,
    goalMode: goalMode,
  );
  if (seed != null) await seedMacroSettings(account, seed);
  await openSettings(tester, account, locale: locale);
  await openSheet(tester);
  return account;
}

CalorieGoalController _goals(DiaryAcceptanceHarness account) =>
    account.container.read(calorieGoalControllerProvider.notifier);

/// Keeps the goal controller alive while a flow saves through it.
ProviderSubscription<AsyncValue<CalorieGoalSettings>> _holdGoals(
  DiaryAcceptanceHarness account,
) => account.container.listen(calorieGoalControllerProvider, (_, _) {});

/// The training weekdays of the profile that the goal settings hold now.
List<int> profileWeekdays(DiaryAcceptanceHarness account) => account.container
    .read(calorieGoalControllerProvider)
    .value!
    .calculatorProfile!
    .trainingWeekdays;

/// The Kalorienrechner and the Einführung save a profile with [weekdays] (1 =
/// Monday) through their one save entry, `saveCalculatedGoal`, starting today.
Future<void> saveProfileWithTrainingWeekdays(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
  List<int> weekdays,
) async {
  final hold = _holdGoals(account);
  final profile = account.container
      .read(calorieGoalControllerProvider)
      .value!
      .calculatorProfile!
      .copyWith(trainingWeekdays: weekdays);
  final saved = await tester.runAsync(
    () => _goals(account).saveCalculatedGoal(
      profile,
      goalStartDate: account.container.read(clockProvider)(),
    ),
  );
  hold.close();
  await settle(tester);
  expect(saved, isTrue, reason: 'fixture: the profile was saved');
  expect(
    profileWeekdays(account),
    weekdays,
    reason: 'fixture: the profile now has these training weekdays',
  );
}

/// The weekly check-in accepts a new goal of [kcal] (the profile and its
/// training days stay), through `saveWeeklyCheckInGoal`.
Future<void> acceptWeeklyCheckIn(
  WidgetTester tester,
  DiaryAcceptanceHarness account, {
  double kcal = 1650,
}) async {
  final hold = _holdGoals(account);
  final today = account.container.read(clockProvider)();
  final saved = await tester.runAsync(
    () => _goals(account).saveWeeklyCheckInGoal(
      completedAt: today,
      dailyKcalGoal: kcal,
      weeklyCheckInSnapshot: CalorieGoalWeeklyCheckInSnapshot(
        windowStartDate: today.subtract(const Duration(days: 7)),
        windowEndDate: today.subtract(const Duration(days: 1)),
        trendWeightChangePerDay: -0.05,
        lowConfidence: false,
        measuredTdeeKcal: 2100,
        calculatedTdeeKcal: 2100,
        baseGoalKcal: kcal,
      ),
    ),
  );
  hold.close();
  await settle(tester);
  expect(saved, isTrue, reason: 'fixture: the check-in goal was saved');
}

/// „Berechneter Verbrauch: Ziel neu berechnen“ saves a new goal, through
/// `saveLearnedTdeeGoalWithResult` as that sheet calls it.
Future<void> recalculateFromVerbrauch(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
) async {
  // The sheet offers the new goal only from a learned TDEE; the check-in that
  // learned it comes first, as in the app.
  await acceptWeeklyCheckIn(tester, account);
  final hold = _holdGoals(account);
  final today = account.container.read(clockProvider)();
  final result = await tester.runAsync(
    () => _goals(account).saveLearnedTdeeGoalWithResult(
      goalMode: CalorieGoalMode.lose,
      goalSpeedKgPerWeek: 0.5,
      targetWeightKg: 70,
      goalStartDate: today,
      startWeightKg: 80,
      archiveCurrentGoal: true,
    ),
  );
  hold.close();
  await settle(tester);
  expect(result?.saved, isTrue, reason: 'fixture: the new goal was saved');
}

/// The page "Profil" saves [days] as the training days of the current run,
/// through its edit controller.
Future<void> editProfileTrainingDays(
  WidgetTester tester,
  DiaryAcceptanceHarness account,
  Set<DateTime> days,
) async {
  final provider = profileTrainingEditControllerProvider;
  final hold = account.container.listen(provider, (_, _) {});
  account.container.read(provider.notifier).setTrainingDays(days);
  final saved = await tester.runAsync(
    () => account.container.read(provider.notifier).save(),
  );
  hold.close();
  await settle(tester);
  expect(saved, isTrue, reason: 'fixture: the training days were saved');
}

/// Opens the sheet again after it was closed (Einstellungen stays in front).
Future<void> reopenSheet(WidgetTester tester) => openSheet(tester);
