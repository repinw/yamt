// Theme F3: the eye of the password field stays "muted" with an error.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/shared/widgets/auth_form_components.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  for (final (design, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('F3, $design: the eye stays muted while the field has an '
        'error', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Form(
              autovalidateMode: AutovalidateMode.always,
              child: AuthPasswordField(
                controller: controller,
                validator: (_) => 'Falsches Passwort',
                showVisibilityToggle: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Falsches Passwort'), findsOneWidget);
      final eye = find.byIcon(Icons.visibility_rounded);
      final style = tester
          .widget<RichText>(
            find.descendant(of: eye, matching: find.byType(RichText)),
          )
          .text
          .style!;
      expect(
        style.color,
        theme.extension<FoodLabelColors>()!.muted,
        reason: 'the eye in "muted" with an error',
      );
    });
  }
}
