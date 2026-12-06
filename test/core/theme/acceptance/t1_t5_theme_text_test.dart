import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';

import 'acceptance_harness.dart';

void main() {
  final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

  for (final MapEntry(key: mode, value: theme) in themes.entries) {
    test('T1: every text style of the $mode theme uses Geist', () {
      for (final MapEntry(key: name, value: style) in textStylesOf(
        theme,
      ).entries) {
        expect(style, isNotNull, reason: name);
        expect(style!.fontFamily, 'Geist', reason: '$mode $name');
      }
    });

    test('T2: titles and list names 600, second lines and labels 500 '
        '($mode)', () {
      final t = theme.textTheme;
      expect(t.titleLarge!.fontWeight, FontWeight.w600);
      expect(t.titleMedium!.fontWeight, FontWeight.w600);
      expect(t.labelMedium!.fontWeight, FontWeight.w500);
      expect(t.labelSmall!.fontWeight, FontWeight.w500);
    });
  }

  test('T1: no text style in lib/ names Plus Jakarta Sans or JetBrains Mono, '
      'and the app no longer bundles them', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      if (text.contains('PlusJakartaSans') || text.contains('JetBrainsMono')) {
        offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
    final pubspec = sourceOf('pubspec.yaml');
    expect(pubspec, isNot(contains('PlusJakartaSans')));
    expect(pubspec, isNot(contains('JetBrainsMono')));
  });

  testWidgets('T3/T4: the theme exposes a number style with tabular figures '
      'in Geist', (tester) async {
    late TextStyle? style;
    await pumpGerman(
      tester,
      Builder(
        builder: (context) {
          style = context.graphitNumberStyle;
          return const SizedBox.shrink();
        },
      ),
    );
    expect(style, isNotNull);
    expect(style!.fontFamily, 'Geist');
    expect(style!.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('T4: "111 kcal" and "888 kcal" in the number style have the '
      'same width', (tester) async {
    Future<double> widthOf(String text) async {
      await pumpGerman(
        tester,
        Builder(
          builder: (context) => Text(text, style: context.graphitNumberStyle),
        ),
      );
      return tester.getSize(find.text(text)).width;
    }

    expect(await widthOf('111 kcal'), await widthOf('888 kcal'));
  });

  testWidgets('T5: the one heading style has letter spacing 0', (tester) async {
    late TextStyle? style;
    await pumpGerman(
      tester,
      Builder(
        builder: (context) {
          style = context.graphitHeadingStyle;
          return const SizedBox.shrink();
        },
      ),
    );
    expect(style, isNotNull);
    expect(style!.letterSpacing ?? 0, 0);
    expect(style!.fontFamily, 'Geist');
  });

  test('T5: the uppercase kicker style with tracking is gone from the '
      'text styles', () {
    final source = sourceOf('lib/core/theme/graphit_text_styles.dart');
    expect(source, isNot(contains('graphitKickerStyle')));
    expect(source, isNot(contains('kickerTracking')));
  });
}
