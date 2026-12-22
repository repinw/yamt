import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/domain/global_food_match_candidate.dart';
import 'package:yamt/features/inventory/domain/'
    'receipt_review_item_draft.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'inventory_receipt_product_selection_widgets.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Bottom sheet that lets the user choose a matching global food item.
enum ReceiptCandidatePickerSelectionKind {
  /// Documented member.
  candidate,

  /// Documented member.
  manualEntry,
}

/// Defines receipt candidate picker selection.
class ReceiptCandidatePickerSelection {
  const new _({required this.kind, this.candidateId});

  /// Creates a [ReceiptCandidatePickerSelection] for candidate.
  const new candidate(String candidateId)
    : this._(
        kind: ReceiptCandidatePickerSelectionKind.candidate,
        candidateId: candidateId,
      );

  /// Creates a [ReceiptCandidatePickerSelection] for manual entry.
  const new manualEntry()
    : this._(kind: ReceiptCandidatePickerSelectionKind.manualEntry);

  /// The kind.
  final ReceiptCandidatePickerSelectionKind kind;

  /// The candidate id.
  final String? candidateId;
}

/// Defines inventory receipt candidate picker sheet.
class InventoryReceiptCandidatePickerSheet extends StatelessWidget {
  /// The inventory receipt candidate picker sheet.
  const new({required this.draft, this.sourceFailed = false, super.key});

  /// The draft.
  final ReceiptReviewItemDraft draft;

  /// Whether a source of the suggestions failed, so that an empty list proves
  /// nothing.
  final bool sourceFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CandidatePickerHeader(draft: draft),
            const SizedBox(height: AppSpacing.xxxl),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.6,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final candidate in draft.candidates) ...[
                    _CandidatePickerTile(
                      candidate: candidate,
                      isSelected:
                          draft.selectedGlobalFoodItemId == candidate.item.id,
                      onTap: () => context.pop(
                        ReceiptCandidatePickerSelection.candidate(
                          candidate.item.id,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  if (sourceFailed && draft.candidates.isEmpty)
                    const _SuggestionsUnavailableLine(),
                  const SizedBox(height: AppSpacing.md),
                  _FallbackSelectionTile(
                    icon: Icons.edit_note_rounded,
                    isSelected: draft.selectedGlobalFoodItemId == null,
                    onTap: () {
                      context.pop(
                        const ReceiptCandidatePickerSelection.manualEntry(),
                      );
                    },
                    title: l10n.inventoryReceiptReviewManualDataAction,
                    subtitle: l10n.inventoryReceiptReviewManualDataHint,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionsUnavailableLine extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      key: const Key('inventory_swap_suggestions_unavailable'),
      alignment: Alignment.centerLeft,
      child: Text(
        AppLocalizations.of(context)!.receiptReviewSuggestionsUnavailable,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CandidatePickerHeader extends StatelessWidget {
  const new({required this.draft});

  final ReceiptReviewItemDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.inventoryReceiptReviewProductSelectionLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.tight),
              Text(
                _sourceLabel(l10n),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.pop(),
          icon: Icon(Icons.close_rounded, color: colors.onSurfaceVariant),
          style: IconButton.styleFrom(
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }

  String _sourceLabel(AppLocalizations l10n) {
    final ocrName = draft.ocrName?.trim();
    if (ocrName != null && ocrName.isNotEmpty) {
      return '${l10n.inventoryReceiptReviewReadAsPrefix}: "$ocrName"';
    }
    return draft.item.name;
  }
}

class _CandidatePickerTile extends ConsumerWidget {
  const new({
    required this.candidate,
    required this.isSelected,
    required this.onTap,
  });

  final GlobalFoodMatchCandidate candidate;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final borderColor = isSelected ? colors.primary : colors.outlineVariant;
    final background = isSelected
        ? colors.primary.withValues(alpha: AppOpacities.weakTint)
        : colors.surface;
    final item = candidate.item;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AppInkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InventoryReceiptSelectionThumbnail(
                imageUrl: item.imageUrl,
                name: item.name,
                drawnIcon: ref.watch(
                  itemIconsProvider.select(
                    (known) => known.shownIcon(item.name, null),
                  ),
                ),
                dimension: 44,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (item.brand case final String brand
                        when brand.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.tight),
                      Text(
                        brand,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                    if (item.nutrition?.hasAnyNutritionValue ?? false) ...[
                      const SizedBox(height: AppSpacing.xs),
                      InventoryReceiptNutritionChips(
                        leadingLabel: item.packageWeight,
                        nutrition: item.nutrition!,
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.check_circle_rounded, color: colors.secondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FallbackSelectionTile extends StatelessWidget {
  const new({
    required this.isSelected,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isSelected
        ? colors.primary.withValues(alpha: AppOpacities.weakTint)
        : colors.surface;
    final borderColor = isSelected ? colors.primary : colors.outlineVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl),
        child: AppInkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Ink(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: borderColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Icon(icon, color: colors.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xl),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
