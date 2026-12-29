// ZR1 to ZR8: the one ingredient row of every page with ingredients.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';

AppIngredient _food(
  String id,
  String name, {
  String? amount,
  List<double?>? values,
  bool estimated = true,
  bool leftOut = false,
  String? state,
  List<String> notes = const [],
  bool opens = false,
  VoidCallback? onAmountTap,
  List<AppIngredientButton> buttons = const [],
}) => AppIngredient(
  id: id,
  name: name,
  picture: const ColoredBox(color: Colors.green),
  amount: amount,
  kcal: values?[0],
  fat: values?[1],
  carbs: values?[2],
  protein: values?[3],
  isEstimated: estimated,
  isLeftOut: leftOut,
  state: state,
  notes: notes,
  opens: opens,
  onTap: opens ? () {} : null,
  onAmountTap: onAmountTap,
  buttons: buttons,
);

final AppIngredient _tomatoes = _food(
  'tom',
  'Rispentomaten',
  amount: '400 g',
  values: [76, 1, 14, 4],
  state: 'im Einkauf',
);

Future<void> _pump(
  WidgetTester tester,
  List<AppIngredient> rows, {
  double width = 328,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: AppIngredientRows(ingredients: rows),
          ),
        ),
      ),
    ),
  );
}

Finder _part(String part, String id) =>
    find.byKey(Key('ingredient_${part}_$id'));

Rect _rect(WidgetTester tester, String part, String id) =>
    tester.getRect(_part(part, id));

Rect _row(WidgetTester tester, String id) =>
    tester.getRect(find.byKey(Key('ingredient_row_$id')));

Text _text(WidgetTester tester, String part, String id) =>
    tester.widget<Text>(_part(part, id));

String _shown(WidgetTester tester, String part, String id) {
  final text = _text(tester, part, id);
  return (text.data ?? text.textSpan!.toPlainText()).replaceAll('\u00A0', ' ');
}

/// The text of the kcal bar of the row [id]; null without a bar.
String? _bar(WidgetTester tester, String id) {
  final bar = find.descendant(
    of: _part('picture', id),
    matching: find.byKey(AppKcalPicture.barKey),
  );
  if (bar.evaluate().isEmpty) return null;
  return tester
      .widget<Text>(find.descendant(of: bar, matching: find.byType(Text)))
      .data
      ?.replaceAll('\u00A0', ' ');
}

List<String> _macros(WidgetTester tester, String id) => [
  for (final macro in ['fat', 'carbs', 'protein'])
    if (_part('macro_$macro', id).evaluate().isNotEmpty)
      _shown(tester, 'macro_$macro', id),
];

Finder _arrow(String id) => find.descendant(
  of: find.byKey(Key('ingredient_row_$id')),
  matching: find.byIcon(Icons.chevron_right_rounded),
);

String _spoken(WidgetTester tester, String id) =>
    tester.getSemantics(_part('name', id)).label;

