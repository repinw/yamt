// B8 (Look) of lib/core/theme/CRITERIA.md (to be added by `criteria`; user
// 2026-12-17, "A: ganz zeigen"): the macro line wraps only between its " · "
// groups. "120 kcal", "≈ 120 kcal", "E 3", "K 12" and "F 4" each stay whole,
// so "120 / kcal", "K / 12" and "· K" at the end of a line never show.
//
// Red for the right reason today: the kcal, the letter and the number are
// separated by plain spaces, so a narrow line breaks inside a group.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_macro_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/look_text_checks.dart' hide macroGroups;

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  required double scale,
  String? kcalText,
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: AppMacroLine(
              kcal: 120,
              protein: 3.4,
              carbs: 12,
              fat: 4,
              kcalText: kcalText,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The lines of [paragraph] as they show, each trimmed.
List<String> _shownLines(WidgetTester tester, Finder paragraph) {
  final render = tester.renderObject<RenderParagraph>(paragraph);
  final text = render.text.toPlainText();
  final lines = <int, StringBuffer>{};
  for (var i = 0; i < text.length; i++) {
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    );
    if (boxes.isEmpty) continue;
    lines.putIfAbsent(boxes.first.top.round(), StringBuffer.new).write(text[i]);
  }
  final tops = lines.keys.toList()..sort();
  return [for (final top in tops) plainWords(lines[top].toString()).trim()];
}

/// The groups of the plain text of a macro line. Between two groups the text
/// holds " · " (same line) or a line break (where the line wraps).
List<String> _groups(String words) => words.split(RegExp(r' · |\n'));

void main() {
  // The change of 2026-12-19 (phone test): no line starts or ends with the
  // separator "·"; where the line wraps between two groups, the separator at
  // that break does not show.
  for (final scale in [1.0, 1.3, 2.0]) {
    for (final kcalText in [null, '≈ 560 kcal']) {
      testWidgets('B8: no line starts or ends with "·" with '
          '"${kcalText ?? '120 kcal'}" at text scale $scale', (tester) async {
        var wrapped = false;
        for (var width = 60.0; width <= 560; width += 5) {
          await _pump(tester, width: width, scale: scale, kcalText: kcalText);
          final line = find.descendant(
            of: find.byType(AppMacroLine),
            matching: find.byType(RichText),
          );
          final lines = _shownLines(tester, line);
          // A group wider than the box breaks inside itself; that is B8's
          // other rule, not this one, so such a width is skipped.
          final groups = _groups(
            plainWords(tester.widget<RichText>(line).text.toPlainText()),
          );
          if (groups.any(
            (group) => !lines.any((shown) => shown.contains(group.trim())),
          )) {
            continue;
          }
          wrapped |= lines.length > 1;
          for (final shown in lines) {
            expect(
              shown,
              isNot(anyOf(startsWith('·'), endsWith('·'))),
              reason: 'at width $width a line reads "$shown" in $lines',
            );
          }
        }
        expect(wrapped, isTrue, reason: 'the sweep reaches a wrapping width');
      });
    }
  }

  testWidgets('B8: on one line the groups stay joined by "·"', (tester) async {
    await _pump(tester, width: 560, scale: 1, kcalText: '≈ 560 kcal');
    final line = find.descendant(
      of: find.byType(AppMacroLine),
      matching: find.byType(RichText),
    );
    final lines = _shownLines(tester, line);
    expect(lines, hasLength(1));
    expect(lines.single, matches(RegExp(r'^≈ 560 kcal · E .* · K .* · F .*$')));
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final kcalText in [null, '≈ 120 kcal']) {
      final shown = kcalText ?? '120 kcal';
      testWidgets('B8: "$shown" and the macros wrap only between groups at '
          'text scale $scale', (tester) async {
        var checked = 0;
        var wrapped = false;
        for (var width = 60.0; width <= 560; width += 10) {
          await _pump(tester, width: width, scale: scale, kcalText: kcalText);
          final line = find.descendant(
            of: find.byType(AppMacroLine),
            matching: find.byType(RichText),
          );
          final words = plainWords(
            tester.widget<RichText>(line).text.toPlainText(),
          );
          expect(_groups(words), hasLength(4));
          expect(_groups(words).first, shown);
          checked += expectPartsOnOneLine(tester, line, _groups(words));
          final render = tester.renderObject<RenderParagraph>(line);
          final tops = render
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: words.length),
              )
              .map((box) => box.top.round())
              .toSet();
          wrapped |= tops.length > 1;
        }
        expect(wrapped, isTrue, reason: 'the sweep reaches a wrapping width');
        expect(checked, greaterThan(0));
      });
    }
  }
}
