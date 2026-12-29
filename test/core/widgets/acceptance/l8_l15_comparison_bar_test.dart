// Source: L8 to L16 in lib/core/widgets/CRITERIA.md (#1021): the comparison
// bar of `AppKcalPicture`, a calm grey for kcal that hold for a fixed
// reference, which only the screen reader says.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_accent.dart';
import 'package:yamt/core/theme/app_custom_colors.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';

const ValueKey<String> _pictureKey = ValueKey('picture');
final Finder _bar = find.byKey(AppKcalPicture.barKey);
final Finder _piece = find.byType(AppKcalPicture);

Future<void> _pump(
  WidgetTester tester,
  List<(String? kcal, String? reference)> pieces, {
  ThemeData? theme,
  double textScale = 1,
  double? width,
  double pictureHeight = 36,
  double barHeight = 18,
  bool readsKcal = true,
}) async {
  tester.view
    ..physicalSize = const Size(360, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? AppTheme.dark(),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          body: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (kcal, reference) in pieces)
                  AppKcalPicture(
                    picture: const SizedBox.expand(key: _pictureKey),
                    kcal: kcal,
                    reference: reference,
                    width:
                        width ??
                        AppKcalPicture.widthFor(context, [
                          for (final (kcal, _) in pieces) ?kcal,
                        ], barHeight: barHeight),
                    pictureHeight: pictureHeight,
                    barHeight: barHeight,
                    radius: 10,
                    readsKcal: readsKcal,
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  expect(tester.takeException(), isNull);
}

List<String> _lines(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _bar, matching: find.byType(Text)),
  ))
    text.data!,
];

Color _barColor(WidgetTester tester) => tester.widget<ColoredBox>(_bar).color;

void _expectNear(Color color, int hex) {
  final wanted = Color(0xFF000000 | hex);
  for (final (a, b) in [
    (color.r, wanted.r),
    (color.g, wanted.g),
    (color.b, wanted.b),
  ]) {
    expect(a, closeTo(b, 3 / 255));
  }
}

/// Every line is whole on one line and inside the bar.
void _expectWhole(WidgetTester tester) {
  final bar = tester.getRect(_bar);
  for (final text in _lines(tester)) {
    final finder = find.descendant(of: _bar, matching: find.text(text));
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(bar.left), reason: text);
    expect(rect.right, lessThanOrEqualTo(bar.right + 0.01), reason: text);
    expect(rect.top, greaterThanOrEqualTo(bar.top - 0.01), reason: text);
    expect(rect.bottom, lessThanOrEqualTo(bar.bottom + 0.01), reason: text);
    // Not scaled down: the text has its own size on the screen.
    expect(
      rect.width,
      closeTo(tester.getSize(finder).width, 0.01),
      reason: text,
    );
  }
}

