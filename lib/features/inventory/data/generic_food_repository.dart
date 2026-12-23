import 'dart:convert';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/config/off_product_search_config.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';

part 'generic_food_repository.g.dart';

/// The plain food of a recipe line, from the list of the search server
/// (#967).
abstract interface class GenericFoodRepository {
  /// The plain food of the first of [names] that the list has, in the raw
  /// form that a recipe means, or null when it has none of them.
  ///
  /// Throws when the server gives no readable answer. The names stay out of
  /// the address; log a failure by its type only, because it can quote them.
  Future<GenericFood?> loadFood(List<String> names);
}

/// Provides the plain-food lookup.
@Riverpod(keepAlive: true)
GenericFoodRepository genericFoodRepository(Ref ref) {
  final searchUri = resolveOffProductSearchUri();
  if (searchUri == null) {
    return const _UnavailableGenericFoodRepository();
  }

  final client = http.Client();
  ref.onDispose(client.close);
  return HttpGenericFoodRepository(client: client, searchUri: searchUri);
}

// The server takes no longer name.
const _longestName = 100;

/// The address of the plain-food lookup beside the search endpoint
/// [searchUri] (#967).
Uri _genericFoodsUri(Uri searchUri) {
  final pathSegments = searchUri.pathSegments.toList(growable: true);
  if (pathSegments.isNotEmpty && pathSegments.last == 'search') {
    pathSegments.removeLast();
  }
  return searchUri.replace(pathSegments: pathSegments..add('generic-foods'));
}

/// Asks the search server for a plain food.
class HttpGenericFoodRepository implements GenericFoodRepository {
  /// Creates the repository of the search server at [_searchUri].
  new({
    required this._client,
    required this._searchUri,
    Locale Function()? deviceLocale,
  }) : _deviceLocale = deviceLocale ?? _platformLocale;

  final http.Client _client;
  final Uri _searchUri;
  final Locale Function() _deviceLocale;

  static Locale _platformLocale() => PlatformDispatcher.instance.locale;

  @override
  Future<GenericFood?> loadFood(List<String> names) async {
    // The server refuses the whole request for one name it cannot take.
    final asked = [
      for (final name in names)
        if (name.isNotEmpty && name.length <= _longestName) name,
    ];
    if (asked.isEmpty) return null;
    final response = await _client
        .post(
          _genericFoodsUri(_searchUri),
          headers: const {'content-type': 'application/json; charset=utf-8'},
          body: jsonEncode({
            'names': asked,
            'lang': _deviceLocale().languageCode.toLowerCase(),
          }),
        )
        .timeout(offProductSearchTimeout());
    if (response.statusCode != 200) {
      throw OffProductSearchStatusException(
        'plain food lookup',
        response.statusCode,
      );
    }

    final answer = jsonDecode(utf8.decode(response.bodyBytes));
    if (answer case {'ok': true, 'foods': final Map<String, dynamic> foods}) {
      for (final name in asked) {
        final food = foods[name];
        if (food != null) {
          return GenericFood.fromJson(food as Map<String, dynamic>);
        }
      }
      return null;
    }
    throw const FormatException('Unreadable plain food answer.');
  }
}

class _UnavailableGenericFoodRepository implements GenericFoodRepository {
  const new();

  @override
  Future<GenericFood?> loadFood(List<String> names) =>
      throw StateError('No search server is configured.');
}
