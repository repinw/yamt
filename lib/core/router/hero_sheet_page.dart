import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sheet_constants.dart';
import 'package:yamt/core/widgets/drag_to_dismiss.dart';

/// Page that shows its child as a bottom sheet on a transparent page route.
///
/// Unlike a modal bottom sheet route, this is a [PageRoute], so [Hero]
/// widgets fly between the page below and the sheet. The sheet fades and
/// slides in while the hero lands, and a downward drag closes it.
class HeroSheetPage<T> extends Page<T> {
  /// Creates a hero sheet page.
  const new({required this.child, super.key});

  /// Sheet content. It positions itself, usually at the bottom.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _HeroSheetRoute<T>(page: this);
}

class _HeroSheetRoute<T> extends PageRoute<T> {
  new({required HeroSheetPage<T> page}) : super(settings: page);

  HeroSheetPage<T> get _page => settings as HeroSheetPage<T>;

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor {
    final context = navigator?.context;
    if (context == null) {
      return null;
    }
    return Theme.of(context).colorScheme.scrim
        .withValues(alpha: AppOpacities.modalBarrier);
  }

  @override
  String? get barrierLabel {
    final context = navigator?.context;
    if (context == null) {
      return null;
    }
    return MaterialLocalizations.of(context).modalBarrierDismissLabel;
  }

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => AppSheetTokens.heroSheetTransition;

  @override
  Duration get reverseTransitionDuration =>
      AppSheetTokens.heroSheetReverseTransition;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return DragToDismiss(child: _page.child);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, AppSheetTokens.heroSheetEntranceOffset),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
