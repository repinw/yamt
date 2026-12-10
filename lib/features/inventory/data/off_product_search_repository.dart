import 'dart:developer' show log;
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/config/off_product_search_config.dart';
import 'package:yamt/features/inventory/data/off_product_search_response_parser.dart';
import 'package:yamt/features/inventory/data/off_product_search_result.dart';

export 'package:yamt/features/inventory/data/off_product_search_result.dart';

part 'off_product_search_repository.g.dart';

const _offProductSearchLogName = 'OffProductSearchRepository';

/// Defines off product search repository.
abstract interface class OffProductSearchRepository {
  /// Search.
  ///
  /// With [isReceiptLine], [query] is a receipt line as printed. It is sent
  /// as `raw`, and the server strips brand, weight and packaging words. Then
  /// [readableName], the name the receipt AI gave the line, is sent as `name`
  /// when it is not empty and differs from [query].
  ///
  /// Throws when the search fails.
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  });

  /// Lookup candidates by barcode.
  ///
  /// Throws when the server cannot be reached, for example without a
  /// connection, or when the barcode endpoint answers with an error, so
  /// callers can tell this apart from an unknown barcode.
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  });
}

/// Off product search repository.
@Riverpod(keepAlive: true)
OffProductSearchRepository offProductSearchRepository(Ref ref) {
  final searchUri = resolveOffProductSearchUri();
  if (searchUri == null) {
    return const _UnavailableOffProductSearchRepository();
  }

  final client = http.Client();
  ref.onDispose(client.close);
  return HttpOffProductSearchRepository(client: client, searchUri: searchUri);
}

/// Defines http off product search repository.
class HttpOffProductSearchRepository implements OffProductSearchRepository {
  /// The http off product search repository.
  new({
    required this._client,
    required this._searchUri,
    Locale Function()? deviceLocale,
  }) : _responseParser = const OffProductSearchResponseParser(),
       _deviceLocale = deviceLocale ?? _platformLocale;

  final http.Client _client;

  /// Tells the server the user's country and language, so it can pick the
  /// country's products and name them in the language (roadmap 8.1).
  final Locale Function() _deviceLocale;

  static Locale _platformLocale() => PlatformDispatcher.instance.locale;
  final Uri _searchUri;
  final OffProductSearchResponseParser _responseParser;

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
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return const <OffProductSearchResult>[];
    }

    final uri = _buildSearchUri(
      query: normalizedQuery,
      store: store?.trim(),
      brand: brand?.trim(),
      weight: weight?.trim(),
      limit: limit,
      isReceiptLine: isReceiptLine,
      readableName: readableName?.trim(),
    );
    _debugLogRequest(action: 'search', uri: uri);
    return await _requestResults(uri: uri, action: 'search');
  }

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async {
    final normalizedBarcode = barcode.trim();
    if (normalizedBarcode.isEmpty) {
      return const <OffProductSearchResult>[];
    }

    final searchUri = _buildSearchUri(
      query: normalizedBarcode,
      store: null,
      brand: null,
      weight: null,
      limit: 10,
    );
    _debugLogRequest(action: 'barcode search', uri: searchUri);
    var searchResults = const <OffProductSearchResult>[];
    try {
      searchResults = await _requestResults(
        uri: searchUri,
        action: 'barcode search',
      );
    } on Object catch (error, stackTrace) {
      // Without a connection the barcode endpoint fails the same way, so
      // the caller hears it now. A slow search still falls back to the
      // barcode endpoint, which often answers faster.
      if (error is http.ClientException) rethrow;
      log(
        'OFF barcode search request failed for $searchUri.',
        name: _offProductSearchLogName,
        error: error,
        stackTrace: stackTrace,
      );
    }
    final exactMatches = searchResults
        .where((result) => result.code.trim() == normalizedBarcode)
        .toList(growable: false);
    if (exactMatches.isNotEmpty) {
      return exactMatches;
    }

    // The barcode endpoint has the last word, so its failure propagates.
    final uri = _buildBarcodeUri(barcode: normalizedBarcode);
    _debugLogRequest(action: 'barcode lookup', uri: uri);
    return await _requestResults(uri: uri, action: 'barcode lookup');
  }

  Uri _buildSearchUri({
    required String query,
    required String? store,
    required String? brand,
    required String? weight,
    required int limit,
    bool isReceiptLine = false,
    String? readableName,
  }) {
    final queryParameters = <String, String>{
      ..._searchUri.queryParameters,
      isReceiptLine ? 'raw' : 'q': query,
      'limit': '$limit',
    };
    if (isReceiptLine &&
        readableName != null &&
        readableName.isNotEmpty &&
        readableName != query) {
      queryParameters['name'] = readableName;
    }
    if (store != null && store.isNotEmpty) {
      queryParameters['store'] = store;
    }
    if (brand != null && brand.isNotEmpty) {
      queryParameters['brand'] = brand;
    }
    if (weight != null && weight.isNotEmpty) {
      queryParameters['weight'] = weight;
    }
    final locale = _deviceLocale();
    final country = locale.countryCode?.toLowerCase() ?? '';
    if (country.isNotEmpty) {
      queryParameters['country'] = country;
    }
    queryParameters['lang'] = locale.languageCode.toLowerCase();

    return _searchUri.replace(queryParameters: queryParameters);
  }

  Uri _buildBarcodeUri({required String barcode}) {
    final pathSegments = _searchUri.pathSegments.toList(growable: true);
    if (pathSegments.isEmpty) {
      pathSegments.add('barcode');
    } else if (pathSegments.last == 'search') {
      pathSegments[pathSegments.length - 1] = 'barcode';
    } else {
      pathSegments.add('barcode');
    }

    return _searchUri.replace(
      pathSegments: pathSegments,
      queryParameters: <String, String>{
        ..._searchUri.queryParameters,
        'code': barcode,
      },
    );
  }

  void _debugLogRequest({required String action, required Uri uri}) {
    assert(() {
      log('OFF $action request: GET $uri', name: _offProductSearchLogName);
      return true;
    }(), 'OFF request logging should run only in debug mode.');
  }

  /// Throws when the server cannot be reached, for example without a
  /// connection, and an [OffProductSearchStatusException] when it answers
  /// with an error.
  Future<List<OffProductSearchResult>> _requestResults({
    required Uri uri,
    required String action,
  }) async {
    final response = await _client.get(uri).timeout(offProductSearchTimeout());
    if (response.statusCode != 200) {
      throw OffProductSearchStatusException(action, response.statusCode);
    }

    return _responseParser.parse(response.body);
  }
}

/// The product search server answered a request with an error status. It is
/// no connection failure: the server was reached.
class OffProductSearchStatusException implements Exception {
  /// Creates the exception for the request [action] and its [statusCode].
  const new(this.action, this.statusCode);

  /// What was asked, for example "search".
  final String action;

  /// The HTTP status of the answer.
  final int statusCode;

  @override
  String toString() => 'OFF $action failed with status $statusCode.';
}

class _UnavailableOffProductSearchRepository
    implements OffProductSearchRepository {
  const new();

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
    return const <OffProductSearchResult>[];
  }

  @override
  Future<List<OffProductSearchResult>> lookupCandidatesByBarcode({
    required String barcode,
  }) async {
    return const <OffProductSearchResult>[];
  }
}
