import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_card.dart';

/// How a hint looks: a calm card or a red tinted one.
enum AppHintTone {
  /// The card look with the accent button.
  info,

  /// The error container with a red icon and a red main button.
  error,
}

/// A button of a hint: its label and what a tap does.
typedef AppHintAction = ({String label, VoidCallback onPressed});

/// A hint at the top of a page: an icon column on the left, the text on its
/// right, and up to two buttons in a wrapping row below the text.
///
/// The first button is the main action, the second is tonal. While [busy] a
/// spinner stands in the place of the icon.
class AppHintCard extends StatelessWidget {
  /// Creates a hint with [text].
  const new({
    required this.text,
    this.icon,
    this.tone = AppHintTone.info,
    this.busy = false,
    this.actions = const [],
    super.key,
  });

  /// Key of the icon.
  static const iconKey = Key('app_hint_icon');

  /// Key of the spinner that replaces the icon.
  static const spinnerKey = Key('app_hint_spinner');

  /// Key of the text.
  static const textKey = Key('app_hint_text');

  /// Key of the button at [index].
  static Key actionKey(int index) => Key('app_hint_action_$index');

  /// The hint; it wraps and is never cut.
  final String text;

  /// The icon of the icon column.
  final IconData? icon;

  /// Whether the hint informs or reports an error.
  final AppHintTone tone;

  /// Whether the work of the hint runs; shows the spinner in place of the
  /// icon.
  final bool busy;

  /// The buttons, at most two.
  final List<AppHintAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isError = tone == AppHintTone.error;
    final body = _HintBody(
      text: text,
      icon: icon,
      isError: isError,
      busy: busy,
      actions: actions,
    );
    if (!isError) {
      return AppCard(child: body);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(padding: AppInsets.card, child: body),
    );
  }
}

class _HintBody extends StatelessWidget {
  const new({
    required this.text,
    required this.icon,
    required this.isError,
    required this.busy,
    required this.actions,
  });

  final String text;
  final IconData? icon;
  final bool isError;
  final bool busy;
  final List<AppHintAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = this.icon;
    final iconColor = isError ? colors.error : colors.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        if (busy)
          const SizedBox.square(
            dimension: AppSizes.iconMedium,
            child: Center(
              child: SizedBox.square(
                key: AppHintCard.spinnerKey,
                dimension: AppSizes.inlineProgressIndicator,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.progressStrokeWidth,
                ),
              ),
            ),
          )
        else if (icon != null)
          Icon(
            icon,
            key: AppHintCard.iconKey,
            size: AppSizes.iconMedium,
            color: iconColor,
          ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Text(
                text,
                key: AppHintCard.textKey,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isError ? colors.onErrorContainer : colors.onSurface,
                ),
              ),
              if (actions.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (var i = 0; i < actions.length; i++)
                      _HintButton(
                        index: i,
                        action: actions[i],
                        isError: isError,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HintButton extends StatelessWidget {
  const new({
    required this.index,
    required this.action,
    required this.isError,
  });

  final int index;
  final AppHintAction action;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = Text(action.label);
    if (index > 0) {
      return FilledButton.tonal(
        key: AppHintCard.actionKey(index),
        onPressed: action.onPressed,
        child: label,
      );
    }
    return FilledButton(
      key: AppHintCard.actionKey(index),
      onPressed: action.onPressed,
      style: isError
          ? FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            )
          : null,
      child: label,
    );
  }
}
