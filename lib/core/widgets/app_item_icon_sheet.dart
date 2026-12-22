import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/provider/item_icon_drawings_update.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_progress_button.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the sheet "Icon ändern": the user picks the drawn icon of every item
/// called [name] (#967). [icon] is the one shown now.
Future<void> showAppItemIconSheet(
  BuildContext context, {
  required String name,
  required String? icon,
  required bool isPrivate,
}) => showAppSheet<void>(
  context,
  builder: (_) => _ItemIconSheet(name: name, icon: icon, isPrivate: isPrivate),
);

class _ItemIconSheet extends ConsumerStatefulWidget {
  const new({required this.name, required this.icon, required this.isPrivate});

  final String name;
  final String? icon;
  final bool isPrivate;

  @override
  ConsumerState<_ItemIconSheet> createState() => _ItemIconSheetState();
}

class _ItemIconSheetState extends ConsumerState<_ItemIconSheet> {
  late String? _picked = widget.icon;
  var _isSaving = false;
  var _failed = false;

  /// The icons of the grid. Every tile keeps its place while the sheet is
  /// open: the icons of the opening stand in the server's order, later ones at
  /// the end.
  final _icons = <String>{};

  @override
  void initState() {
    super.initState();
    ref.read(itemIconDrawingsUpdateProvider.notifier).checkForNewest();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOpening = _icons.isEmpty;
    _icons.addAll(ref.watch(itemIconDrawingsProvider).value?.keys ?? const []);
    final labels = ref.watch(itemIconLabelsProvider).value;
    final isGerman = Localizations.localeOf(context).languageCode == 'de';
    return AppSheet(
      title: widget.name,
      subtitle: l10n.itemIconChangeQuestion,
      leading: SizedBox.square(
        dimension: AppSizes.iconChoiceHeader,
        child: AppItemPicture(name: widget.name, icon: _picked),
      ),
      error: _failed ? l10n.itemIconChangeFailed : null,
      footer: AppProgressButton(
        busy: _isSaving,
        onPressed: _save,
        child: Text(l10n.itemIconChangeDone),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        // The gap above is the sheet's own, so it does not scroll away.
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: AppSizes.iconChoiceTile,
          mainAxisSpacing: AppSpacing.xs,
          crossAxisSpacing: AppSpacing.xs,
        ),
        itemCount: _icons.length,
        itemBuilder: (context, index) {
          final icon = _icons.elementAt(index);
          final label = labels?[icon];
          return _Tile(
            icon: icon,
            label: isGerman ? label?.de : label?.en,
            isSelected: icon == _picked,
            isRevealed: isOpening && icon == widget.icon,
            onTap: () => setState(() => _picked = icon),
          );
        },
      ),
    );
  }

  Future<void> _save() async {
    final picked = _picked;
    if (picked == null || picked == widget.icon) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSaving = true;
      _failed = false;
    });
    final saved = await ref
        .read(itemIconsProvider.notifier)
        .choose(widget.name, picked, isPrivate: widget.isPrivate);
    if (!mounted) return;
    final route = ModalRoute.of(context);
    // The X, the scrim or back may have closed the sheet meanwhile.
    if (route == null || !route.isActive) return;
    if (!saved) {
      setState(() {
        _isSaving = false;
        _failed = true;
      });
    } else if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      // Another route covers the sheet: it goes from below that one.
      Navigator.of(context).removeRoute(route);
    }
  }
}

class _Tile extends StatefulWidget {
  const new({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isRevealed,
    required this.onTap,
  });

  final String icon;
  final String? label;
  final bool isSelected;

  /// Whether the sheet opens scrolled to this tile, if it stands below the
  /// part of the grid that shows without scrolling. Read once, when the tile
  /// comes to be.
  final bool isRevealed;
  final VoidCallback onTap;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  @override
  void initState() {
    super.initState();
    if (!widget.isRevealed) return;
    // After the first frame, in which the sheet still stands below the screen,
    // so the scroll is not seen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      container: true,
      button: true,
      selected: widget.isSelected,
      label: widget.label,
      child: AppInkWell(
        borderRadius: radius,
        onTap: widget.onTap,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: widget.isSelected
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: AppSizes.selectedBorder,
                  )
                : null,
          ),
          // No name: a letter must not stand in for a tile that loads.
          child: AppItemPicture(name: '', icon: widget.icon),
        ),
      ),
    );
  }
}
