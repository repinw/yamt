import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/drag_to_dismiss.dart';

/// The frame of "Produkt ersetzen" (K68, K69): the search as a sheet from the
/// bottom, over the dimmed page of the food it replaces.
///
/// It keeps its height whatever [child] shows; the search scrolls inside its
/// own list, so this is not an `AppSheet`. Its route lets the page below show
/// through. A tap on the dimmed strip, system back, and a drag down close it.
class ProductSearchReplaceSheet extends StatelessWidget {
  /// Creates the sheet around [child].
  const new({required this.child, super.key});

  /// Key of the surface of the sheet.
  static const sheetKey = Key('replace_search_sheet');

  /// Key of the drag handle.
  static const handleKey = Key('replace_sheet_handle');

  /// The search.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    final height =
        (MediaQuery.sizeOf(context).height -
            MediaQuery.viewPaddingOf(context).top) *
        AppSheetTokens.searchSheetHeightFactor;
    return Stack(
      children: [
        FadeTransition(
          opacity: animation,
          child: ModalBarrier(
            color: theme.colorScheme.scrim.withValues(
              alpha: AppOpacities.modalBarrier,
            ),
            semanticsLabel: MaterialLocalizations.of(context)
                .modalBarrierDismissLabel,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SlideTransition(
            position: animation.drive(
              Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: DragToDismiss(
              child: SizedBox(
                height: height,
                child: Material(
                  key: sheetKey,
                  // The surface the search is drawn for.
                  color: theme.scaffoldBackgroundColor,
                  shape: theme.bottomSheetTheme.shape,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      const AppSheetHandle(key: handleKey),
                      Expanded(
                        child: MediaQuery.removePadding(
                          context: context,
                          removeTop: true,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
