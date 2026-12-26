import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/drag_to_dismiss.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The sheet of "Welches nimmst du?": as tall as it may be, closed by pulling
/// it down, with the parts from top to bottom. The `heading` and the
/// `actions` give way when the keyboard leaves too little room for the list.
class KochmodusPickFrame extends StatelessWidget {
  /// Creates the sheet.
  const new({
    required this.heading,
    required this.searchBar,
    required this.searching,
    required this.listBuilder,
    required this.message,
    required this.guessing,
    required this.actions,
    super.key,
  });

  /// Key of the sheet.
  static const sheetKey = ValueKey<String>('kochmodus-pick-sheet');

  /// Key of the grip.
  static const gripKey = ValueKey<String>('kochmodus-pick-grip');

  /// Key of the text that says what went wrong.
  static const messageKey = ValueKey<String>('kochmodus-pick-message');

  /// What the pick is for, such as "Für 400 g Hack"; `null` for nothing.
  final String? heading;

  /// The search field with the scan button.
  final Widget searchBar;

  /// Whether the search is running.
  final bool searching;

  /// The foods, scrolling with the sheet.
  final Widget Function(ScrollController controller) listBuilder;

  /// What went wrong, `null` for nothing.
  final String? message;

  /// Whether an estimate is on its way.
  final bool guessing;

  /// "Mit KI schätzen" and "Selbst eintragen".
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final scale = MediaQuery.textScalerOf(context);
    const inset = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
    const extent = AppSheetTokens.tallSheetHeightFactor;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: extent,
        maxChildSize: extent,
        minChildSize: 0,
        snap: true,
        // A pull on the list moves the sheet with the list; a pull on what
        // stands above it closes it here.
        builder: (context, scrollController) => DragToDismiss(
          child: Material(
            key: sheetKey,
            color: theme.scaffoldBackgroundColor,
            shape: theme.bottomSheetTheme.shape,
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  const AppSheetHandle(key: gripKey),
                  // The keys keep the field and the list alive when a part
                  // above them comes or goes: the keyboard stays open.
                  if (heading case final heading?
                      when constraints.maxHeight >=
                          scale.scale(AppSheetTokens.pickHeadMinHeight))
                    Padding(
                      key: const ValueKey('heading'),
                      padding: inset,
                      child: Text(
                        keepNumbersWithUnits(heading),
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ),
                  Padding(
                    key: const ValueKey('search'),
                    padding: inset,
                    child: searchBar,
                  ),
                  if (searching) const LinearProgressIndicator(),
                  Expanded(
                    key: const ValueKey('list'),
                    child: listBuilder(scrollController),
                  ),
                  if (message case final message?)
                    Padding(
                      padding: inset,
                      child: Text(
                        message,
                        key: messageKey,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.low,
                        ),
                      ),
                    ),
                  if (guessing)
                    Padding(
                      padding: inset,
                      child: Text(
                        l10n.recipeFoodGuessWorking,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ),
                  if (constraints.maxHeight >=
                      scale.scale(AppSheetTokens.pickActionsMinHeight)) ...[
                    Divider(height: 1, color: colors.rule),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        0,
                        AppSpacing.xl,
                        AppSpacing.md,
                      ),
                      child: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
