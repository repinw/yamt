import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/kitchen_utensil_edit_flow.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_actions.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_place.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_pot_pick.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_counted_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_pot_tile.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Utensilien": "Worin kochst du?" with its reason, the household's utensils
/// as tiles with their empty weight, "Ohne Topf", "Zurück" to "Bereitlegen"
/// and "Weiter · Kochen", which says what is missing while nothing is chosen.
///
/// What is chosen comes in as [pick] and is kept by the page until it is
/// stored. A utensil the cook adds here is chosen at once, like a tap on its
/// tile; one that is gone again, as after the undo of adding it, is not.
class KochmodusPotsStep extends ConsumerWidget {
  /// Creates the step of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    required this.pick,
    required this.onPick,
    required this.onGo,
    super.key,
  });

  /// Key of the tile that adds a utensil.
  static const addKey = ValueKey<String>('kochmodus-pots-add');

  /// Key of "Weiter".
  static const nextKey = ValueKey<String>('kochmodus-pots-next');

  /// Key of the tile of the utensil [utensilId].
  static ValueKey<String> potKey(String utensilId) =>
      ValueKey<String>('kochmodus-pots-pot-$utensilId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// What is chosen.
  final KochmodusPotPick pick;

  /// Changes the choice, on the one chosen now.
  final ValueChanged<KochmodusPotPick Function(KochmodusPotPick pick)> onPick;

  /// Opens another place of the bar.
  final ValueChanged<KochmodusPlace> onGo;

  void _toggle(KitchenUtensil utensil) => onPick(
    (pick) => (
      counted: false,
      utensilIds: pick.utensilIds.contains(utensil.id)
          ? [
              for (final id in pick.utensilIds)
                if (id != utensil.id) id,
            ]
          : [...pick.utensilIds, utensil.id],
    ),
  );

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final utensilId = await KitchenUtensilEditFlow.add(
      context,
      ref,
      title: AppLocalizations.of(context)!.kochmodusPotsAdd,
    );
    if (!context.mounted || utensilId == null) return;
    onPick(
      (pick) => (counted: false, utensilIds: [...pick.utensilIds, utensilId]),
    );
  }

  Future<void> _next(BuildContext context, List<KitchenUtensil> chosen) {
    final counted = pick.counted;
    return KochmodusActionFlow.run(
      context,
      target,
      (controller) =>
          counted ? controller.chooseCounted() : controller.choosePots(chosen),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final chosen = kochmodusPickedUtensils(view, pick);
    final ready = kochmodusPickReady(view, pick);
    final tiles = [
      for (final utensil in view.utensils)
        KochmodusPotTile(
          key: KochmodusPotsStep.potKey(utensil.id),
          name: _utensilName(l10n, utensil),
          sub: l10n.kochmodusPotEmptyWeight(utensil.weightGrams),
          imagePath: utensil.imageStoragePath,
          selected: pick.utensilIds.contains(utensil.id),
          onTap: () => _toggle(utensil),
        ),
      KochmodusPotTile(
        key: KochmodusPotsStep.addKey,
        name: l10n.kochmodusPotsAdd,
        selected: false,
        isAdd: true,
        onTap: () => unawaited(_add(context, ref)),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: AppInsets.page,
            children: [
              Text(
                l10n.kochmodusPotsTitle,
                style: textTheme.headlineSmall?.copyWith(color: colors.ink),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.kochmodusPotsLeadEmpty,
                style: textTheme.bodyMedium?.copyWith(color: colors.muted),
              ),
              const SizedBox(height: AppSpacing.md),
              for (var i = 0; i < tiles.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.xs,
                      children: [
                        Expanded(child: tiles[i]),
                        Expanded(
                          child: i + 1 < tiles.length
                              ? tiles[i + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              KochmodusCountedRow(
                selected: pick.counted,
                onTap: () =>
                    onPick((_) => (counted: true, utensilIds: const [])),
              ),
              if (ready) ...[
                const SizedBox(height: AppSpacing.xs),
                _ResultLine(
                  label: l10n.kochmodusPotsResultLabel,
                  result: _result(l10n, chosen),
                ),
              ],
            ],
          ),
        ),
        KochmodusStepFoot(
          children: [
            KochmodusBackRow(
              onBack: view.isFree ? null : () => onGo(kochmodusReadyPlace),
              main: FilledButton(
                key: KochmodusPotsStep.nextKey,
                onPressed: ready && !view.busy
                    ? () => unawaited(_next(context, chosen))
                    : null,
                style: KochmodusStepFoot.mainButtonStyle(context),
                child: Text(
                  ready
                      ? l10n.kochmodusPotsNextCook
                      : l10n.kochmodusPotsChooseHint,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _result(AppLocalizations l10n, List<KitchenUtensil> chosen) {
    if (pick.counted) return l10n.kochmodusPotsResultCounted;
    return switch (chosen) {
      [final pot] => l10n.kochmodusPotsResultTogether(_utensilName(l10n, pot)),
      _ => l10n.kochmodusPotsResultSeparate(chosen.length),
    };
  }
}

String _utensilName(AppLocalizations l10n, KitchenUtensil utensil) =>
    switch (utensil.name?.trim()) {
      final name? when name.isNotEmpty => name,
      _ => l10n.kitchenUtensilUnnamedLabel,
    };

/// "Ergibt:" and what comes out of the choice, in bold.
class _ResultLine extends StatelessWidget {
  const new({required this.label, required this.result});

  final String label;
  final String result;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: AppGraphit.chipIcon,
          color: colors.muted,
        ),
        Text(label, style: style?.copyWith(color: colors.muted)),
        Expanded(
          child: Text(result, style: style?.copyWith(color: colors.ink)),
        ),
      ],
    );
  }
}
