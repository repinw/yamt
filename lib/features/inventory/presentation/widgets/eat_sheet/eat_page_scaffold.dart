import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/measure_only.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_dock_amount.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_buttons.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_top_row_layout.dart';

/// Full-screen frame of the eat page: a top bar with close, time, and plan,
/// the scrolling content, and the confirm button at the bottom.
class EatPageScaffold extends StatelessWidget {
  /// Creates the eat page frame.
  const new({
    required this.whenControl,
    required this.children,
    required this.kcal,
    required this.confirmButtonKey,
    required this.onConfirm,
    required this.cancelButtonKey,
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

  /// Builds the head of a page with its picture in the corner, around the top
  /// row. It scrolls with the content. Without it, the top row stays at the
  /// top of the page.
  final EatPageHeader Function(EatPageTopRow topRow)? head;

  /// Whether the buttons stand in the dock, which sits on the keyboard.
  final bool isDocked;

  /// The amount in the dock, above the buttons.
  final EatDockAmount? dockAmount;

  /// Control for the day and meal, shown top right.
  final Widget whenControl;

  /// Page content.
  final List<Widget> children;

  /// Calories of the entered amount, shown on the confirm button. Hidden
  /// when unknown, and beside two other buttons.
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
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final plan = onPlan;
    final planButton = plan == null && !planHidden
        ? null
        : EatPagePlanButton(
            onPlan: plan,
            onPlanDays: onPlanDays,
            enabled: planEnabled,
            // Over the picture in the corner there is less room.
            showsIcon: head == null,
          );

    final buttons = EatPageButtons(
      kcal: kcal,
      confirmButtonKey: confirmButtonKey,
      onConfirm: onConfirm,
      confirmLabel: confirmLabel,
      isPlan: isPlan,
      secondaryLabel: secondaryLabel,
      secondaryButtonKey: secondaryButtonKey,
      onSecondary: onSecondary,
      confirmHint: confirmHint,
      onStore: onStore,
      onDiary: onDiary,
      onDelete: onDelete,
      deleteTooltip: deleteTooltip,
      isDocked: isDocked,
    );

    final close = IconButton(
      key: cancelButtonKey,
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      // maybePop lets a PopScope of the page, such as one that holds the page
      // while it saves, keep it open.
      onPressed: () => Navigator.of(context).maybePop(),
      icon: Icon(Icons.close_rounded, color: colors.ink),
    );
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xs,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: children,
      ),
    );
    const scrollKey = Key('eat_page_scroll_part');

    final page = Scaffold(
      backgroundColor: colors.paper,
      body: switch (head) {
        // The picture reaches the top edge, so the head pads the status bar
        // itself.
        final head? => SafeArea(
          top: false,
          bottom: false,
          child: SingleChildScrollView(
            key: scrollKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                head((
                  close: close,
                  when: whenControl,
                  plan: plan == null && planButton != null
                      ? MeasureOnly(child: planButton)
                      : planButton,
                )),
                content,
              ],
            ),
          ),
        ),
        null => SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.md,
                  0,
                ),
                child: EatTopRowLayout(
                  close: close,
                  when: whenControl,
                  plan: planButton,
                  planHidden: plan == null,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(key: scrollKey, child: content),
              ),
            ],
          ),
        ),
      },
      // Snack bars of this page float above the buttons instead of
      // covering them.
      bottomNavigationBar: isDocked
          ? EatDock(amount: dockAmount, buttons: buttons)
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
            ),
    );
    if (!isDocked) return page;
    // A tap beside the fields, buttons and rows, which take their own taps,
    // closes the keyboard; what was typed stays (K124).
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: page,
    );
  }
}