void main() {
  setUpAll(loadRealFonts);

  testWidgets('ZR1: the picture over the kcal, the name left, the amount '
      'right, F, KH and E under the name', (tester) async {
    await _pump(tester, [
      _food('egg', 'Eier', amount: '4', values: [329, 22, 4, 29]),
      _tomatoes,
      _food('salt', 'Salz', amount: '1 Prise', values: [0, 0, 0, 0]),
      _food(
        'pepper',
        'Spitzpaprika',
        amount: '1',
        values: [43, 0.4, 8.26, 1],
        estimated: false,
      ),
    ]);

    expect(
      [
        for (final id in ['egg', 'tom', 'salt', 'pepper']) _bar(tester, id),
      ],
      ['≈ 329 kcal', '≈ 76 kcal', '≈ 0 kcal', '43 kcal'],
    );
    expect(_macros(tester, 'tom'), ['F 1', 'KH 14', 'E 4']);
    expect(_macros(tester, 'pepper'), ['F 0,4', 'KH 8,3', 'E 1']);
    expect(tester.takeException(), isNull);
    for (final id in ['egg', 'tom', 'salt', 'pepper']) {
      final picture = _rect(tester, 'picture', id);
      final name = _rect(tester, 'name', id);
      final amount = _rect(tester, 'amount', id);
      final fat = _rect(tester, 'macro_fat', id);
      expect(name.left, greaterThan(picture.right), reason: id);
      expect(amount.left, greaterThanOrEqualTo(name.right), reason: id);
      expect(amount.right, closeTo(328, 0.5), reason: id);
      expect(amount.center.dy, closeTo(name.center.dy, 2), reason: id);
      expect(fat.top, greaterThanOrEqualTo(name.bottom - 0.5), reason: id);
      expect(fat.left, closeTo(name.left, 0.5), reason: id);
      for (final macro in ['macro_fat', 'macro_carbs', 'macro_protein']) {
        expect(
          _rect(tester, macro, id).left,
          closeTo(_rect(tester, macro, 'egg').left, 0.5),
          reason: '$macro of $id stands in its column',
        );
      }
      expect(picture.width, _rect(tester, 'picture', 'egg').width);
    }
    final weight = _text(tester, 'amount', 'tom').style!.fontWeight!.value;
    expect(weight, greaterThanOrEqualTo(FontWeight.w700.value));
  });

  testWidgets('ZR2: the state stands under the amount, "statt …" under the '
      'macros at the left', (tester) async {
    await _pump(tester, [
      _food(
        'pepper',
        'Spitzpaprika',
        amount: '1',
        values: [43, 0, 8, 1],
        state: 'bereit',
        notes: ['statt rote Paprika'],
      ),
    ]);

    final amount = _rect(tester, 'amount', 'pepper');
    final state = _rect(tester, 'state', 'pepper');
    final macros = _rect(tester, 'macro_fat', 'pepper');
    final note = tester.getRect(find.text('statt rote Paprika'));
    expect(state.right, closeTo(amount.right, 0.5));
    expect(state.top, greaterThanOrEqualTo(amount.bottom - 0.5));
    expect(state.center.dy, closeTo(macros.center.dy, 2));
    expect(note.top, greaterThanOrEqualTo(macros.bottom - 0.5));
    expect(note.left, closeTo(macros.left, 0.5));
  });

  testWidgets('ZR3: "≈" stands before estimated kcal only', (tester) async {
    await _pump(tester, [
      _tomatoes,
      _food(
        'egg',
        'Eier',
        amount: '4',
        values: [329, 22, 4, 29],
        estimated: false,
      ),
      _food('butter', 'Butter', amount: '≈ 20 g', values: [148, 16, 0, 0]),
    ]);

    expect(_bar(tester, 'tom'), '≈ 76 kcal');
    expect(_bar(tester, 'egg'), '329 kcal');
    expect(_bar(tester, 'butter'), '≈ 148 kcal');
    expect(_shown(tester, 'amount', 'butter'), '≈ 20 g');
    expect(_macros(tester, 'butter').join(), isNot(contains('≈')));
  });

  testWidgets('ZR4: a value that is not known is never 0', (tester) async {
    await _pump(tester, [
      _food('none', 'Salz', amount: '3 g', state: 'offen'),
      _food('noFat', 'Skyr', amount: '150 g', values: [99, null, 6, 17]),
      _food('noKcal', 'Quark', amount: '250 g', values: [null, 1, 10, 30]),
    ]);

    expect(_bar(tester, 'none'), isNull);
    expect(_macros(tester, 'none'), isEmpty);
    expect(_shown(tester, 'state', 'none'), 'offen');
    expect(_bar(tester, 'noFat'), '≈ 99 kcal');
    expect(_macros(tester, 'noFat'), ['F –', 'KH 6', 'E 17']);
    expect(_bar(tester, 'noKcal'), isNull);
    expect(_macros(tester, 'noKcal'), ['F 1', 'KH 10', 'E 30']);
  });

  testWidgets('ZR4: a row is as high before its values come as after, and '
      'nothing moves sideways', (tester) async {
    List<AppIngredient> rows({required bool hasValues}) => [
      for (final (id, name) in [('a', 'Reis'), ('b', 'Rinderhack')])
        _food(
          id,
          name,
          amount: '240 g',
          values: hasValues ? [840, 2, 186, 17] : null,
        ),
    ];
    await _pump(tester, rows(hasValues: false));
    final before = [_row(tester, 'a'), _row(tester, 'b')];
    final name = _rect(tester, 'name', 'b');
    await _pump(tester, rows(hasValues: true));

    expect([_row(tester, 'a'), _row(tester, 'b')], before);
    expect(_rect(tester, 'name', 'b').topLeft, name.topLeft);
  });

  testWidgets('ZR5: a left-out row is struck through, pale and without '
      'values; "nicht gewogen" is not struck', (tester) async {
    await _pump(tester, [
      _food(
        'onion',
        'Zwiebel',
        amount: '1',
        values: [30, 0, 6, 1],
        leftOut: true,
        state: 'weggelassen',
      ),
      _food(
        'butter',
        'Butter',
        amount: '≈ 20 g',
        values: [148, 16, 0, 0],
        state: 'nicht gewogen',
      ),
    ]);

    for (final part in ['name', 'amount']) {
      expect(
        _text(tester, part, 'onion').style?.decoration,
        TextDecoration.lineThrough,
      );
      expect(
        _text(tester, part, 'butter').style?.decoration,
        isNot(TextDecoration.lineThrough),
      );
    }
    expect(_bar(tester, 'onion'), isNull);
    expect(_macros(tester, 'onion'), isEmpty);
    expect(_shown(tester, 'state', 'onion'), 'weggelassen');
    expect(
      find.descendant(
        of: _part('picture', 'onion'),
        matching: find.byType(Opacity),
      ),
      findsOneWidget,
    );
    expect(_bar(tester, 'butter'), '≈ 148 kcal');
  });

  testWidgets('ZR6: the arrow stands only where a tap on the row opens '
      'something', (tester) async {
    await _pump(tester, [
      _food('opens', 'Reis', amount: '240 g', opens: true),
      _food('plain', 'Mehl', amount: '500 g'),
      _food(
        'edit',
        'Butter',
        amount: '20 g',
        onAmountTap: () {},
        buttons: [
          (
            key: null,
            icon: Icons.close_rounded,
            tooltip: 'Entfernen',
            onPressed: () {},
          ),
        ],
      ),
    ]);

    expect(_arrow('opens'), findsOneWidget);
    expect(
      tester.getCenter(_arrow('opens')).dy,
      closeTo(_row(tester, 'opens').center.dy, 1.5),
    );
    expect(_arrow('plain'), findsNothing);
    expect(_arrow('edit'), findsNothing);
    expect(
      _text(tester, 'amount', 'edit').style?.decoration,
      TextDecoration.underline,
    );
    expect(find.byTooltip('Entfernen'), findsOneWidget);
  });

  for (final (scale, width) in [(1.0, 328.0), (2.0, 288.0)]) {
    testWidgets('ZR7: nothing is cut or leaves the row at $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        [
          _tomatoes,
          _food(
            'linsen',
            'Ägyptische Koshari-Linsen, rot',
            amount: '2 Zehen',
            values: [1250, 100, 110.5, 86],
            opens: true,
          ),
        ],
        width: width,
        scale: scale,
      );

      expect(tester.takeException(), isNull);
      for (final id in ['tom', 'linsen']) {
        final row = _row(tester, id);
        for (final part in [
          'picture',
          'name',
          'amount',
          'macro_fat',
          'macro_carbs',
          'macro_protein',
          if (id == 'tom') 'state',
        ]) {
          final rect = _rect(tester, part, id);
          expect(rect.right, lessThanOrEqualTo(row.right + 0.5), reason: part);
          expect(rect.bottom, lessThanOrEqualTo(row.bottom), reason: part);
        }
        expect(
          _rect(tester, 'picture', id).width,
          _rect(tester, 'picture', 'linsen').width,
        );
      }
      // One line high: "Rispentomaten", "400 g" and "KH 110,5" stay whole.
      final line = _rect(tester, 'name', 'tom').height;
      expect(_rect(tester, 'amount', 'tom').height, lessThan(line * 1.5));
      expect(
        _rect(tester, 'macro_carbs', 'linsen').height,
        _rect(tester, 'macro_fat', 'linsen').height,
      );
    });
  }

  // "Bearbeiten": the amount takes a tap and two buttons follow.
  for (final (name, amount, scale) in [
    ('Frühlingszwiebeln', '2', 1.0),
    ('Rispentomaten', '1.250 g', 1.0),
    ('Rispentomaten', '1.250 g', 1.3),
  ]) {
    testWidgets('ZR7: "$name" stays whole beside "$amount" to tap at $scale', (
      tester,
    ) async {
      await _pump(tester, scale: scale, [
        _food(
          'long',
          name,
          amount: amount,
          values: [76, 1, 14, 4],
          onAmountTap: () {},
          buttons: [
            for (final (icon, tooltip) in [
              (Icons.swap_horiz, 'Tauschen'),
              (Icons.close, 'Entfernen'),
            ])
              (
                key: ValueKey(tooltip),
                icon: icon,
                tooltip: tooltip,
                onPressed: () {},
              ),
          ],
        ),
        _food('short', 'Reis', amount: '2', onAmountTap: () {}),
      ]);

      expect(tester.takeException(), isNull);
      expect(
        _rect(tester, 'name', 'long').height,
        _rect(tester, 'name', 'short').height,
        reason: 'One line: no break inside the word.',
      );
      expect(_rect(tester, 'amount', 'long').right, lessThanOrEqualTo(328));
    });
  }

  for (final width in [328.0, 379.0]) {
    testWidgets('ZR7: with an amount to tap and two buttons F, KH and E stand '
        'on one line ($width wide)', (tester) async {
      var taps = 0;
      await _pump(tester, width: width, [
        for (final (id, name, values) in [
          ('paprika', 'Paprika', [38.0, 0.3, 9.6, 1.6]),
          ('reis', 'Langkornreis', [1047.0, 2.0, 233.0, 21.0]),
        ])
          _food(
            id,
            name,
            amount: '1',
            values: values,
            onAmountTap: () => taps += 1,
            buttons: [
              for (final icon in [Icons.swap_horiz, Icons.close])
                (
                  key: ValueKey('$id $icon'),
                  icon: icon,
                  tooltip: '$icon',
                  onPressed: () {},
                ),
            ],
          ),
      ]);

      for (final id in ['paprika', 'reis']) {
        final fat = _rect(tester, 'macro_fat', id);
        final protein = _rect(tester, 'macro_protein', id);
        expect(protein.top, fat.top, reason: id);
        expect(protein.right, lessThanOrEqualTo(width - 96));
        expect(
          _rect(
            tester,
            'amount',
            id,
          ).overlaps(_rect(tester, 'macro_protein', id)),
          isFalse,
        );
        await tester.tap(find.byKey(Key('ingredient_amount_$id')));
      }
      expect(taps, 2);
    });
  }

  testWidgets('ZR8: a screen reader reads each row once, in one order', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, [
      _tomatoes,
      _food(
        'pepper',
        'Spitzpaprika',
        amount: '1',
        values: [43, 0, 8, 1],
        estimated: false,
        state: 'bereit',
        notes: ['statt rote Paprika'],
        opens: true,
      ),
      _food(
        'onion',
        'Zwiebel',
        amount: '1',
        leftOut: true,
        state: 'weggelassen',
      ),
      _food('salt', 'Salz', amount: '3 g', state: 'offen'),
    ]);

    expect(
      _spoken(tester, 'tom'),
      'Rispentomaten, 400 g, ungefähr 76 kcal, Fett 1, Kohlenhydrate 14, '
      'Eiweiß 4, im Einkauf',
    );
    expect(
      _spoken(tester, 'pepper'),
      'Spitzpaprika, 1, 43 kcal, Fett 0, Kohlenhydrate 8, Eiweiß 1, '
      'statt rote Paprika, bereit',
    );
    expect(_spoken(tester, 'onion'), 'Zwiebel, 1, weggelassen');
    expect(_spoken(tester, 'salt'), 'Salz, 3 g, offen');
    expect(
      tester.getSemantics(_part('name', 'pepper')),
      isSemantics(isButton: true),
    );
    handle.dispose();
  });
}
