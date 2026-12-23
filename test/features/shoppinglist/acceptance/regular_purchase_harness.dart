// Harness of the window "Regelmäßig kaufen" (K139, K140 of
// lib/features/shoppinglist/CRITERIA.md). It drives only what the user sees:
// German texts, taps, semantics labels. Assumed semantics labels (the l10n
// agent adds them): "Ein Tag weniger", "Ein Tag mehr", "Anzahl der Tage" (the
// number between them; it can be tapped and typed). The amount buttons are
// found as the plus and minus of the row "Wie viel?".
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';

/// Today in K139: Wednesday, 23 December 2026. The window must take it from
/// the clock of the app, not from the real time.
final regularToday = DateTime(2026, 12, 23, 10);

/// The four picks of "Wie oft?".
const regularPicks = ['Jede Woche', 'Alle 2 Wochen', 'Alle 4 Wochen', 'Andere'];

/// The window "Regelmäßig kaufen": the sheet that holds "Wie oft?".
Finder get regularWindow => find.ancestor(
  of: find.text('Wie oft?'),
  matching: find.byType(BottomSheet),
);

Finder inWindow(Finder matching) =>
    find.descendant(of: regularWindow, matching: matching);

/// Opens the page with [stored], opens the details of [name] and taps the row
/// "Regelmäßig kaufen". Semantics are on.
Future<ShoppingAcceptance> openRegularWindow(
  WidgetTester tester,
  List<Map<String, dynamic>> stored, {
  String name = 'Butter',
  double width = 390,
  double height = 844,
  double textScale = 1,
}) async {
  final app = await pumpListPage(
    tester,
    stored: stored,
    now: regularToday,
    width: width,
    height: height,
    textScale: textScale,
  );
  await openEntrySheet(tester, name);
  await tapRegularRow(tester);
  expect(
    regularWindow,
    findsOneWidget,
    reason:
        'a tap on the row "Regelmäßig kaufen" opens the window with '
        '"Wie oft?"',
  );
  return app;
}

/// Taps the row "Regelmäßig kaufen" in the details sheet.
Future<void> tapRegularRow(WidgetTester tester) async {
  final row = find
      .descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Regelmäßig kaufen'),
      )
      .first;
  await tapAndSettle(tester, row);
}

/// All words of the window as tokens, from its paragraphs.
List<String> windowTokens(WidgetTester tester) =>
    paragraphTexts(tester, regularWindow).join(' ').split(RegExp(r'\s+'));

Future<void> tapPick(WidgetTester tester, String pick) =>
    tapAndSettle(tester, inWindow(find.text(pick)));

// ------------------------------------------------------------- the days row

Finder get daysNumber =>
    inWindow(find.bySemanticsLabel(RegExp('Anzahl der Tage')));

/// The number of days the row "Alle − n + Tage" shows, or null.
int? daysShown(WidgetTester tester) {
  if (daysNumber.evaluate().isEmpty) return null;
  final node = tester.getSemantics(daysNumber.first);
  final text = '${node.label} ${node.value}';
  final match = RegExp(r'\d+').firstMatch(text);
  return match == null ? null : int.parse(match.group(0)!);
}

Future<void> tapDaysMore(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(inWindow(find.bySemanticsLabel('Ein Tag mehr')).first);
    await settle(tester);
  }
}

Future<void> tapDaysLess(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(inWindow(find.bySemanticsLabel('Ein Tag weniger')).first);
    await settle(tester);
  }
}

/// Taps the number of days, types [text] and leaves the field. [shown] is the
/// number that must already stand there while the field still has the focus,
/// with the cursor behind it.
Future<void> typeDays(WidgetTester tester, String text, {String? shown}) async {
  await tester.tap(daysNumber.first);
  await settle(tester);
  final field = inWindow(find.byType(EditableText));
  expect(field, findsOneWidget, reason: 'a tap on the number lets me type');
  await tester.enterText(field, text);
  await settle(tester);
  if (shown != null) {
    final typed = tester.widget<EditableText>(field);
    expect(typed.focusNode.hasFocus, isTrue);
    expect(typed.controller.text, shown, reason: 'shown while typing');
    expect(
      typed.controller.selection,
      TextSelection.collapsed(offset: shown.length),
    );
  }
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await settle(tester);
  await tester.tap(inWindow(find.text('Wie oft?')));
  await settle(tester);
}

