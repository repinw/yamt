import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout_stacks.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

const _kcal = DiaryTilePlacement(
  id: 'kcal',
  size: DiaryTileSize.s2x1,
  mode: 'number',
  column: 2,
);
const _weight = DiaryTilePlacement(
  id: 'weight',
  size: DiaryTileSize.s2x1,
  mode: 'number',
);
const _tdee = DiaryTilePlacement(
  id: 'tdee',
  size: DiaryTileSize.s2x1,
  mode: 'number',
);

const _layout = DiaryDashboardLayout(
  tiles: [_kcal, _weight, _tdee],
  hidden: ['macros', 'meals'],
);

List<String> _ids(DiaryDashboardLayout layout) => [
  for (final t in layout.tiles) t.id,
];

void main() {
  test('stackable lists the other tiles without a stack, then the hidden', () {
    final stacked = _layout.stackOn('kcal', 'weight', 'sparkline');

    expect(_layout.stackable('kcal'), ['weight', 'tdee', 'macros', 'meals']);
    // kcal carries a stack now: it can no longer lie on another tile.
    expect(stacked.stackable('tdee'), ['macros', 'meals']);
    // The host itself is never offered.
    expect(stacked.stackable('kcal'), ['tdee', 'macros', 'meals']);
  });

  test('stackOn lays a shown tile on the host and keeps its mode', () {
    final next = _layout.stackOn('kcal', 'weight', 'sparkline');

    expect(_ids(next), ['kcal', 'tdee']);
    expect(next.tiles.first.stack, ['weight']);
    expect(next.tiles.first.stackModes, {'weight': 'sparkline'});
    expect(next.tiles.first.column, 2, reason: 'the host keeps its column');
    expect(next.hidden, ['macros', 'meals']);
  });

  test('stackOn lays a hidden tile on the host and un-hides it', () {
    final next = _layout
        .stackOn('kcal', 'macros', 'rings')
        .stackOn('kcal', 'meals', 'list');

    expect(_ids(next), ['kcal', 'weight', 'tdee']);
    expect(next.tiles.first.stack, ['macros', 'meals']);
    expect(next.tiles.first.stackModes, {'macros': 'rings', 'meals': 'list'});
    expect(next.hidden, isEmpty);
  });

  test('unstack takes the tile off the stack and hides it', () {
    final stacked = _layout
        .stackOn('kcal', 'macros', 'rings')
        .stackOn('kcal', 'meals', 'list');

    final next = stacked.unstack('kcal', 'macros');

    expect(next.tiles.first.stack, ['meals']);
    expect(next.tiles.first.stackModes, {'meals': 'list'});
    expect(next.hidden, ['macros']);
  });

  test('hideBottom hides the bottom tile and the first stacked one '
      'takes its place with the rest', () {
    final stacked = _layout
        .stackOn('kcal', 'macros', 'rings')
        .stackOn('kcal', 'meals', 'list');

    final next = stacked.hideBottom('kcal');

    expect(_ids(next), ['macros', 'weight', 'tdee']);
    final top = next.tiles.first;
    expect(top.size, DiaryTileSize.s2x1);
    expect(top.mode, 'rings');
    expect(top.column, 2, reason: 'the new bottom keeps the place');
    expect(top.stack, ['meals']);
    expect(top.stackModes, {'meals': 'list'});
    expect(next.hidden, ['kcal']);
  });

  test('hideBottom of a tile without a stack just hides it', () {
    final next = _layout.hideBottom('weight');

    expect(_ids(next), ['kcal', 'tdee']);
    expect(next.hidden, ['macros', 'meals', 'weight']);
  });

  test('hide of a bottom tile hides its stack with it', () {
    final next = _layout.stackOn('kcal', 'macros', 'rings').hide('kcal');

    expect(_ids(next), ['weight', 'tdee']);
    expect(next.hidden, containsAll(['macros', 'meals', 'kcal']));
  });

  test('each tile of a stack has its own mode; withMode switches it', () {
    final stacked = _layout.stackOn('kcal', 'macros', 'rings');

    expect(stacked.placementOf('macros')?.mode, 'rings');
    expect(stacked.placementOf('macros')?.size, DiaryTileSize.s2x1);

    final next = stacked.withMode('macros', 'numbers');
    expect(next.placementOf('macros')?.mode, 'numbers');
    expect(next.placementOf('kcal')?.mode, 'number');

    final bottom = next.withMode('kcal', 'ring');
    expect(bottom.placementOf('kcal')?.mode, 'ring');
    expect(bottom.placementOf('macros')?.mode, 'numbers');
    expect(bottom.placementOf('gone'), isNull);
  });

  test('a stack survives the json round trip and resolve against the '
      'catalog; a tile that does not offer the size drops off', () {
    final stacked = _layout.stackOn('kcal', 'macros', 'rings');

    final again = DiaryDashboardLayout.fromJson(stacked.toJson());
    expect(again, stacked);

    // macros offers 2x1, so it stays on the 2x1 host.
    DiaryTilePlacement kcal(DiaryDashboardLayout l) => l
        .resolve(diaryDashboardTileSpecs)
        .tiles
        .firstWhere((t) => t.id == 'kcal');
    expect(kcal(again).stack, ['macros']);

    final wrong = DiaryDashboardLayout(
      tiles: [
        _kcal.withStack({'daytype': 'icon'}).copyWith(size: DiaryTileSize.s4x1),
      ],
      hidden: const [],
    );
    // daytype offers no 4x1: it cannot stay on a 4x1 tile.
    expect(kcal(wrong).stack, isEmpty);
  });

  test('tileIds and stackSizes of a lone tile are the tile and its own '
      'sizes', () {
    expect(_kcal.tileIds, ['kcal']);
    expect(_kcal.stackSizes, [
      DiaryTileSize.s1x1,
      DiaryTileSize.s2x1,
      DiaryTileSize.s2x2,
      DiaryTileSize.s4x1,
    ]);
  });

  test('stackSizes keeps only the sizes every tile of the stack offers, in '
      'the order of the bottom tile', () {
    final onTdee = _layout.stackOn('kcal', 'tdee', 'number').tiles.first;
    expect(onTdee.tileIds, ['kcal', 'tdee']);
    // kcal: 1x1 2x1 2x2 4x1; tdee: 1x1 2x1 4x1.
    expect(onTdee.stackSizes, [
      DiaryTileSize.s1x1,
      DiaryTileSize.s2x1,
      DiaryTileSize.s4x1,
    ]);

    final onThree = _layout
        .stackOn('kcal', 'tdee', 'number')
        .stackOn('kcal', 'macros', 'bars')
        .tiles
        .first;
    expect(onThree.tileIds, ['kcal', 'tdee', 'macros']);
    // macros: 2x1 2x2 4x1 4x2 -> only 2x1 and 4x1 are common.
    expect(onThree.stackSizes, [DiaryTileSize.s2x1, DiaryTileSize.s4x1]);
  });
}
