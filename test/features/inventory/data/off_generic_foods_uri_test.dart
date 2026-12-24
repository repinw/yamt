import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_uris.dart';

void main() {
  test('the lookup sits beside the search endpoint', () {
    final uri = buildOffGenericFoodsUri(
      Uri.parse('https://example.com/search'),
    );

    expect(uri.host, 'example.com');
    expect(uri.path, '/generic-foods');
  });

  test('a server address without a search path gets the endpoint appended', () {
    expect(
      buildOffGenericFoodsUri(Uri.parse('https://example.com')).path,
      '/generic-foods',
    );
    expect(
      buildOffGenericFoodsUri(Uri.parse('https://example.com/api')).path,
      '/api/generic-foods',
    );
  });

  test('a search address under a prefix keeps the prefix', () {
    expect(
      buildOffGenericFoodsUri(Uri.parse('https://example.com/api/search')).path,
      '/api/generic-foods',
    );
  });

  test('the barcode address is unchanged', () {
    final uri = buildOffBarcodeUri(
      Uri.parse('https://example.com/search'),
      barcode: '4000000000017',
    );

    expect(uri.path, '/barcode');
    expect(uri.queryParameters['code'], '4000000000017');
  });
}
