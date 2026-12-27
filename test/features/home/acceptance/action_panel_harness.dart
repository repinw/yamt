import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_quick_eat_actions.dart';
import 'package:yamt/features/home/presentation/widgets/home_action_panel.dart';
import 'package:yamt/features/home/presentation/widgets/inventory_add_actions.dart';
import 'package:yamt/features/scanner/data/receipt_ai_repository.dart';
import 'package:yamt/features/scanner/data/receipt_draft_repository.dart';
import 'package:yamt/features/scanner/presentation/flow/receipt_camera_supported.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../scanner/fakes/fake_receipt_ai_repository.dart';
import '../../scanner/fakes/fake_user_changes_auth.dart';
import '../../scanner/fakes/in_memory_draft_repository.dart';

/// The action panel of the Vorrat tab ("Hinzufügen") and of the Tagebuch tab
/// ("Essen") is the panel that HomePage builds from these two public action
/// lists (HomePage._actions).
enum HomeTabPanel { vorrat, tagebuch }

/// Shows the real action panel of [tab] in [locale] on a 411 dp phone, on a
/// device with or without a [camera].
Future<void> openActionPanel(
  WidgetTester tester,
  HomeTabPanel tab, {
  ThemeData? theme,
  Locale locale = const Locale('de'),
  bool camera = true,
}) async {
  tester.view.physicalSize = const Size(411 * 3, 900 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        receiptAiRepositoryProvider.overrideWithValue(
          FakeReceiptAiRepository(),
        ),
        receiptDraftRepositoryProvider.overrideWithValue(InMemoryDraftStore()),
        firebaseAuthProvider.overrideWithValue(FakeUserChangesAuth('u1')),
        receiptCameraSupportedProvider.overrideWithValue(camera),
      ],
      child: MaterialApp(
        theme: theme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => HomeActionPanel(
              sections: switch (tab) {
                HomeTabPanel.vorrat => inventoryAddActions(context, ref),
                HomeTabPanel.tagebuch => diaryQuickEatActions(context, ref),
              },
              onClose: () {},
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}
