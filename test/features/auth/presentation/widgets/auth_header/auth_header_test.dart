import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/auth/presentation/widgets/auth_header/auth_header.dart';
import 'package:yamt/features/auth/presentation/widgets/auth_layout_metrics/auth_layout_metrics.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _metrics = AuthLayoutMetrics(
  heroBadgeSize: 88,
  heroIconSize: 36,
  cardPadding: EdgeInsets.all(16),
  headerSpacing: 20,
  sectionSpacing: 20,
  footerSpacing: 16,
  socialButtonHeight: 56,
  centerContent: true,
);

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  group('AuthHeader', () {
    testWidgets('renders centered login copy on narrow layout', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(const AuthHeader(isWide: false, metrics: _metrics)),
      );

      final title = tester.widget<Text>(find.text('yamt'));

      expect(find.byKey(const Key('auth_header_badge')), findsOneWidget);
      expect(
        find.text('Track what you eat and cook what you have.'),
        findsOneWidget,
      );
      expect(title.textAlign, TextAlign.center);
    });

    testWidgets('renders left-aligned login copy on wide layout', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(const AuthHeader(isWide: true, metrics: _metrics)),
      );

      final title = tester.widget<Text>(find.text('yamt'));

      expect(find.byKey(const Key('auth_header_badge')), findsOneWidget);
      expect(title.textAlign, TextAlign.start);
    });
  });
}
