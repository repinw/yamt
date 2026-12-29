import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// Opens the standard bottom sheet that [builder] returns, an [AppSheet] with
/// its title, content, footer and error.
///
/// The sheet opens on the root navigator, covers the bottom bar, is as tall as
/// its content and at most [AppSheetTokens.maxHeightFactor] of the screen, and
/// sits on the keyboard. The X, the scrim, system back and a drag down close
/// it and return null. [builder] returns the frame itself, so content that
/// fails while the sheet is open can rebuild it with an `error` and a fixed
/// `footer`.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Builder(builder: builder),
    ),
  );
}

/// The frame of every bottom sheet: a handle, a title row with an X, the
/// content that scrolls inside, and an optional fixed [footer].
///
/// Open it with [showAppSheet], which takes the frame from its builder; the
/// block that builds on it is the input sheet.
class AppSheet extends StatelessWidget {
  /// Creates the frame around [child].
  const new({
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
    this.footer,
    this.error,
    this.closeButtonKey = closeKey,
    this.canClose = true,
    super.key,
  });

  /// Key of the drag handle at the top centre.
  static const handleKey = Key('app_sheet_handle');

  /// Key of the tap target of the X.
  static const closeKey = Key('app_sheet_close');

  /// Key of the inline error line.
  static const errorKey = Key('app_sheet_error');

  /// Key of the scroll view that holds [child].
  static const scrollKey = Key('app_sheet_scroll');

  /// The title in the header row.
  final String title;

  /// A muted line below the title.
  final String? subtitle;

  /// A picture before the title. Extra room then stands between the handle and
  /// the title, and a fixed gap below the picture keeps the scrolled content
  /// clear of it.
  final Widget? leading;

  /// The content below the header; it scrolls when the sheet is too tall.
  final Widget child;

  /// A fixed part below the content, such as the main button.
  final Widget? footer;

  /// An error of the sheet's action, shown above [footer] in the error colour.
  final String? error;

  /// The key of the X; [closeKey] unless the sheet names its own.
  final Key closeButtonKey;

  /// Whether the X works; it is grey while the sheet has to stay open.
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = this.error;
    final footer = this.footer;
    final height = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: BoxConstraints(
        // Never higher than the screen below the status bar, whatever the
        // keyboard takes. The status bar height comes from the view: the
        // sheet route removes the top padding from its MediaQuery.
        maxHeight: max(
          0,
          min(
            height * AppSheetTokens.maxHeightFactor,
            height -
                MediaQueryData.fromView(View.of(context)).viewPadding.top -
                MediaQuery.viewInsetsOf(context).bottom,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // In a window too short for the frame itself, the whole sheet
          // scrolls instead of its content only.
          final compact = constraints.maxHeight < AppSheetTokens.frameHeight;
          final column = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSheetHandle(),
              if (leading != null) const SizedBox(height: AppSpacing.md),
              _Header(
                title: title,
                subtitle: subtitle,
                leading: leading,
                closeButtonKey: closeButtonKey,
                canClose: canClose,
              ),
              if (compact)
                Padding(padding: _contentPadding, child: child)
              else
                Flexible(
                  child: SingleChildScrollView(
                    key: scrollKey,
                    padding: _contentPadding,
                    child: child,
                  ),
                ),
              if (error != null)
                Padding(
                  key: errorKey,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xs,
                    AppSpacing.xl,
                    0,
                  ),
                  child: Text(
                    error,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              if (footer != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xs,
                    AppSpacing.xl,
                    0,
                  ),
                  child: footer,
                ),
              SizedBox(
                height: AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
              ),
            ],
          );
          return compact
              ? SingleChildScrollView(key: scrollKey, child: column)
              : column;
        },
      ),
    );
  }
}

const _contentPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);

/// The drag handle at the top of a sheet.
class AppSheetHandle extends StatelessWidget {
  /// Creates the handle.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Center(
        child: DecoratedBox(
          key: AppSheet.handleKey,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outline,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: const SizedBox(
            width: AppSizes.sheetHandleWidth,
            height: AppSizes.sheetHandleHeight,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.title,
    required this.closeButtonKey,
    required this.canClose,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Key closeButtonKey;
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.xl,
        right: AppSpacing.tight,
        bottom: leading == null ? 0 : AppSpacing.md,
      ),
      child: Row(
        children: [
          if (leading case final picture?) ...[
            picture,
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle case final line?)
                  Text(
                    line,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: closeButtonKey,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(AppSizes.minTapTarget),
            ),
            icon: Icon(
              Icons.close_rounded,
              semanticLabel: MaterialLocalizations.of(context).closeButtonLabel,
            ),
            onPressed: canClose ? () => Navigator.of(context).maybePop() : null,
          ),
        ],
      ),
    );
  }
}
