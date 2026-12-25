import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/home_bottom_nav_bar.dart';
import 'package:yamt/core/widgets/measure_only.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_buttons.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_keyboard.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_plan_button.dart';

/// Full-screen frame of the eat page: a top row with close, time, and plan,
/// then the scrolling head of the food and content, and the confirm button
/// at the bottom.
class EatPageScaffold extends StatefulWidget {
  /// Creates the eat page frame.
  const new({
    required this.whenControl,
    required this.children,
    required this.confirmButtonKey,
    required this.onConfirm,
    required this.cancelButtonKey,
    this.kcal,
    this.confirmLabel,
    this.secondaryLabel,
    this.secondaryButtonKey,
    this.onSecondary,
    this.confirmHint,
    this.onPlan,
    this.onPlanDays,
    this.planEnabled = true,
    this.planHidden = false,
    this.onStore,
    this.onDiary,
    this.onDelete,
    this.deleteTooltip,
    this.isPlan = false,
    this.isDocked = false,
    this.dockAmount,
    this.head,
    super.key,
  });

  /// The head of a page about a food or meal, which scrolls with the
  /// content below the top row. Only the top row stays in place.
  final EatHead? head;

  /// Whether the buttons stand in the dock, which sits on the keyboard.
  final bool isDocked;

  /// The amount in the dock, above the buttons.
  final EatDockAmount? dockAmount;

  /// Control for the day and meal, shown top right.
  final Widget whenControl;

  /// Page content.
  final List<Widget> children;

  /// Calories of the entered amount, shown on the confirm button of a page
  /// without a [head], which shows them itself. Hidden when unknown.
  final double? kcal;

  /// Key of the confirm button.
  final Key confirmButtonKey;

  /// Called by the confirm button. The button is disabled when null.
  final VoidCallback? onConfirm;

  /// Text of the confirm button. Defaults to "Ins Tagebuch", or "Einplanen"
  /// when [isPlan] is set.
  final String? confirmLabel;

  /// Whether the confirm button saves a plan for a later day.
  final bool isPlan;

  /// Key of the close button. The button closes the page like the system
  /// back button, so a `PopScope` around the page applies to it.
  final Key cancelButtonKey;

  /// Text of an optional second button.
  final String? secondaryLabel;

  /// Key of the second button.
  final Key? secondaryButtonKey;

  /// Key of the second button when it is "Noch etwas".
  static const moreButtonKey = Key('eat_page_more_button');

  /// Called by the second button.
  final VoidCallback? onSecondary;

  /// Small grey line above the buttons, such as what is still missing.
  final String? confirmHint;

  /// Called by the plan button next to the day and meal control. Without it,
  /// the page has no plan button.
  final VoidCallback? onPlan;

  /// Called by the arrow of the plan button, which plans several days. Without
  /// it, or without [onPlan], the plan button has no arrow.
  final VoidCallback? onPlanDays;

  /// Whether the plan button can be tapped. A page with a plan button that
  /// cannot plan yet, such as without calories, sets it to false.
  final bool planEnabled;

  /// Whether the page hides a plan button that it shows at other times, such
  /// as after a change. The button then keeps its place unseen, so the top row
  /// keeps its height and the content below does not jump. Has no effect
  /// while [onPlan] is set.
  final bool planHidden;

  /// Key of the plan button.
  static const Key planButtonKey = EatPagePlanButton.planKey;

  /// Called by the "In den Vorrat" button left of the confirm button, which
  /// puts the food into the Vorrat instead. Without it, the button is hidden.
  final VoidCallback? onStore;

  /// Key of the "In den Vorrat" button.
  static const Key storeButtonKey = EatPageButtons.storeKey;

  /// Called by the "Ins Tagebuch" button left of the confirm button, which eats
  /// the food instead. Without it, the button is hidden.
  final VoidCallback? onDiary;