// ---------------------------------------------------------- the amount row

Offset _centerOf(Element element) {
  final box = element.renderObject! as RenderBox;
  return box.localToGlobal(box.size.center(Offset.zero));
}

/// The vertical middle of the label "Wie viel?".
double _amountRowY(WidgetTester tester) =>
    tester.getCenter(inWindow(find.text('Wie viel?'))).dy;

bool _isStepper(Widget widget, Set<IconData> icons, Set<String> chars) =>
    (widget is Icon && icons.contains(widget.icon)) ||
    (widget is Text && chars.contains((widget.data ?? '').trim()));

Future<void> _tapStepper(
  WidgetTester tester,
  Set<IconData> icons,
  Set<String> chars,
) async {
  final y = _amountRowY(tester);
  final hits = inWindow(
    find.byWidgetPredicate((widget) => _isStepper(widget, icons, chars)),
  ).evaluate().map(_centerOf).where((c) => (c.dy - y).abs() < 30).toList();
  expect(hits, isNotEmpty, reason: 'the row "Wie viel?" has that button');
  await tester.tapAt(hits.first);
  await settle(tester);
}

Future<void> tapAmountMore(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await _tapStepper(tester, plusIcons, {'+'});
  }
}

Future<void> tapAmountLess(WidgetTester tester, [int times = 1]) async {
  for (var i = 0; i < times; i++) {
    await _tapStepper(
      tester,
      {
        Icons.remove,
        Icons.remove_rounded,
        Icons.remove_circle_outline,
        Icons.remove_circle_outline_rounded,
      },
      {'−', '-', '–'},
    );
  }
}

/// The amount shown in the row "Wie viel?", or null.
int? amountShown(WidgetTester tester) {
  final y = _amountRowY(tester);
  for (final element in inWindow(find.byType(RichText)).evaluate()) {
    final render = element.renderObject;
    if (render is! RenderParagraph) continue;
    final words = plainWords(render.text.toPlainText()).trim();
    final center = _centerOf(element);
    if ((center.dy - y).abs() < 30 && RegExp(r'^\d+$').hasMatch(words)) {
      return int.parse(words);
    }
  }
  return null;
}

// ------------------------------------------------------------------ the date

final _dateWords = RegExp(r'^(Mo|Di|Mi|Do|Fr|Sa|So)\.?, \d{1,2}\. \S+$');

/// The date of "Zum ersten Mal" as shown ("Mi, 30. Dez."), or null.
String? dateShown(WidgetTester tester) {
  for (final words in paragraphTexts(tester, regularWindow)) {
    if (_dateWords.hasMatch(words)) return words;
  }
  return null;
}

Future<void> tapDate(WidgetTester tester) =>
    tapAndSettle(tester, inWindow(find.text('Zum ersten Mal')));

/// Picks [day] of the month after the one the picker opens in.
Future<void> pickDayNextMonth(WidgetTester tester, String day) async {
  await tester.tap(find.byTooltip('Nächster Monat'));
  await settle(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(CalendarDatePicker),
      matching: find.text(day),
    ),
  );
  await settle(tester);
  await tester.tap(find.text('OK'));
  await settle(tester);
}

/// Picks [day] of the month the picker opens in.
Future<void> pickDay(WidgetTester tester, String day) async {
  await tester.tap(
    find.descendant(
      of: find.byType(CalendarDatePicker),
      matching: find.text(day),
    ),
  );
  await settle(tester);
  await tester.tap(find.text('OK'));
  await settle(tester);
}

// ------------------------------------------------------------------- saving

/// Taps "Speichern" and returns the stored entry [name].
Future<ShoppingListItem> saveAndRead(
  WidgetTester tester,
  ShoppingAcceptance app, {
  String name = 'Butter',
}) async {
  await tapAndSettle(tester, inWindow(find.text('Speichern')));
  return (await app.storedNamed(name))!;
}

