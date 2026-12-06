import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/auth/presentation/auth_error_message_mapper.dart';
import 'package:yamt/features/auth/presentation/controllers/auth_form_controller.dart';
import 'package:yamt/features/auth/presentation/controllers/google_auth_controller.dart';
import 'package:yamt/features/auth/presentation/widgets/auth_layout_metrics/auth_layout_metrics.dart';
import 'package:yamt/features/auth/presentation/widgets/welcome_page_desktop_layout/welcome_page_desktop_layout.dart';
import 'package:yamt/features/auth/presentation/widgets/welcome_page_mobile_layout/welcome_page_mobile_layout.dart';
import 'package:yamt/features/shared/widgets/credential_form_ui_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Defines welcome page.
class WelcomePage extends ConsumerWidget {
  /// The welcome page.
  const new({super.key});

  void _showAuthError({
    required BuildContext context,
    required WidgetRef ref,
    required AppLocalizations l10n,
    required Object error,
  }) {
    final message = ref
        .read(authErrorMessageMapperProvider)
        .messageFor(l10n: l10n, error: error);
    ScaffoldMessenger.of(context)
        .showAppSnackBar(message, tone: AppSnackBarTone.error);
  }

  void _handleAsyncError(
    AsyncValue<void> next,
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    next.whenOrNull(
      error: (error, stackTrace) =>
          _showAuthError(context: context, ref: ref, l10n: l10n, error: error),
    );
  }

  void _listenForAuthErrors(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    ref
      ..listen<AsyncValue<void>>(authFormControllerProvider, (previous, next) {
        _handleAsyncError(next, context, ref, l10n);
      })
      ..listen<AsyncValue<void>>(googleAuthControllerProvider, (
        previous,
        next,
      ) {
        _handleAsyncError(next, context, ref, l10n);
      });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    _listenForAuthErrors(context, ref, l10n);
    final mediaQuery = MediaQuery.of(context);

    return Scaffold(
      appBar: Navigator.of(context).canPop()
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            )
          : null,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 960;
          final safeHeight =
              constraints.maxHeight - mediaQuery.viewPadding.vertical;
          final minHeight = safeHeight - CredentialFormUi.pagePadding.vertical;
          final metrics = AuthLayoutMetrics.fromConstraints(
            maxWidth: constraints.maxWidth,
            maxHeight: safeHeight,
            isWide: isWide,
          );
          final scrollPadding = CredentialFormUi.pagePadding.add(
            EdgeInsets.only(
              top: mediaQuery.viewPadding.top,
              bottom: mediaQuery.viewPadding.bottom,
            ),
          );

          return SingleChildScrollView(
            padding: scrollPadding,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: minHeight > 0 ? minHeight : 0,
                  maxWidth: isWide
                      ? CredentialFormUi.maxDesktopWidth
                      : CredentialFormUi.maxContentWidth,
                ),
                child: isWide
                    ? IntrinsicHeight(
                        child: DesktopAuthLayout(metrics: metrics),
                      )
                    : MobileAuthLayout(metrics: metrics),
              ),
            ),
          );
        },
      ),
    );
  }
}
