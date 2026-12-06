import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/presentation/welcome_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Smoke test for the unified look: the page opens on a phone and a wide
/// screen and throws nothing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> openPage(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WelcomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the welcome page opens on a phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await openPage(tester);

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the welcome page opens on a wide screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await openPage(tester);

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
