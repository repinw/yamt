import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/utils/product_image_url.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_item_icon_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Makes the picture of an item a button that opens "Icon ändern" (#967).
///
/// An item with a photo address keeps its picture as it is, also when the
/// photo fails to load.
class AppItemIconButton extends StatelessWidget {
  /// Creates the button around [child], the picture of the item [name].
  const new({
    required this.name,
    required this.icon,
    required this.child,
    this.imageUrl,
    this.isPrivate = false,
    super.key,
  });

  /// The name of the item; the choice holds for every item of this name.
  final String name;

  /// The drawn icon that the item shows now, or null for its letter.
  final String? icon;

  /// The picture.
  final Widget child;

  /// Address of the product photo, or null if the item has none.
  final String? imageUrl;

  /// Whether the item is an entry of the private list; its choice stays
  /// private.
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    if (normalizeProductImageUrl(imageUrl) != null) return child;
    return Semantics(
      container: true,
      button: true,
      label: AppLocalizations.of(context)!.itemIconChangeTitle,
      child: AppInkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          // A text field gives up its focus, so no keyboard comes back when
          // the sheet closes.
          FocusManager.instance.primaryFocus?.unfocus();
          unawaited(
            showAppItemIconSheet(
              context,
              name: name,
              icon: icon,
              isPrivate: isPrivate,
            ),
          );
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTapTarget,
            minHeight: AppSizes.minTapTarget,
          ),
          child: Center(widthFactor: 1, heightFactor: 1, child: child),
        ),
      ),
    );
  }
}
