import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_background.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

const _budget = DiaryTileSpec(
  id: 'budget',
  sizes: [DiaryTileSize.wide],
  defaultSize: DiaryTileSize.wide,
  modes: ['card'],
);
const _kcal = DiaryTileSpec(
  id: 'kcal',
  sizes: [DiaryTileSize.s1x1, DiaryTileSize.s2x1, DiaryTileSize.s2x2],
  defaultSize: DiaryTileSize.s2x1,
  modes: ['number', 'ring'],
);
const _weight = DiaryTileSpec(
  id: 'weight',
  sizes: [DiaryTileSize.s2x1],
  defaultSize: DiaryTileSize.s2x1,
  modes: ['sparkline'],
);
const _overdue = DiaryTileSpec(
  id: 'overdue',
  sizes: [DiaryTileSize.s2x1],
  defaultSize: DiaryTileSize.s2x1,
  modes: ['count'],
  visibleByDefault: false,
);

const List<DiaryTileSpec> _catalog = [_budget, _kcal, _weight, _overdue];

List<String> _ids(DiaryDashboardLayout layout) => [
  for (final t in layout.tiles) t.id,
];

void main() {
  test('the initial layout shows the default tiles in catalog order', () {
    final layout = DiaryDashboardLayout.initial(_catalog);

    expect(_ids(layout), ['budget', 'kcal', 'weight']);
    expect(layout.hidden, ['overdue']);
    expect(layout.tiles[1], DiaryTilePlacement.of(_kcal));
  });

  test('a new tile sorts in after the closest tile before it', () {
    const saved = DiaryDashboardLayout(
      tiles: [
        DiaryTilePlacement(
          id: 'weight',
          size: DiaryTileSize.s2x1,
          mode: 'sparkline',
        ),
        DiaryTilePlacement(
          id: 'budget',
          size: DiaryTileSize.wide,
          mode: 'card',
        ),
      ],
      hidden: ['overdue'],
    );

    expect(_ids(saved.resolve(_catalog)), ['weight', 'budget', 'kcal']);
  });

  test('a new tile with no known tile before it goes first', () {
    const saved = DiaryDashboardLayout(
      tiles: [
        DiaryTilePlacement(
          id: 'weight',
          size: DiaryTileSize.s2x1,
          mode: 'sparkline',
        ),
      ],
      hidden: ['kcal'],
    );

    expect(_ids(saved.resolve(_catalog)), ['budget', 'weight']);
    expect(saved.resolve(_catalog).hidden, ['kcal', 'overdue']);
  });

  test('resolve drops unknown and doubled tiles and fixes sizes and modes', () {
    const saved = DiaryDashboardLayout(
      tiles: [
        DiaryTilePlacement(id: 'gone', size: DiaryTileSize.s1x1, mode: 'x'),
        DiaryTilePlacement(id: 'kcal', size: DiaryTileSize.s4x2, mode: 'bar'),
        DiaryTilePlacement(id: 'kcal', size: DiaryTileSize.s1x1, mode: 'ring'),
      ],
      hidden: ['gone', 'budget', 'weight', 'overdue', 'kcal'],
    );

    final resolved = saved.resolve(_catalog);

    expect(resolved.tiles, [DiaryTilePlacement.of(_kcal)]);
    expect(resolved.hidden, ['budget', 'weight', 'overdue']);
  });

  test('move, hide and show change the order and the hidden tiles', () {
    final layout = DiaryDashboardLayout.initial(_catalog);

    expect(_ids(layout.move('weight', 0)), ['weight', 'budget', 'kcal']);
    expect(_ids(layout.move('budget', 2)), ['kcal', 'weight', 'budget']);
    expect(_ids(layout.move('budget', 9)), ['kcal', 'weight', 'budget']);

    final hidden = layout.hide('kcal');
    expect(_ids(hidden), ['budget', 'weight']);
    expect(hidden.hidden, ['overdue', 'kcal']);

    final shown = hidden.show(_overdue);
    expect(_ids(shown), ['budget', 'weight', 'overdue']);
    expect(shown.hidden, ['kcal']);
  });

  test('update replaces the placement of one tile', () {
    final layout = DiaryDashboardLayout.initial(_catalog);
    final ring = layout.tiles[1].copyWith(mode: 'ring');

    expect(layout.update(ring).tiles[1], ring);
    expect(layout.update(ring).tiles[0], layout.tiles[0]);
  });

  test('json round trip keeps the layout', () {
    final layout = DiaryDashboardLayout.initial(_catalog).hide('weight');

    expect(DiaryDashboardLayout.fromJson(layout.toJson()), layout);
  });

  test('json with an unknown size fails', () {
    expect(
      () => DiaryDashboardLayout.fromJson(const {
        'tiles': [
          {'id': 'kcal', 'size': 's9x9', 'mode': 'number'},
        ],
        'hidden': <String>[],
      }),
      throwsA(isA<Exception>()),
    );
  });

  group('noBackground (D31)', () {
    final base = DiaryDashboardLayout.initial(_catalog);

    test('every tile has its background by default', () {
      expect(base.noBackground, isEmpty);
      expect(base.hasBackground('kcal'), isTrue);
    });

    test('withBackground takes it off and gives it back', () {
      final off = base.withBackground('kcal', on: false);

      expect(off.hasBackground('kcal'), isFalse);
      expect(off.hasBackground('weight'), isTrue);
      expect(off.noBackground, ['kcal']);
      expect(off.withBackground('kcal', on: true).noBackground, isEmpty);
      expect(off.withBackground('kcal', on: true), base);
    });

    test('taking it off twice lists the tile once', () {
      final off = base
          .withBackground('kcal', on: false)
          .withBackground('kcal', on: false);

      expect(off.noBackground, ['kcal']);
    });

    test('the layouts differ in equality and hash', () {
      final off = base.withBackground('kcal', on: false);

      expect(off == base, isFalse);
      expect(
        off,
        DiaryDashboardLayout(
          tiles: base.tiles,
          hidden: base.hidden,
          noBackground: const ['kcal'],
        ),
      );
      expect(
        off.hashCode,
        DiaryDashboardLayout(
          tiles: base.tiles,
          hidden: base.hidden,
          noBackground: const ['kcal'],
        ).hashCode,
      );
      expect(off.hashCode == base.hashCode, isFalse);
    });

    test('json round trip keeps the tiles without background', () {
      final off = base.withBackground('kcal', on: false);

      expect(off.toJson()['noBackground'], ['kcal']);
      expect(DiaryDashboardLayout.fromJson(off.toJson()), off);
    });

    test('a layout saved before the field reads with every background', () {
      final layout = DiaryDashboardLayout.fromJson(const {
        'tiles': [
          {'id': 'kcal', 'size': 's2x1', 'mode': 'number'},
        ],
        'hidden': <String>[],
      });

      expect(layout.noBackground, isEmpty);
    });

    test('resolve drops ids of tiles that no longer exist and keeps the '
        'others', () {
      final saved = DiaryDashboardLayout(
        tiles: base.tiles,
        hidden: base.hidden,
        noBackground: const ['kcal', 'gone', 'kcal'],
      );

      expect(saved.resolve(_catalog).noBackground, ['kcal']);
    });

    test('move, hide, show, update and withMode keep it', () {
      final off = base.withBackground('kcal', on: false);

      expect(off.move('kcal', 0).noBackground, ['kcal']);
      expect(off.hide('kcal').noBackground, ['kcal']);
      expect(off.hide('kcal').show(_kcal).noBackground, ['kcal']);
      expect(off.update(off.tiles[1]).noBackground, ['kcal']);
      expect(off.withMode('kcal', 'ring').noBackground, ['kcal']);
    });

    test('it survives a tile that is hidden or stacked', () {
      final off = base
          .withBackground('weight', on: false)
          .withBackground('kcal', on: false);

      final hidden = off.hide('weight');
      expect(hidden.hasBackground('weight'), isFalse);

      final stacked = off.stackOn('kcal', 'weight', 'sparkline');
      expect(stacked.noBackground, ['weight', 'kcal']);
      expect(stacked.unstack('kcal', 'weight').noBackground, [
        'weight',
        'kcal',
      ]);
      expect(stacked.hideBottom('kcal').noBackground, ['weight', 'kcal']);
    });
  });
}
