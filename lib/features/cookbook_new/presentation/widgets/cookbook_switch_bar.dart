import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_row_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_page_button.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The three buttons that choose the row of cards; exactly one is chosen.
/// Large text wraps them onto more lines.
class CookbookSwitchBar extends ConsumerWidget {
  /// Creates the buttons.
  const new({super.key});

  /// Key of the button of [row].
  static ValueKey<String> buttonKey(CookbookRow row) =>
      ValueKey<String>('cookbook-switch-${row.name}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = ref.watch(cookbookRowControllerProvider);

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final row in CookbookRow.values)
          _SwitchButton(
            key: buttonKey(row),
            label: switch (row) {
              CookbookRow.recent => l10n.cookbookSortLastCooked,
              CookbookRow.favourites => l10n.cookbookSwitchFavorites,
              CookbookRow.templates => l10n.cookbookSwitchTemplates,
            },
            selected: row == chosen,
            onPressed: () => unawaited(
              ref.read(cookbookRowControllerProvider.notifier).choose(row),
            ),
          ),
      ],
    );
  }
}

class _SwitchButton extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    label: label,
    onTap: onPressed,
    excludeSemantics: true,
    child: CookbookPageButton(
      label: label,
      selected: selected,
      onPressed: onPressed,
    ),
  );
}
