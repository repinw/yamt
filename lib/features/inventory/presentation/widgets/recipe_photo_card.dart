import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_hint_card.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/recipe_photo_origin.dart';
import 'package:yamt/features/inventory/presentation/controllers/recipe_photo_controller.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_photo_source_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Asks for a photo of a recipe that has none of the cook's own: after
/// cooking it, or when its meal is logged. An AI picture is no photo.
///
/// Shows nothing without a [recipeId], for a recipe that is gone or a
/// Vorlage, once the recipe has a photo, and after "Später". "Später" holds
/// for this card only, so the next cooking asks again.
class RecipePhotoCard extends ConsumerStatefulWidget {
  /// Creates the card for the recipe [recipeId].
  const new({
    required this.recipeId,
    this.mentionsDiary = true,
    this.padding = EdgeInsets.zero,
    this.onDone,
    super.key,
  });

  /// Key of the card.
  static const cardKey = ValueKey<String>('recipe-photo-card');

  /// Key of "Ja".
  static const yesKey = ValueKey<String>('recipe-photo-yes');

  /// Key of "Später".
  static const laterKey = ValueKey<String>('recipe-photo-later');

  /// Key of "Erneut versuchen".
  static const retryKey = ValueKey<String>('recipe-photo-retry');

  /// The recipe, or `null` for a cooking without one.
  final String? recipeId;

  /// Whether the card says that logging the meal offers the photo again.
  final bool mentionsDiary;

  /// Space around the card, gone with the card.
  final EdgeInsetsGeometry padding;

  /// Called once when the card is through: after "Später", or once the photo
  /// is saved.
  final VoidCallback? onDone;

  @override
  ConsumerState<RecipePhotoCard> createState() => _RecipePhotoCardState();
}

class _RecipePhotoCardState extends ConsumerState<RecipePhotoCard> {
  bool _later = false;
  bool _done = false;

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final recipeId = widget.recipeId;
    if (recipeId == null || _later) return const SizedBox.shrink();
    final recipe = ref
        .watch(preparedMealTemplatesProvider)
        .value
        ?.firstWhereOrNull((template) => template.id == recipeId);
    final status = ref.watch(recipePhotoControllerProvider(recipeId));
    // The recipe can show the photo before its last meals do, and the card
    // goes with whichever comes first.
    ref
      ..listen(recipePhotoControllerProvider(recipeId), (_, next) {
        if (next == RecipePhotoStatus.saved) _finish();
      })
      ..listen(
        preparedMealTemplatesProvider.select(
          (templates) =>
              templates.value
                  ?.firstWhereOrNull((template) => template.id == recipeId)
                  ?.hasOwnPhoto ??
              false,
        ),
        (_, hasPhoto) {
          if (hasPhoto) _finish();
        },
      );
    if (recipe == null ||
        recipe.recipeIngredients.isEmpty ||
        recipe.hasOwnPhoto ||
        status == RecipePhotoStatus.saved) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: widget.padding,
      child: KeyedSubtree(
        key: RecipePhotoCard.cardKey,
        child: _card(context, recipeId, status),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    String recipeId,
    RecipePhotoStatus status,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final later = (
      label: l10n.recipePhotoLater,
      onPressed: () {
        setState(() => _later = true);
        _finish();
      },
    );
    return switch (status) {
      .asking => AppHintCard(
        icon: Icons.add_a_photo_rounded,
        text: widget.mentionsDiary
            ? l10n.recipePhotoPromptAfterCooking
            : l10n.recipePhotoPrompt,
        actions: [
          (label: l10n.recipePhotoYes, onPressed: () => _add(recipeId)),
          later,
        ],
        actionKeys: const [RecipePhotoCard.yesKey, RecipePhotoCard.laterKey],
        quietActions: true,
      ),
      .saving ||
      .saved => AppHintCard(text: l10n.recipePhotoSaving, busy: true),
      .saveFailed || .pickFailed => AppHintCard(
        icon: Icons.error_outline_rounded,
        tone: AppHintTone.error,
        text: status == RecipePhotoStatus.pickFailed
            ? l10n.preparedMealImagePickFailed
            : l10n.recipePhotoSaveFailed,
        actions: [
          (
            label: l10n.inventoryRetryAction,
            onPressed: status == RecipePhotoStatus.pickFailed
                ? () => _add(recipeId)
                : () => ref
                      .read(recipePhotoControllerProvider(recipeId).notifier)
                      .retry(),
          ),
          later,
        ],
        actionKeys: const [RecipePhotoCard.retryKey, RecipePhotoCard.laterKey],
        quietActions: true,
      ),
    };
  }

  Future<void> _add(String recipeId) async {
    final controller = ref.read(
      recipePhotoControllerProvider(recipeId).notifier,
    );
    final source = await showRecipePhotoSourceSheet(
      context,
      canUseCamera: controller.canUseCamera(),
    );
    if (source == null || !mounted) return;
    await controller.addPhoto(camera: source == RecipePhotoSource.camera);
  }
}