  /// Key of the "Ins Tagebuch" button.
  static const Key diaryButtonKey = EatPageButtons.diaryKey;

  /// Called by the delete button, left of all others. Without it, the
  /// button is hidden.
  final VoidCallback? onDelete;

  /// Tooltip of the delete button. Defaults to "Eintrag entfernen".
  final String? deleteTooltip;

  /// Key of the delete button.
  static const Key deleteButtonKey = EatPageButtons.deleteKey;

  @override
  State<EatPageScaffold> createState() => _EatPageScaffoldState();
}

class _EatPageScaffoldState extends State<EatPageScaffold> {
  // The portion list of the dock ends below the top row.
  final GlobalKey<State<StatefulWidget>> _topRowKey = GlobalKey();
  var _startsOver = 0;

  @override
  Widget build(BuildContext context) {
    final EatPageScaffold(
      :head,
      :isDocked,
      :dockAmount,
      :onPlan,
      :planHidden,
      :cancelButtonKey,
    ) = widget;
    final colors = FoodLabelColors.of(context);
    final planButton = onPlan == null && !planHidden
        ? null
        : EatPagePlanButton(
            onPlan: onPlan,
            onPlanDays: widget.onPlanDays,
            enabled: widget.planEnabled,
            // The top row of a head has the word alone.
            showsIcon: head == null,
          );

    final buttons = EatPageButtons(
      kcal: widget.kcal,
      confirmButtonKey: widget.confirmButtonKey,
      onConfirm: widget.onConfirm,
      confirmLabel: widget.confirmLabel,
      isPlan: widget.isPlan,
      secondaryLabel: widget.secondaryLabel,
      secondaryButtonKey: widget.secondaryButtonKey,
      onSecondary: widget.onSecondary,
      confirmHint: widget.confirmHint,
      onStore: widget.onStore,
      onDiary: widget.onDiary,
      onDelete: widget.onDelete,
      deleteTooltip: widget.deleteTooltip,
      isDocked: isDocked,
    );

    Widget page(BuildContext context, VoidCallback onClose) {
      final close = IconButton(
        key: cancelButtonKey,
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: onClose,
        icon: Icon(Icons.close_rounded, color: colors.ink),
      );
      final content = Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xs,
          AppSpacing.xxl,
          // The end of a head page scrolls clear of the fade.
          head == null ? AppSpacing.xl : EatPageHeader.fadeHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xxl,
          children: widget.children,
        ),
      );
      final bar = isDocked
          ? EatDock(
              amount: dockAmount,
              buttons: buttons,
              topRowKey: _topRowKey,
              onStartOver: () => setState(() => _startsOver++),
            )
          : SafeArea(
              top: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.rule)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  child: buttons,
                ),
              ),
            );

      return Scaffold(
        backgroundColor: colors.paper,
        body: SafeArea(
          bottom: false,
          child: EatPageHeader(
            head: head,
            topRow: (
              close: close,
              when: widget.whenControl,
              plan: onPlan == null && planButton != null
                  ? MeasureOnly(child: planButton)
                  : planButton,
            ),
            topRowKey: _topRowKey,
            // The body below has no inset left to read.
            keyboardInset: MediaQuery.viewInsetsOf(context).bottom,
            startsOver: _startsOver,
            child: content,
          ),
        ),
        // Snack bars of this page float above the buttons instead of
        // covering them.
        bottomNavigationBar: head == null
            ? bar
            // The part under a head fades out above the buttons.
            : HomeBarBackdrop(
                fadeHeight: EatPageHeader.fadeHeight,
                fadeKey: const Key('eat_page_scroll_fade'),
                child: bar,
              ),
      );
    }

    if (!isDocked) {
      // maybePop lets a PopScope of the page, such as one that holds the page
      // while it saves, keep it open.
      return page(context, () => Navigator.of(context).maybePop());
    }
    return EatPageKeyboard(number: dockAmount?.number.focusNode, builder: page);
  }
}
