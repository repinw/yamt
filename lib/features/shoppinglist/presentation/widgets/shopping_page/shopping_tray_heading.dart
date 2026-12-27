import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_line_cut.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where the tiles of the tray come from.
enum ShoppingTraySource {
  /// Ticked entries, then what the stock runs out of.
  recent,

  /// The favorites.
  favorites,

  /// What the plans need and what the stock runs out of.
  stock,
}

/// The line under the input: the three words and "Alle N", or, while
/// something is typed, what OK puts on the list.
class ShoppingTrayHeading extends StatelessWidget {
  /// Creates the line.
  const new({
    required this.source,
    required this.typedItem,
    required this.moreLabel,
    required this.onSource,
    required this.onMore,
    super.key,
  });

  /// The picked word.
  final ShoppingTraySource source;

  /// What OK puts on the list; null while nothing is typed.
  final String? typedItem;

  /// "Alle 113" or "Weniger"; null when all tiles show anyway.
  final String? moreLabel;

  /// Called with the word the user picks.
  final ValueChanged<ShoppingTraySource> onSource;

  /// Shows all tiles, or fewer again.
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    if (typedItem case final item?) return _hint(context, item);
    return LayoutBuilder(builder: _wordsLine);
  }

  Widget _wordsLine(BuildContext context, BoxConstraints room) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labels = {
      ShoppingTraySource.recent: l10n.shoppingTrayRecent,
      ShoppingTraySource.favorites: l10n.shoppingAddFavoritesTitle,
      ShoppingTraySource.stock: l10n.shoppingTrayRunningOut,
    };
    final words = Wrap(
      spacing: AppSpacing.md,
      children: [
        for (final of in ShoppingTraySource.values)
          _word(
            context,
            key: switch (of) {
              ShoppingTraySource.recent => ShoppingListPageKeys.trayRecent,
              ShoppingTraySource.favorites =>
                ShoppingListPageKeys.trayFavorites,
              ShoppingTraySource.stock => ShoppingListPageKeys.trayStock,
            },
            label: labels[of]!,
            isPicked: of == source,
            color: of == source ? colors.onSurface : colors.onSurfaceVariant,
            onTap: () => onSource(of),
          ),
      ],
    );
    final label = moreLabel;
    if (label == null) return words;
    final more = _word(
      context,
      key: ShoppingListPageKeys.trayMore,
      label: label,
      color: colors.secondary,
      onTap: onMore,
    );
    final measure = lineMeasure(context, theme.textTheme.labelLarge);
    final oneLine = [...labels.values, label].fold(
      AppSpacing.md * (labels.length - 1) + AppSpacing.xs,
      (width, text) => width + measure.width(text),
    );
    measure.dispose();
    if (oneLine <= room.maxWidth) {
      return Row(
        children: [
          Expanded(child: words),
          const SizedBox(width: AppSpacing.xs),
          more,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        words,
        Align(alignment: AlignmentDirectional.centerEnd, child: more),
      ],
    );
  }

  Widget _hint(BuildContext context, String item) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Container(
      key: ShoppingListPageKeys.trayHint,
      constraints: const BoxConstraints(minHeight: AppShopping.trayWordHeight),
      alignment: AlignmentDirectional.centerStart,
      child: LayoutBuilder(
        builder: (context, room) {
          final measure = lineMeasure(context, style);
          final line = shoppingOneLine(
            AppLocalizations.of(context)!.shoppingTrayOkAdds(item),
            room.maxWidth,
            measure.width,
          );
          measure.dispose();
          return Text(line, maxLines: 1, style: style);
        },
      ),
    );
  }

  Widget _word(
    BuildContext context, {
    required Key key,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isPicked = false,
  }) => Semantics(
    button: true,
    selected: isPicked,
    child: AppInkWell(
      key: key,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppShopping.trayWordHeight,
        ),
        // As wide as the word, so that the words share a line.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  width: AppShopping.strongLine,
                  color: isPicked
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: color),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
