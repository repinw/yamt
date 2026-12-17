import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_card.dart';

/// Card row of something still on its way into the Vorrat: a
/// picture, a name, a status, an optional [detail] line, and one button.
class CookbookRunningCard extends StatelessWidget {
  /// Creates the row.
  const new({
    required this.picture,
    required this.name,
    required this.status,
    required this.action,
    required this.onAction,
    required this.attention,
    this.detail,
    this.actionKey,
    super.key,
  });

  /// Words [time]: its time of day when it is on the day of [now], else its
  /// day, since a pot can stay open for days.
  static String timeOrDay(BuildContext context, DateTime time, DateTime now) {
    final localizations = MaterialLocalizations.of(context);
    final local = time.toLocal();
    return keepTogether(
      DateUtils.isSameDay(local, now)
          ? localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local))
          : localizations.formatShortMonthDay(local),
    );
  }

  /// The picture, already sized.
  final Widget picture;

  /// The meal's name.
  final String name;

  /// Where it stands.
  final String status;

  /// Who and since when, under the status.
  final String? detail;

  /// Whether [status] asks for the cook's attention.
  final bool attention;

  /// The button's label.
  final String action;

  /// Called by the button.
  final VoidCallback onAction;

  /// Key of the button.
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final detail = this.detail;
    // The button goes under the text when the text would have to squeeze
    // beside it.
    return AppCard(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: [
              picture,
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(
                      name,
                      style: textTheme.titleMedium?.copyWith(color: colors.ink),
                    ),
                    Text(
                      status,
                      style: textTheme.labelMedium?.copyWith(
                        color: attention ? colors.low : colors.ink,
                      ),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          FilledButton.tonal(
            key: actionKey,
            onPressed: onAction,
            child: Text(action),
          ),
        ],
      ),
    );
  }
}
