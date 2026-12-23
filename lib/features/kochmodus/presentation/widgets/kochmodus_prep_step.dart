import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Mise en place": one tile per line of the cooking, every step of the
/// recipe to read under "So geht’s", and "Alles liegt bereit", which leads to
/// the utensils.
class KochmodusPrepStep extends StatelessWidget {
  /// Creates the page of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.onGo,
    super.key,
  });

  /// Key of the main button "Alles liegt bereit".
  static const readyKey = ValueKey<String>('kochmodus-prep-ready');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// Opens another place of the bar.
  final ValueChanged<KochmodusPlace> onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final body = textTheme.bodyMedium?.copyWith(color: colors.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: AppInsets.page,
            children: [
              Text(
                l10n.kochmodusPrepTitle,
                style: textTheme.headlineSmall?.copyWith(color: colors.ink),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.kochmodusPrepLead,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
              if (view.lines.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                KochmodusStepTiles(target: target, lines: view.lines),
              ],
              if (view.run.steps.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.kochmodusPrepSteps,
                  style: textTheme.titleMedium?.copyWith(color: colors.ink),
                ),
                for (final (index, step) in view.run.steps.indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: AppSpacing.xl,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: body?.copyWith(color: colors.muted),
                          ),
                        ),
                        Expanded(child: Text(step, style: body)),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
        KochmodusStepFoot(
          children: [
            FilledButton(
              key: readyKey,
              onPressed: () => onGo(kochmodusUtensilsPlace),
              style: KochmodusStepFoot.mainButtonStyle(context),
              child: Text(l10n.kochmodusPrepReady),
            ),
          ],
        ),
      ],
    );
  }
}