/// Whether [a] and [b] are the same calendar day.
bool sameDay(DateTime? a, DateTime b) =>
    a != null && a.year == b.year && a.month == b.month && a.day == b.day;

// -------------------------------------------------------------- the picks

/// What is painted inside a chip-like surface around [label] and just
/// outside it, read from the picture of the screen (what the user sees). The
/// surface is the biggest ancestor of the label that is about as big as a
/// chip. Needs a phone with a pixel ratio of 1.
Future<({Color inside, Color outside})> paintedAround(
  WidgetTester tester,
  Finder label,
) async {
  final element = label.evaluate().first;
  final labelBox = element.renderObject! as RenderBox;
  Rect? surface;
  element.visitAncestorElements((ancestor) {
    final render = ancestor.renderObject;
    if (render is RenderBox && render.hasSize) {
      if (render.size.height > 56 ||
          render.size.width > labelBox.size.width + 96) {
        return false;
      }
      surface = render.localToGlobal(Offset.zero) & render.size;
    }
    return true;
  });
  final rect = surface ?? tester.getRect(label);
  final inside = await _pixelAt(tester, Offset(rect.left + 8, rect.center.dy));
  final outside = await _pixelAt(tester, Offset(rect.left - 3, rect.center.dy));
  return (inside: inside, outside: outside);
}

Future<Color> _pixelAt(WidgetTester tester, Offset at) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final bytes = await tester.runAsync(() async {
    final image = await layer.toImage(
      Rect.fromLTWH(at.dx.floorToDouble(), at.dy.floorToDouble(), 1, 1),
    );
    final data = await image.toByteData();
    image.dispose();
    return data!;
  });
  return Color.fromARGB(
    bytes!.getUint8(3),
    bytes.getUint8(0),
    bytes.getUint8(1),
    bytes.getUint8(2),
  );
}

/// The picks that are filled differently from the other three: the marked
/// ones.
Future<List<String>> markedPicks(WidgetTester tester) async {
  final fills = <String, Color>{};
  for (final pick in regularPicks) {
    fills[pick] = (await paintedAround(
      tester,
      inWindow(find.text(pick)),
    )).inside;
  }
  return [
    for (final pick in regularPicks)
      if (fills.values.where((c) => c == fills[pick]).length == 1) pick,
  ];
}

/// What the window draws as a field with only a line under its text.
List<String> underlinedThings(WidgetTester tester) {
  final found = <String>[];
  for (final element in inWindow(find.byType(InputDecorator)).evaluate()) {
    final decorator = element.widget as InputDecorator;
    final theme = Theme.of(element).inputDecorationTheme;
    final decoration = decorator.decoration;
    final focused = decorator.isFocused;
    final border =
        (focused
            ? (decoration.focusedBorder ?? theme.focusedBorder)
            : (decoration.enabledBorder ?? theme.enabledBorder)) ??
        decoration.border ??
        theme.border;
    if (border == null || border is UnderlineInputBorder) {
      found.add('a text field with only a line under it');
    }
  }
  for (final element in inWindow(find.byType(DecoratedBox)).evaluate()) {
    final decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is BoxDecoration && decoration.border is Border) {
      final b = decoration.border! as Border;
      bool has(BorderSide s) => s.style != BorderStyle.none && s.width > 0;
      if (has(b.bottom) && !has(b.top) && !has(b.left) && !has(b.right)) {
        found.add('a box with only a line at the bottom');
      }
    }
  }
  for (final element in inWindow(find.byType(RichText)).evaluate()) {
    final span = (element.widget as RichText).text;
    var underlined = false;
    span.visitChildren((child) {
      if (child is TextSpan &&
          (child.style?.decoration?.contains(TextDecoration.underline) ??
              false)) {
        underlined = true;
      }
      return true;
    });
    if (underlined) found.add('an underlined text "${span.toPlainText()}"');
  }
  return found;
}
