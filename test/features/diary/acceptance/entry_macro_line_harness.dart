// Shared setup of the acceptance tests for the entry macro line in columns and
// the count badge (#1015, step 1; criteria L1 ff. in
// lib/features/diary/CRITERIA.md). The expectations live in the test files;
// this file only drives the diary's meal groups and reads what they draw, so
// that the tests do not depend on how the builder builds the line (one text,
// several texts, a table): everything is read from the painted text, its
// position and its colour.
//
// The one seam the tests need from the builder: every thin vertical line
// inside a macro line (L4) carries [EntryMacroLineKeys.firstSeparator] (between
// E and K) or [EntryMacroLineKeys.secondSeparator] (between K and F). The key
// sits on the line itself, a box whose width is the line's width. Two keys,
// because two siblings in one Row may not share a key.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Keys the builder gives to the widgets named here (L4).
abstract final class EntryMacroLineKeys {
  /// The thin vertical line between the E column and the K column.
  static const firstSeparator = ValueKey<String>(
    'diary-entry-macro-separator-1',
  );

  /// The thin vertical line between the K column and the F column.
  static const secondSeparator = ValueKey<String>(
    'diary-entry-macro-separator-2',
  );
}

/// An eaten entry with the macros the criteria name.
DiaryMealEntry eaten(
  String id,
  String name, {
  required double protein,
  required double carbs,
  required double fat,
  MealType meal = MealType.lunch,
  double kcal = 500,
  double? amount,
  ConsumedUnit unit = ConsumedUnit.grams,
  double? portionAmount,
  String? portionLabel,
  List<CalorieEntryBundleComponentLike>? foods,
}) {
  return DiaryMealEntry(
    id: id,
    mealType: meal,
    name: name,
    totalKcal: kcal,
    totalProtein: protein,
    totalCarbs: carbs,
    totalFat: fat,
    consumedAmount: amount,
    consumedUnit: amount == null ? null : unit,
    portionAmount: portionAmount,
    portionLabel: portionLabel,
    combinedFoods: foods?.map((food) => food.toComponent()).toList(),
  );
}

/// Pumps the given meal sections one under the other.
Future<void> pumpMeals(
  WidgetTester tester,
  List<DiaryMealSection> sections, {
  Locale locale = const Locale('de'),
  ThemeData? theme,
  bool withAcceptButton = false,
  Map<String, String> planPortionTexts = const {},
}) async {
  tester.view.physicalSize = const Size(600, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? AppTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              for (final section in sections)
                DiaryMealGroup(
                  section: section,
                  targetKcal: 900,
                  onTapEntry: (_) {},
                  onTapPlan: (_) {},
                  onAcceptPlan: withAcceptButton ? (_) {} : null,
                  planPortionTexts: planPortionTexts,
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// One meal section.
DiaryMealSection meal(
  MealType type, {
  List<DiaryMealEntry> entries = const [],
  List<DiaryMealEntry> planned = const [],
}) {
  return DiaryMealSection(
    mealType: type,
    entries: entries,
    plannedEntries: planned,
    countsPlans: false,
    totalKcal: entries.fold<double>(0, (sum, e) => sum + e.totalKcal),
  );
}

/// The row of an entry. A merged row shares the id of its first entry with
/// the first single entry under it, so the first match is the row itself.
Finder entryRow(String id) => find.byKey(DiaryMealsSectionKeys.entryTile(id));

/// The row of a plan.
Finder plannedRow(String id) =>
    find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));

/// A word or a number drawn in a text, with where and in which colour.
class Tok {
  /// Creates a token.
  const new(this.text, this.rect, this.color, this.wholeText);

  /// The word (letters) or the number (digits).
  final String text;

  /// Where it is drawn, in the screen's coordinates.
  final Rect rect;

  /// Its colour.
  final Color? color;

  /// The whole text it belongs to.
  final String wholeText;

  @override
  String toString() => text;
}

Color? _colorAt(InlineSpan root, int offset) {
  Color? result;
  var position = 0;
  void walk(InlineSpan span, Color? inherited) {
    if (span is! TextSpan) {
      position += 1;
      return;
    }
    final color = span.style?.color ?? inherited;
    final text = span.text;
    if (text != null) {
      if (offset >= position && offset < position + text.length) {
        result = color;
      }
      position += text.length;
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, color);
    }
  }

  walk(root, null);
  return result;
}

/// Every word and number drawn under [scope], in the order of the tree.
List<Tok> tokensIn(WidgetTester tester, Finder scope) {
  final tokens = <Tok>[];
  final texts = find.descendant(of: scope, matching: find.byType(RichText));
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph) continue;
    final plain = paragraph.text.toPlainText();
    for (final match in RegExp(
      r'\d+|\p{L}+',
      unicode: true,
    ).allMatches(plain)) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: match.start, extentOffset: match.end),
      );
      if (boxes.isEmpty) continue;
      Rect? rect;
      for (final box in boxes) {
        final origin = paragraph.localToGlobal(Offset(box.left, box.top));
        final one = Rect.fromLTWH(
          origin.dx,
          origin.dy,
          box.right - box.left,
          box.bottom - box.top,
        );
        rect = rect == null ? one : rect.expandToInclude(one);
      }
      tokens.add(
        Tok(
          match.group(0)!,
          rect!,
          _colorAt(paragraph.text, match.start),
          plain,
        ),
      );
    }
  }
  return tokens;
}

