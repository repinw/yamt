import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_pick_sort_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Neu dazu" or "A–Z" at the right of "Alles im Vorrat".
class KochmodusPickSort extends ConsumerWidget {
  /// Creates the control.
  const new({super.key});

  /// Key of the control.
  static const sortKey = ValueKey<String>('kochmodus-pick-sort');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final byName = ref.watch(kochmodusPickSortControllerProvider);
    return PopupMenuButton<bool>(
      key: sortKey,
      initialValue: byName,
      onSelected: (choice) => unawaited(
        ref
            .read(kochmodusPickSortControllerProvider.notifier)
            .select(byName: choice),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(value: false, child: Text(l10n.kochmodusPickerNewest)),
        PopupMenuItem(value: true, child: Text(l10n.kochmodusPickerSortAZ)),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              byName ? l10n.kochmodusPickerSortAZ : l10n.kochmodusPickerNewest,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.ink),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: colors.ink),
          ],
        ),
      ),
    );
  }
}