void main() {
  setUpAll(loadRealFonts);

  for (final (kcal, reference) in [
    ('228 kcal', null),
    ('350 kcal', 'je 100 g'),
    ('47 kcal', 'je 100 ml'),
    ('388 kcal', 'pro Portion'),
    ('129 kcal', 'pro Stück'),
    ('3.480 kcal', 'für 1 kg'),
    ('0 kcal', 'je 100 ml'),
  ]) {
    testWidgets('L8, L16: "$kcal" ${reference ?? 'as an amount'} shows only '
        'the kcal, its colour tells the role', (tester) async {
      await _pump(tester, [(kcal, reference)]);
      expect(_lines(tester), [kcal]);
      final amountColor = AppTheme.dark().colorScheme.onSurface;
      expect(
        _barColor(tester),
        reference == null ? amountColor : isNot(amountColor),
      );
    });
  }

  group('L9: the comparison bar is a calm grey', () {
    final own = AppCustomColors.copyOf(AppTheme.dark())
        .withColor(AppCustomColor.paper, const Color(0xFF10233F))
        .withColor(AppCustomColor.ink, const Color(0xFFF2E6B8));
    for (final (name, theme, hex) in [
      ('dark', AppTheme.dark(), 0x4A4B4B),
      ('light', AppTheme.light(), 0xD6D6D2),
      ('own colours', AppTheme.custom(own), null),
    ]) {
      testWidgets('L9: $name', (tester) async {
        await _pump(tester, [('350 kcal', 'je 100 g')], theme: theme);
        final color = _barColor(tester);
        final scheme = theme.colorScheme;
        if (hex != null) _expectNear(color, hex);
        expect(color, isNot(scheme.onSurface));
        expect(color, isNot(scheme.surfaceContainerHighest));
        final shown = tester.widget<Text>(find.text('350 kcal')).style!.color!;
        expect(shown, scheme.onSurface);
        expect(contrastRatio(shown, color), greaterThanOrEqualTo(4.5));
      });
    }
  });

  for (final (width, picture, bar) in [
    (54.0, 36.0, 18.0),
    (68.0, 44.0, 20.0),
  ]) {
    testWidgets('L16: $width wide, $picture + $bar: as large as an amount '
        'piece, the picture too', (tester) async {
      for (final reference in ['je 100 g', null]) {
        await _pump(
          tester,
          [('350 kcal', reference)],
          width: width,
          pictureHeight: picture,
          barHeight: bar,
        );
        expect(tester.getSize(_piece), Size(width, picture + bar));
        expect(tester.getSize(find.byKey(_pictureKey)).height, picture);
        expect(tester.getSize(_bar).height, bar);
      }
    });
  }

  for (final (kcal, reference) in [
    ('350 kcal', 'je 100 g'),
    ('≈ 1.324 kcal', 'pro Portion'),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('L11, L16: "$kcal" is whole at $scale', (tester) async {
        await _pump(tester, [(kcal, reference)], textScale: scale, width: 54);
        _expectWhole(tester);
        expect(tester.getSize(find.byKey(_pictureKey)).height, 36);
        if (scale == 2) expect(tester.getSize(_piece).width, greaterThan(54));
      });
    }
  }

  for (final (pieces, widest) in [
    ([('58 kcal', 'je 100 g'), ('68 kcal', 'je 100 g')], 0),
    ([('47 kcal', 'je 100 ml'), ('350 kcal', 'je 100 g')], 1),
    ([('1.324 kcal', 'je 100 g'), ('≈ 1.290 kcal', 'pro Portion')], 1),
    ([('3.480 kcal', 'für 1 kg'), ('58 kcal', 'für 1 kg')], 0),
    (<(String?, String?)>[('58 kcal', 'je 100 g'), (null, null)], 0),
  ]) {
    testWidgets('L12, L16: one width for $pieces', (tester) async {
      await _pump(tester, pieces);
      final widths = {
        for (var i = 0; i < pieces.length; i += 1)
          tester.getSize(_piece.at(i)).width,
      };
      expect(widths, hasLength(1));
      await _pump(tester, [pieces[widest]]);
      expect(tester.getSize(_piece).width, widths.single);
    });
  }

  testWidgets('L16: the reference does not widen the piece', (tester) async {
    await _pump(tester, [('58 kcal', 'für 1.250 ml pro Portion')]);
    final width = tester.getSize(_piece).width;
    await _pump(tester, [('58 kcal', null)]);
    expect(tester.getSize(_piece).width, width);
  });

  for (final reference in ['je 100 g', null]) {
    testWidgets('L13: unknown kcal with reference $reference: no bar', (
      tester,
    ) async {
      await _pump(tester, [(null, reference)], width: 54);
      expect(_bar, findsNothing);
      expect(tester.getSize(find.byKey(_pictureKey)).height, 54);
    });
  }

  for (final (kcal, reference, read) in [
    ('350 kcal', 'je 100 g', '350 kcal je 100 g'),
    ('≈ 324 kcal', 'pro Portion', 'ungefähr 324 kcal pro Portion'),
    ('≈ 255 kcal', null, 'ungefähr 255 kcal'),
  ]) {
    testWidgets('L14: reads "$read" once', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, [(kcal, reference)]);
      final labels = <String>[];
      void visit(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.getSemantics(find.byType(Scaffold)));
      expect(labels, [read]);
      await _pump(tester, [(kcal, reference)], readsKcal: false);
      labels.clear();
      visit(tester.getSemantics(find.byType(Scaffold)));
      expect(labels, isEmpty);
      handle.dispose();
    });
  }

  testWidgets('L15: "≈" stands before estimated kcal only', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('de'));
    expect(appKcalText(l10n, 255.4, estimated: true), '≈ 255 kcal');
    expect(appKcalText(l10n, 3480, estimated: true), '≈ 3.480 kcal');
    expect(appKcalText(l10n, 324), '324 kcal');
  });
}
