// coverage:ignore-file
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yamt/app.dart';
import 'package:yamt/core/config/firebase_config.dart';
import 'package:yamt/core/config/font_licenses.dart';
import 'package:yamt/core/config/hyphenation_licenses.dart';
import 'package:yamt/core/config/painter_licenses.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/debug/app_provider_observer.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  registerHyphenationLicenses();
  registerPainterLicenses();

  await setupFirebase();
  final appPreferences = await _createAppPreferences();
  final receiptDraftRepository = await _createReceiptDraftRepository();

  runApp(
    ProviderScope(
      observers: kDebugMode
          ? const <ProviderObserver>[AppProviderObserver()]
          : const <ProviderObserver>[],
      overrides: [
        appPreferencesProvider.overrideWithValue(appPreferences),
        // Only the app itself reaches the icon server. The server keeps
        // every name, so a run against the emulators stays away from it.
        if (!usesFirebaseEmulators)
          itemIconHttpClientProvider.overrideWithValue(http.Client()),
        receiptDraftRepositoryProvider.overrideWithValue(
          receiptDraftRepository,
        ),
      ],
      child: const YAMT(),
    ),
  );
}

Future<ReceiptDraftRepository> _createReceiptDraftRepository() async {
  final documents = await getApplicationDocumentsDirectory();
  return ReceiptDraftRepository(
    root: Directory('${documents.path}/receipt_drafts'),
  );
}

Future<AppPreferences> _createAppPreferences() async {
  try {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesStore(preferences: preferences);
  } on MissingPluginException {
    return SharedPreferencesStore();
  } on PlatformException {
    return SharedPreferencesStore();
  }
}
