// K29, K51 (S77): a scan while something is collected. When the cook types a
// letter while the lookup of the scanned code still runs, the old hits of
// the word typed before must not be taken for the scanned product.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';

import '../support/fake_product_search_sources.dart';
import 'collect_scenario.dart';
import 'search_hub_scenario.dart';

const _code = '4000000000002';

/// Answers each word at once, and the scanned code only when [release] is
/// completed.
class _LateScanSource extends FakeOffProductSearchRepository {
  new(this._byWord);

  final Map<String, List<OffProductSearchResult>> _byWord;

  /// Completes the answer to the scanned code.
  final release = Completer<void>();

  /// The words asked for, in order.
  final asked = <String>[];

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) async {
    asked.add(query);
    await Future<void>.delayed(Duration.zero);
    if (query == _code) {
      await release.future;
      return const [];
    }
    return _byWord[query] ?? const [];
  }
}

void main() {
  searchTest('K29: a scan while collecting, a letter typed while the lookup '
      'runs: "Skyr", the hit of the word typed before, is not collected', (
    tester,
  ) async {
    final source = _LateScanSource({
      'Apfel': [hit('Apfel', brand: 'Vergro', nutrition: fullLabel(58))],
      'Skyr': [hit('Skyr', brand: 'Milbona', nutrition: fullLabel(63))],
    });
    await openCollecting(
      tester,
      essen,
      off: source,
      scanBarcode: ({required context}) async => _code,
    );
    await typeSearch(tester, 'Apfel');
    await collect(tester, 'Vergro');
    await typeSearch(tester, 'Skyr');
    expect(plusOf('Milbona'), findsOneWidget, reason: 'exactly one hit');

    await tester.tap(find.bySemanticsLabel('Scannen').first);
    await settle(tester);
    expect(source.asked.last, _code, reason: 'the scan asks for the code');
    await tester.tap(find.byKey(searchFieldKey));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.enterText(find.byKey(searchFieldKey), '${_code}1');
    await tester.pump(const Duration(milliseconds: 10));
    source.release.complete();
    await settle(tester);

    expect(
      source.asked,
      contains('${_code}1'),
      reason: 'the newer search was really asked',
    );
    expect(barOf(1), findsWidgets, reason: 'only Apfel stays collected');
    expect(find.textContaining('Skyr, '), findsNothing, reason: 'no Skyr');
  });
}
