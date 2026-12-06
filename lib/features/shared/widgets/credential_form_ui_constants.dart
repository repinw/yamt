import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// Shared credential form layout metrics.
abstract final class CredentialFormUi {
  /// The max content width.
  static const double maxContentWidth = 420;

  /// The max desktop width.
  static const double maxDesktopWidth = 1120;

  /// The hero icon size.
  static const double heroIconSize = 84;

  /// The hero badge size.
  static const double heroBadgeSize = 88;

  /// The card radius.
  static const double cardRadius = AppRadius.xl;

  /// The field radius.
  static const double fieldRadius = AppRadius.md;

  /// The button radius.
  static const double buttonRadius = AppRadius.md;

  /// The social button height.
  static const double socialButtonHeight = 56;

  /// The page padding.
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xxl,
    vertical: AppSpacing.xxl,
  );

  /// The card padding.
  static const EdgeInsets cardPadding = EdgeInsets.fromLTRB(
    AppSpacing.xxxl,
    AppSpacing.xxxl,
    AppSpacing.xxxl,
    AppSpacing.xxxl,
  );
}

/// Shared credential form surface decorations: flat, with a hairline.
abstract final class CredentialFormSurfaces {
  /// Hero badge.
  static BoxDecoration heroBadge(ColorScheme colors) {
    return BoxDecoration(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.xl),
    );
  }

  /// Divider.
  static BoxDecoration divider(ColorScheme colors) {
    return BoxDecoration(
      color: colors.outlineVariant,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );
  }

  /// Editorial aside.
  static BoxDecoration editorialAside(ColorScheme colors) {
    return BoxDecoration(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(CredentialFormUi.cardRadius),
      border: Border.all(color: colors.outlineVariant),
    );
  }
}
