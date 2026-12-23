import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/controllers/'
    'kitchen_utensils_controller.dart';
import 'package:yamt/features/kitchen_utensils/presentation/kitchen_utensil_edit_flow.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_grey_button.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Kitchen utensils page.
class KitchenUtensilsPage extends ConsumerWidget {
  /// Creates page.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(kitchenUtensilsControllerProvider, _logLoadErrorOnce);

    final l10n = AppLocalizations.of(context)!;
    final utensilsAsync = ref.watch(kitchenUtensilsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.kitchenUtensilsPageTitle),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSizes.appBarActionMaxTextScale,
              child: KitchenUtensilGreyButton(
                icon: Icons.add_rounded,
                label: l10n.kitchenUtensilAddShort,
                onPressed: () =>
                    unawaited(KitchenUtensilEditFlow.add(context, ref)),
              ),
            ),
          ),
        ],
      ),
      body: utensilsAsync.when(
        data: (utensils) {
          if (utensils.isEmpty) {
            return Center(
              child: Padding(
                padding: AppInsets.pageLarge,
                child: Text(
                  l10n.kitchenUtensilsEmptyState,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
            ),
            itemCount: (utensils.length + 1) ~/ 2,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, row) {
              // Two tiles beside each other, as tall as the taller one.
              final pair = utensils.skip(row * 2).take(2).toList();
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    for (final utensil in pair)
                      Expanded(
                        child: KitchenUtensilTile(
                          key: ValueKey(utensil.id),
                          utensil: utensil,
                          onTap: () => unawaited(
                            KitchenUtensilEditFlow.edit(context, ref, utensil),
                          ),
                        ),
                      ),
                    if (pair.length == 1) const Spacer(),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: SizedBox.square(
            dimension: AppSizes.inlineProgressIndicator,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.progressStrokeWidth,
            ),
          ),
        ),
        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: AppInsets.pageLarge,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: AppInsets.card,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.wifi_tethering_error_rounded,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.kitchenUtensilsLoadFailed,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: () => ref
                            .read(kitchenUtensilsControllerProvider.notifier)
                            .refresh(),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.inventoryRetryAction),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _logLoadErrorOnce(
    AsyncValue<List<KitchenUtensil>>? previous,
    AsyncValue<List<KitchenUtensil>> next,
  ) {
    final nextError = next.asError;
    if (nextError == null) {
      return;
    }

    final previousError = previous?.asError;
    final unchangedError = identical(previousError?.error, nextError.error);
    final unchangedStack = previousError?.stackTrace == nextError.stackTrace;
    if (unchangedError && unchangedStack) {
      return;
    }

    developer.log(
      'Failed to load kitchen utensils.',
      name: 'KitchenUtensilsPage',
      error: nextError.error,
      stackTrace: nextError.stackTrace,
    );
  }
}
