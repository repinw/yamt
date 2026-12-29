import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/device/voice_search_service.dart';
import 'package:yamt/core/widgets/app_responsive_viewport.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_decoration.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_list_view_preferences.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Search field of the Vorrat list with the Sortieren button and the
/// Liste/Kacheln switch.
class InventoryListTopControlsSliver extends StatelessWidget {
  /// The inventory list top controls sliver.
  const new({
    required this.showSearch,
    required this.searchController,
    required this.enabled,
    required this.onSearchChanged,
    required this.onShowSort,
    required this.viewMode,
    required this.onToggleViewMode,
    required this.voiceSearchService,
    required this.voiceSearchController,
    required this.l10n,
    super.key,
  });

  /// The show search.
  final bool showSearch;

  /// The search controller.
  final TextEditingController searchController;

  /// Whether Sortieren and the layout switch work. The search field always
  /// works, also in the selection mode (#654).
  final bool enabled;

  /// The on search changed.
  final ValueChanged<String> onSearchChanged;

  /// Opens the Sortieren sheet.
  final VoidCallback onShowSort;

  /// Current layout; the switch shows the icon of the other one.
  final InventoryListViewMode viewMode;

  /// Switches between list and tiles.
  final VoidCallback onToggleViewMode;

  /// The voice search service.
  final VoiceSearchService voiceSearchService;

  /// The voice search controller.
  final TextVoiceSearchController voiceSearchController;

  /// The l10n.
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    if (!showSearch) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    // Stays at the top while the list scrolls below it.
    // It is as high as the field, which grows with the text size.
    return PinnedHeaderSliver(
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Padding(
          padding: responsivePagePadding(
            context,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: TextVoiceSearchBar(
            controller: searchController,
            fieldKey: const Key('inventory_list_search_field'),
            voiceButtonKey: const Key('inventory_list_voice_search_button'),
            clearButtonKey: const Key('inventory_list_search_clear_button'),
            onChanged: onSearchChanged,
            voiceSearchService: voiceSearchService,
            voiceSearchController: voiceSearchController,
            hintText: l10n.inventorySearchHint,
            trailingActions: [
              _SearchToolButton(
                key: const Key('inventory_list_sort_button'),
                enabled: enabled,
                icon: Icons.swap_vert_rounded,
                tooltip: l10n.inventorySortAction,
                onPressed: onShowSort,
              ),
              _ViewModeButton(
                enabled: enabled,
                viewMode: viewMode,
                onPressed: onToggleViewMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tonal button with only an icon, as high as the field beside it; its word
/// is the tooltip.
class _SearchToolButton extends StatelessWidget {
  const new({
    required this.enabled,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final bool enabled;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.compactSearchControlHeight,
      height: textVoiceSearchHeight(context),
      child: IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon, size: AppSizes.compactSearchSettingsIcon),
      ),
    );
  }
}

/// Switch between rows and tiles. It shows the icon of the layout it
/// switches to; the word is its tooltip.
class _ViewModeButton extends StatelessWidget {
  const new({
    required this.enabled,
    required this.viewMode,
    required this.onPressed,
  });

  final bool enabled;
  final InventoryListViewMode viewMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showsList = viewMode == InventoryListViewMode.list;
    return _SearchToolButton(
      key: const Key('inventory_list_view_mode_button'),
      enabled: enabled,
      icon: showsList ? Icons.grid_view_rounded : Icons.view_agenda_rounded,
      tooltip: showsList
          ? l10n.inventoryViewTilesAction
          : l10n.inventoryViewListAction,
      onPressed: onPressed,
    );
  }
}
