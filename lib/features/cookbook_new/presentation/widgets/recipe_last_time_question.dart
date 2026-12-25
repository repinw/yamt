import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/application/last_time_answers.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Letztes Mal 850 g bei 6 Portionen. So lassen?" under an ingredient of
/// "Wie letztes Mal", with its two answers.
class RecipeLastTimeQuestion extends ConsumerWidget {
  /// Creates the [question] of the line at [place] of the cooking [cookingId].
  const new({
    required this.cookingId,
    required this.place,
    required this.question,
    required this.cookedPortions,
    super.key,
  });

  /// The last cooking.
  final String cookingId;

  /// The line's place in "Wie letztes Mal".
  final int place;

  /// What the line asks.
  final LastTimeQuestion question;

  /// The portions of the last cooking.
  final int cookedPortions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    LastTimeAnswersState answers() =>
        ref.read(lastTimeAnswersStateProvider(cookingId).notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recipeVersionKeepAmountQuestion(question.amount, cookedPortions),
          style: textTheme.bodySmall?.copyWith(
            color: FoodLabelColors.of(context).ink,
          ),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            OutlinedButton(
              onPressed: () => answers().keep(place),
              child: Text(l10n.recipeVersionKeepAmount(question.amount)),
            ),
            TextButton(
              onPressed: () => answers().useOriginal(place),
              child: Text(
                l10n.recipeVersionOriginalAmount(question.originalAmount),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
