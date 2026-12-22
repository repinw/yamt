import 'dart:convert';
import 'dart:developer' show log;

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';

part 'item_icon_repository.g.dart';

final Uri _serverUri = Uri.parse('https://api.yamt.de/icons');
const _requestTimeout = Duration(seconds: 30);
const _bundledAsset = 'assets/item_icons/item_icons.json';
const _logName = 'ItemIconRepository';

/// The delivered drawings, as the server sent them.
const _savedIconSet = StringPreference('item_icon_set');

/// The client for the icon server. It reaches nothing by default: only
/// `main()` overrides it with a real one, so no test and no atlas run asks
/// the server, which keeps every unknown name for everyone.
@Riverpod(keepAlive: true)
http.Client itemIconHttpClient(Ref ref) => _UnreachableClient();

class _UnreachableClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw http.ClientException('The icon server is off.', request.url);
}

/// Provides the icons repository.
@Riverpod(keepAlive: true)
ItemIconRepository itemIconRepository(Ref ref) => ItemIconRepository(
  client: ref.watch(itemIconHttpClientProvider),
  preferences: ref.watch(appPreferencesProvider),
  assets: rootBundle,
);

/// The SVG text per icon name: the carried drawings, with the delivered ones
/// saved on this device over them.
@Riverpod(keepAlive: true)
Future<Map<String, String>> itemIconDrawings(Ref ref) async {
  final repository = ref.watch(itemIconRepositoryProvider);
  final bundled = await repository.loadBundledIconSet();
  ItemIconSet? saved;
  try {
    saved = await repository.loadSavedIconSet();
  } on Object catch (error) {
    log(
      'Saved icon drawings unreadable (${error.runtimeType}).',
      name: _logName,
    );
  }
  // In the order the server delivered them.
  final drawings = {...?saved?.drawings};
  for (final MapEntry(:key, :value) in bundled.drawings.entries) {
    drawings.putIfAbsent(key, () => value);
  }
  return drawings;
}

/// The name of each icon in German and English, for screen readers.
@riverpod
Future<Map<String, ItemIconLabel>> itemIconLabels(Ref ref) async {
  final repository = ref.watch(itemIconRepositoryProvider);
  // Read again after new drawings came.
  ref.watch(itemIconDrawingsProvider);
  final bundled = await repository.loadBundledIconSet();
  ItemIconSet? saved;
  try {
    saved = await repository.loadSavedIconSet();
  } on Object catch (error) {
    log('Saved icon names unreadable (${error.runtimeType}).', name: _logName);
  }
  return {...bundled.labels, ...?saved?.labels};
}

/// Asks the server for the icons of food names and keeps the drawings.
///
/// Every method throws when it fails. No exception carries a name, so a
/// caller may log its type.
class ItemIconRepository {
  /// Creates the repository.
  const new({
    required this._client,
    required this._preferences,
    required this._assets,
  });

  /// The server refuses a request with more names.
  static const maxNamesPerRequest = 50;

  /// The server refuses a request with a longer name.
  static const maxNameLength = 100;

  final http.Client _client;
  final AppPreferences _preferences;
  final AssetBundle _assets;

  /// Whether the server accepts [name].
  static bool canAsk(String name) =>
      name.trim().isNotEmpty && name.length <= maxNameLength;

  /// Asks for the icons of [names] in one request. Only the names leave the
  /// device. Throws an [ArgumentError] for a request that the server would
  /// refuse as a whole.
  Future<ItemIconAnswer> loadIcons(List<String> names) async {
    if (names.isEmpty ||
        names.length > maxNamesPerRequest ||
        !names.every(canAsk)) {
      throw ArgumentError('The server refuses these names.');
    }
    final response = await _client
        .post(
          _serverUri,
          headers: const {'content-type': 'application/json; charset=utf-8'},
          body: jsonEncode({'names': names}),
        )
        .timeout(_requestTimeout);
    final json = _decode(_checkedBody(response));
    // A name the server cannot answer now is not in `icons`.
    if (json
        case {
          'ok': true,
          'generation': final int generation,
          'pictures': final String pictures,
          'icons': final Map<String, dynamic> icons,
        }
        when icons.values.every((icon) => icon is String?)) {
      return ItemIconAnswer(
        generation: generation,
        pictures: pictures,
        icons: Map<String, String?>.unmodifiable(icons),
      );
    }
    throw const FormatException('Unreadable icon answer.');
  }

  /// The drawings that the app carries.
  Future<ItemIconSet> loadBundledIconSet() async {
    // `loadString` decodes a file of this size in another isolate, which
    // never answers in a widget test.
    final data = await _assets.load(_bundledAsset);
    return _iconSet(utf8.decode(Uint8List.sublistView(data)));
  }

  /// The delivered drawings saved on this device; null when there are none.
  Future<ItemIconSet?> loadSavedIconSet() async {
    // Not `read`: the drawings must not wait for the platform to answer.
    final saved = _savedIconSet.readSync(_preferences);
    return saved == null ? null : _iconSet(saved);
  }

  /// Fetches the drawings from the server and saves them on this device.
  Future<ItemIconSet> updateSavedIconSet() async {
    final response = await _client.get(_serverUri).timeout(_requestTimeout);
    final body = _checkedBody(response);
    final iconSet = _iconSet(body);
    if (!await _savedIconSet.write(_preferences, body)) {
      // The drawings still serve this run; the next one fetches them again.
      log('Icon drawings not saved.', name: _logName);
    }
    return iconSet;
  }

  String _checkedBody(http.Response response) {
    if (response.statusCode != 200) {
      throw http.ClientException(
        'The icon server answered ${response.statusCode}.',
        _serverUri,
      );
    }
    // A decoding error would quote the body, which holds names.
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      // The error of `jsonDecode` quotes the body, which holds names.
      throw const FormatException('Unreadable icon answer.');
    }
  }

  ItemIconSet _iconSet(String body) {
    if (_decode(body) case {
      'ok': true,
      'pictures': final String pictures,
      'icons': final Map<String, dynamic> icons,
    }) {
      final read = {
        for (final MapEntry(:key, :value) in icons.entries) key: _icon(value),
      };
      return ItemIconSet(
        pictures: pictures,
        drawings: Map<String, String>.unmodifiable({
          for (final MapEntry(:key, :value) in read.entries) key: value.svg,
        }),
        labels: Map<String, ItemIconLabel>.unmodifiable({
          for (final MapEntry(:key, :value) in read.entries) key: value.label,
        }),
      );
    }
    throw const FormatException('Unreadable icon set.');
  }

  ({String svg, ItemIconLabel label}) _icon(Object? icon) {
    if (icon case {
      'svg': final String svg,
      'de': final String de,
      'en': final String en,
    }) {
      return (svg: svg, label: (de: de, en: en));
    }
    throw const FormatException('Unreadable icon drawing.');
  }
}
