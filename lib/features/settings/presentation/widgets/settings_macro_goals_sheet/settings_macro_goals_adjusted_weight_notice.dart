import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Number of lines the long adjusted-weight note shows before "More".
const _collapsedLines = 2;

/// Explains that protein and fat use an adjusted body weight, with a medical
/// disclaimer. Shown only above a BMI of 25. It shows two lines; "More"
/// shows the rest.
class SettingsMacroGoalsAdjustedWeightNotice extends StatefulWidget {
  /// Creates the adjusted-weight notice.
  const new({required this.adjustedWeightKg, super.key});

  /// Key of the "More" and "Less" button.
  static const toggleKey = Key('settings_macro_goals_notice_toggle');

  /// Body weight the macro targets are measured against.
  final double adjustedWeightKg;

  @override
  State<SettingsMacroGoalsAdjustedWeightNotice> createState() =>
      _SettingsMacroGoalsAdjustedWeightNoticeState();
}

class _SettingsMacroGoalsAdjustedWeightNoticeState
    extends State<SettingsMacroGoalsAdjustedWeightNotice> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final noteStyle = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final note = l10n.macroAdjustedWeightNote(
      widget.adjustedWeightKg.round().toString(),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppSizes.iconSmall,
          color: colors.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final overflows = _overflows(
                context,
                note,
                noteStyle,
                constraints.maxWidth,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note,
                    maxLines: _expanded ? null : _collapsedLines,
                    overflow: _expanded ? null : TextOverflow.ellipsis,
                    style: noteStyle,
                  ),
                  if (overflows)
                    AppInkWell(
                      key: SettingsMacroGoalsAdjustedWeightNotice.toggleKey,
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSizes.minTapTarget,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            _expanded
                                ? l10n.settingsMacroGoalsNoticeLess
                                : l10n.settingsMacroGoalsNoticeMore,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// Whether [text] needs more than [_collapsedLines] lines in [maxWidth].
  bool _overflows(
    BuildContext context,
    String text,
    TextStyle? style,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: _collapsedLines,
    )..layout(maxWidth: maxWidth);
    final exceeded = painter.didExceedMaxLines;
    painter.dispose();
    return exceeded;
  }
}
