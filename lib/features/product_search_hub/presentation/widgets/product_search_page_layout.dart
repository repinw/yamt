import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_receipt_line.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_receipt_line_strip.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_stock_note.dart';

/// The search page from top to bottom: the search field, the receipt line the
/// search is for, the open camera (#350, K92, K97), the note that the Vorrat
/// could not be read, and [list].
///
/// The field always has its full height. On a low page, as in landscape, what
/// stands between it and [list] scrolls and starts at its end, where the frame
/// and the lamp of the camera are, so [list] keeps some height.
class ProductSearchPageLayout extends StatelessWidget {
  /// Creates the layout.
  const new({
    required this.topBar,
    required this.line,
    required this.scanner,
    required this.showsStockNote,
    required this.list,
    super.key,
  });

  /// The search field with its scan button.
  final Widget topBar;

  /// The receipt line; null in every other way in.
  final ProductSearchReceiptLine? line;

  /// The camera while it is open.
  final Widget? scanner;

  /// Whether the Vorrat could not be read.
  final bool showsStockNote;

  /// The list with the actions; takes the rest of the page.
  final Widget list;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        // Nothing below, as the list brings its own room (K83), and little
        // above, so three hits stay whole (K58).
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.tight,
          AppSpacing.xl,
          0,
        ),
        child: topBar,
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, rest) => Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    0,
                    rest.maxHeight - AppSizes.productSearchListMinHeight,
                  ),
                ),
                child: SingleChildScrollView(
                  reverse: true,
                  child: _aboveList(),
                ),
              ),
              Expanded(child: list),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _aboveList() {
    final line = this.line;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (line != null) _spaced(ProductSearchReceiptLineStrip(line: line)),
        AnimatedSize(
          duration: AppDurations.move,
          curve: AppCurves.move,
          alignment: Alignment.topCenter,
          child: scanner == null
              ? const SizedBox(width: double.infinity)
              : _spaced(scanner!),
        ),
        if (showsStockNote)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: ProductSearchStockNote(),
          ),
      ],
    );
  }

  static Widget _spaced(Widget child) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xl,
      AppSpacing.xs,
      AppSpacing.xl,
      0,
    ),
    child: child,
  );
}
