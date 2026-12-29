import 'dart:async';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_row_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_head.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_group_title.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_nutrition_label.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ready_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_texts.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Vorbereiten" one line at a time: the progress, the card of the line it
/// asks now, and under it every line in "Alle Zutaten" with "Zutat
/// hinzufügen" as the last row. The card asks the first line still to answer
/// (`KochmodusView.toAnswer`); after an answer the next one takes it, unless
/// the answered line still needs one (too little is there), which stays. A tap
/// on an open row, or [firstLineId], puts that line on the card until the cook
/// answers it or closes the card; a tap on an answered row opens its sheet
/// (`KochmodusRowFlow`). Once nothing is left to answer the card is
/// `KochmodusReadyCard`, and without a line on the shopping list the rows are
/// those of "Alles bereit". With "Alles bereit" the food label of one portion
/// stands under the card, headed "Portion · geschätzt" while a line's weight is
/// only estimated (`KochmodusView.estimated`). Once "Hab ich" brought a food
/// that the line takes something of, or a new food it cannot take from yet, a
/// line under the card says what went in (`KochmodusEnteredCard`,
/// `KochmodusLineView.confirms`) until the next answer.
class KochmodusAssignStep extends StatefulWidget {
  /// Creates the step of [view] for the cooking of [target].
  const new({
    required this.target,
    required this.view,
    this.firstLineId,
    super.key,
  });

  /// Key of the card.
  static const cardKey = ValueKey<String>('kochmodus-assign-card');

  /// Key of the food label of one portion under "Alles bereit".
  static const labelKey = ValueKey<String>('kochmodus-assign-label');

  /// Key of "Zutat hinzufügen".
  static const addLineKey = ValueKey<String>('kochmodus-assign-add-line');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The cooking as it is now.
  final KochmodusView view;

  /// The line the card asks first, as if the cook had tapped it in the list;
  /// `null` for the first line still to answer.
  final String? firstLineId;

  @override
  State<KochmodusAssignStep> createState() => _KochmodusAssignStepState();
}

class _KochmodusAssignStepState extends State<KochmodusAssignStep> {
  final _scroll = ScrollController();

  // The line the cook tapped in the list.
  late String? _picked = widget.firstLineId;

  // The line answered last; it keeps the card while it still needs an answer.
  String? _answered;

  // The food the last answer brought.
  KochmodusNewFood? _food;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  KochmodusLineView? get _onCard {
    final view = widget.view;
    KochmodusLineView? find(List<KochmodusLineView> lines, String? id) =>
        id == null ? null : lines.firstWhereOrNull((line) => line.id == id);
    return find(view.lines, _picked) ??
        find(view.toAnswer, _answered) ??
        view.toAnswer.firstOrNull;
  }

  void _toTop() {
    if (_scroll.hasClients && _scroll.offset > 0) _scroll.jumpTo(0);
  }

  void _pick(String lineId) {
    setState(() => _picked = lineId);
    _toTop();
  }

  // An open row brings its line onto the card; an answered one opens its
  // sheet with its second line [note].
  Future<void> _tapRow(KochmodusLineView line, String? note) async {
    if (widget.view.toAnswer.any((open) => open.id == line.id)) {
      _pick(line.id);
      return;
    }
    final done = await KochmodusRowFlow.open(
      context,
      widget.target,
      line,
      note: note,
    );
    if (done == null || !mounted) return;
    setState(() => _food = null);
    // The card asks for the line that is open again.
    if (done == KochmodusRowAction.unpick) _pick(line.id);
  }

  AppIngredient _row(KochmodusLineView line, {required bool ready}) {
    final l10n = AppLocalizations.of(context)!;
    final view = widget.view;
    String? noteOf(KochmodusLineView line) => ready
        ? kochmodusReadyNote(l10n, view, line)
        : kochmodusRowNote(l10n, line);
    // A rest on the list is no line of its own: its row stands for its line.
    final tapped =
        view.lines.firstWhereOrNull(
          (origin) => origin.restOnList && cookRestLineId(origin.id) == line.id,
        ) ??
        line;
    return KochmodusIngredientRow.ingredient(
      l10n,
      line,
      ready: ready,
      note: noteOf(line),
      opens: !view.toAnswer.any((open) => open.id == tapped.id),
      onTap: () => unawaited(_tapRow(tapped, noteOf(tapped))),
    );
  }

  Future<void> _addLines() async {
    final added = await KochmodusRowFlow.addLines(context, widget.target);
    if (!added || !mounted) return;
    setState(() {
      _picked = null;
      _answered = null;
    });
    _toTop();
  }

  void _onAnswered(String lineId, KochmodusNewFood? food) {
    if (!mounted) return;
    setState(() {
      _picked = null;
      _answered = lineId;
      _food = food;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = widget.view;
    final onCard = _onCard;
    final food = _food;
    // Only with "Alles bereit": nothing to buy, everything settled.
    final label = view.portionLabel;
    // "Alles bereit": everything settled and nothing to buy.
    final ready = onCard == null && view.shopping.isEmpty;
    final foodLine = food == null
        ? null
        : view.lines.firstWhereOrNull((line) => line.id == food.lineId);
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xs,
            AppSpacing.xl,
            0,
          ),
          sliver: SliverList.list(
            children: [
              KochmodusAssignHead(view: view, onCard: onCard?.id),
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                key: KochmodusAssignStep.cardKey,
                decoration: BoxDecoration(
                  color: FoodLabelColors.of(context).card,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: onCard == null
                      ? KochmodusReadyCard(target: widget.target, view: view)
                      : KochmodusIngredientCard(
                          key: ValueKey<String>(onCard.id),
                          target: widget.target,
                          view: view,
                          line: onCard,
                          onAnswered: (food) => _onAnswered(onCard.id, food),
                          onClose: _picked == null
                              ? null
                              : () => setState(() => _picked = null),
                        ),
                ),
              ),
              // Under the card, so the answers stay where the thumb is when
              // the line comes and goes; only while the line takes something
              // of the food, or holds a new one it cannot take from yet.
              if (food != null &&
                  foodLine != null &&
                  foodLine.confirms(food)) ...[
                const SizedBox(height: AppSpacing.md),
                KochmodusEnteredCard(
                  target: widget.target,
                  view: view,
                  line: foodLine,
                  food: food,
                  onShowLine: () => _pick(food.lineId),
                ),
              ],
              if (onCard == null && label != null) ...[
                const SizedBox(height: AppSpacing.xl),
                KochmodusNutritionLabel(
                  key: KochmodusAssignStep.labelKey,
                  eaten: label,
                  // As the values on the card above.
                  isApproximate:
                      view.estimated.isNotEmpty || view.hasUnknownValue,
                  eatenHeader: view.estimated.isEmpty && !view.hasUnknownValue
                      ? l10n.kochmodusNutritionPer('portion')
                      : l10n.kochmodusNutritionPortionEstimated,
                ),
              ],
              KochmodusGroupTitle(title: l10n.kochmodusAssignAll),
            ],
          ),
        ),
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppIngredientRows(
                    ingredients: [
                      for (final line in view.lines) _row(line, ready: ready),
                    ],
                  ),
                  _AddLineRow(onTap: () => unawaited(_addLines())),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// "Zutat hinzufügen", the last row under the list.
class _AddLineRow extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return ListTile(
      key: KochmodusAssignStep.addLineKey,
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.add_rounded, color: colors.accentText),
      title: Text(
        AppLocalizations.of(context)!.cookbookGuidedAddIngredient,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: colors.accentText),
      ),
      onTap: onTap,
    );
  }
}
