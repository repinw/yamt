import 'package:flutter_test/flutter_test.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Review 1 of #1062, findings 1 and 2: what the eat page tells other users.

const _food = 'Bio Magerquark Natur';

void main() {
  testWidgets('1: my own portion "½ Packung" of 300 g: the list has one row '
      'named "½ Packung", not two', (tester) async {
    final memory = EatMemory()..seedOwn(_food, label: '½ Packung', weight: 300);
    await openItemPage(tester, magerquark(), memory: memory);
    final rows = await listOf(tester);
    expect(
      rows.where((row) => row.startsWith('½ Packung')),
      hasLength(1),
      reason: rows.join(' | '),
    );
  });

  testWidgets('2: B has Eier of 60 g each; A ate "Gramm 120" of Eier before: '
      '1 Stück stands at 60 g, 84 kcal, not at 120 g', (tester) async {
    final memory = EatMemory()..seedShared('Eier', amount: 120);
    await openItemPage(tester, eier(pieceWeight: 60), memory: memory);
    expect(numberText(tester), '1');
    expect(stripText(tester, eatHeadStrip), '84 kcal');
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
  });

  testWidgets('2: I eat 180 g of Magerquark as a plain amount: no amount '
      'without a name is shared', (tester) async {
    final memory = EatMemory();
    await openItemPage(tester, magerquark(), memory: memory);
    await dockEnterAmount(tester, '180');
    await tapMain(tester);

    expect(memory.recorded, hasLength(1));
    expect(
      memory.recorded.any((r) => r.share),
      isFalse,
      reason: 'only counted portions are shared',
    );
  });

  // Review 3, R3: only a counted piece is shared, not every counted portion.
  testWidgets('R3: I eat my "½ Packung" of 300 g of a gram-counted food: '
      'nothing is shared, as 300 g is no piece', (tester) async {
    final memory = EatMemory()..seedOwn(_food, label: '½ Packung', weight: 300);
    await openItemPage(tester, magerquark(), memory: memory);
    final row = (await listOf(tester))
        .firstWhere((row) => row.startsWith('½ Packung'));
    await pickPortion(tester, row);
    await tapMain(tester);

    expect(memory.recorded, hasLength(1));
    expect(
      memory.recorded.any((r) => r.share),
      isFalse,
      reason: 'a half pack is not the weight of one piece',
    );
  });

  // Review 3, R6: names in shared documents stored earlier are ignored.
  testWidgets('R6: a shared document that another user named "Omas Teller" '
      'gives no row', (tester) async {
    final memory = EatMemory()
      ..seedShared(_food, amount: 300, label: 'Omas Teller');
    await openItemPage(tester, magerquark(), memory: memory);
    final rows = await listOf(tester);

    expect(
      rows.any((row) => row.contains('Omas Teller')),
      isFalse,
      reason: rows.join(' | '),
    );
  });

  // Review 3, R3 (second round): for a stock in pieces, only the weight of
  // one piece is shared.
  testWidgets('R3: Eier in pieces, I eat 1 x my own "Rührei" of 180 g: '
      'nothing is shared as a piece weight', (tester) async {
    final memory = EatMemory()..seedOwn('Eier', label: 'Rührei', weight: 180);
    await openItemPage(tester, eier(), memory: memory);
    final row = (await listOf(tester))
        .firstWhere((row) => row.startsWith('Rührei'));
    await pickPortion(tester, row);
    await tapMain(tester);

    expect(memory.recorded, hasLength(1));
    expect(memory.recorded.any((r) => r.share), isFalse);
  });

  testWidgets('R3: Eier in pieces, I eat 1 x my own "½ Packung" of 300 g: '
      'nothing is shared as a piece weight', (tester) async {
    final memory = EatMemory()
      ..seedOwn('Eier', label: '½ Packung', weight: 300);
    await openItemPage(tester, eier(), memory: memory);
    final row = (await listOf(tester))
        .firstWhere((row) => row.startsWith('½ Packung'));
    await pickPortion(tester, row);
    await tapMain(tester);

    expect(memory.recorded, hasLength(1));
    expect(memory.recorded.any((r) => r.share), isFalse);
  });

  testWidgets('R3: Eier of 60 g each, I eat 1 x the piece weight: it is '
      'still shared', (tester) async {
    final memory = EatMemory();
    await openItemPage(tester, eier(pieceWeight: 60), memory: memory);
    await tapMain(tester);

    expect(memory.recorded, hasLength(1));
    expect(memory.recorded.single.share, isTrue);
  });
}