/// The whole texts drawn under [scope] with their rectangles, in tree order.
List<(String, Rect)> textsIn(WidgetTester tester, Finder scope) {
  final result = <(String, Rect)>[];
  final texts = find.descendant(of: scope, matching: find.byType(RichText));
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph) continue;
    final plain = paragraph.text.toPlainText();
    if (plain.isEmpty) continue;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: plain.length),
    );
    Rect? rect;
    for (final box in boxes) {
      final origin = paragraph.localToGlobal(Offset(box.left, box.top));
      final one = Rect.fromLTWH(
        origin.dx,
        origin.dy,
        box.right - box.left,
        box.bottom - box.top,
      );
      rect = rect == null ? one : rect.expandToInclude(one);
    }
    if (rect != null) result.add((plain, rect));
  }
  return result;
}

/// One macro line as drawn: three letters with their numbers.
class MacroLine {
  /// Creates a line from its tokens.
  const new(this.tokens, this.next);

  /// Letter, number, letter, number, letter, number.
  final List<Tok> tokens;

  /// The word or number drawn right after the line, if any.
  final Tok? next;

  /// First letter.
  Tok get firstLetter => tokens[0];

  /// Protein number.
  Tok get firstNumber => tokens[1];

  /// Second letter.
  Tok get secondLetter => tokens[2];

  /// Carbs number.
  Tok get secondNumber => tokens[3];

  /// Third letter.
  Tok get thirdLetter => tokens[4];

  /// Fat number.
  Tok get thirdNumber => tokens[5];

  /// The three whole numbers.
  List<int> get values => [
    int.parse(firstNumber.text),
    int.parse(secondNumber.text),
    int.parse(thirdNumber.text),
  ];

  /// The three letters.
  List<String> get letters => [
    firstLetter.text,
    secondLetter.text,
    thirdLetter.text,
  ];
}

bool _isNumber(Tok token) => RegExp(r'^\d+$').hasMatch(token.text);

/// The macro lines among [tokens]: a run "letter number letter number letter
/// number" with the letters [letters].
List<MacroLine> macroLinesIn(List<Tok> tokens, List<String> letters) {
  final lines = <MacroLine>[];
  for (var i = 0; i + 5 < tokens.length; i += 1) {
    final run = tokens.sublist(i, i + 6);
    if (run[0].text == letters[0] &&
        _isNumber(run[1]) &&
        run[2].text == letters[1] &&
        _isNumber(run[3]) &&
        run[4].text == letters[2] &&
        _isNumber(run[5])) {
      lines.add(MacroLine(run, i + 6 < tokens.length ? tokens[i + 6] : null));
      i += 5;
    }
  }
  return lines;
}

/// Macro lines in German: E K F.
List<MacroLine> germanLinesIn(WidgetTester tester, Finder scope) =>
    macroLinesIn(tokensIn(tester, scope), const ['E', 'K', 'F']);

/// The rectangles of the thin lines under [scope], in the order of the tree.
List<Rect> separatorsIn(WidgetTester tester, Finder scope) {
  final finder = find.descendant(
    of: scope,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget.key == EntryMacroLineKeys.firstSeparator ||
          widget.key == EntryMacroLineKeys.secondSeparator,
    ),
  );
  return [
    for (var i = 0; i < finder.evaluate().length; i += 1)
      tester.getRect(finder.at(i)),
  ];
}

/// The rectangles of the icons under [scope].
List<Rect> iconsIn(WidgetTester tester, Finder scope) {
  final finder = find.descendant(of: scope, matching: find.byType(Icon));
  return [
    for (var i = 0; i < finder.evaluate().length; i += 1)
      tester.getRect(finder.at(i)),
  ];
}

/// The right edge of the word "kcal" in the row [scope].
double kcalRight(WidgetTester tester, Finder scope) {
  final tokens = tokensIn(tester, scope).where((t) => t.text == 'kcal');
  expect(tokens, hasLength(1), reason: 'one "kcal" in the row');
  return tokens.single.rect.right;
}

/// The rectangle of the name drawn in [scope] (the text that equals [name]).
Rect nameRect(WidgetTester tester, Finder scope, String name) {
  final matches = textsIn(tester, scope).where((t) => t.$1 == name);
  expect(matches, isNotEmpty, reason: 'the name "$name" in the row');
  return matches.first.$2;
}

/// Readable dump for failure messages.
String dump(List<Tok> tokens) => tokens.map((t) => t.text).join(' ');

/// A food of a several-food entry.
class CalorieEntryBundleComponentLike {
  /// Creates a food.
  const new(
    this.name, {
    required this.protein,
    required this.carbs,
    required this.fat,
    this.kcal = 100,
  });

  /// Name.
  final String name;

  /// Protein in grams.
  final double protein;

  /// Carbs in grams.
  final double carbs;

  /// Fat in grams.
  final double fat;

  /// Kcal.
  final double kcal;

  /// The domain object.
  CalorieEntryBundleComponent toComponent() => CalorieEntryBundleComponent(
    name: name,
    amountLabel: '50 g',
    totalKcal: kcal,
    totalProtein: protein,
    totalCarbs: carbs,
    totalFat: fat,
  );
}

/// The height of the letter E of the first macro line under [row] as painted,
/// with every scale between its paragraph and the screen counted.
double paintedMacroLetterHeight(WidgetTester tester, Finder row) {
  final letter = germanLinesIn(tester, row).first.firstLetter;
  for (final element
      in find.descendant(of: row, matching: find.byType(RichText)).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph) continue;
    if (paragraph.text.toPlainText() != letter.wholeText) continue;
    return letter.rect.height * paragraph.getTransformTo(null).entry(1, 1);
  }
  fail('the paragraph of the macro line was not found');
}
