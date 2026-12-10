import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_url_parser.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_clipboard_paste_card.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_recipe_actions_row.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_recipe_options_panel.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_recipe_sheet_handle.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_recipe_sheet_header.dart';
import 'package:yamt/features/meal_templates/presentation/widgets/meal_template_recipe_template_sheet/meal_template_recipe_welcome_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _preparedMealRecipeTemplateSheetLogName =
    'PreparedMealRecipeTemplateSheet';

/// Defines prepared meal recipe template draft.
class PreparedMealRecipeTemplateDraft {
  /// The prepared meal recipe template draft.
  const new({
    required this.recipeUrl,
    required this.name,
    required this.totalPortions,
  });

  /// The recipe url.
  final String recipeUrl;

  /// The name.
  final String name;

  /// The total portions.
  final int? totalPortions;
}

/// Show prepared meal recipe template sheet.
Future<PreparedMealRecipeTemplateDraft?> showPreparedMealRecipeTemplateSheet(
  BuildContext context,
) {
  return showModalBottomSheet<PreparedMealRecipeTemplateDraft>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _PreparedMealRecipeTemplateSheet(),
  );
}

class _PreparedMealRecipeTemplateSheet extends StatefulWidget {
  const new();

  @override
  State<_PreparedMealRecipeTemplateSheet> createState() =>
      _PreparedMealRecipeTemplateSheetState();
}

class _PreparedMealRecipeTemplateSheetState
    extends State<_PreparedMealRecipeTemplateSheet> {
  final _recipeUrlController = TextEditingController();
  final _nameController = TextEditingController();
  final _portionsController = TextEditingController();

  String? _recipeUrlErrorText;
  String? _portionsErrorText;
  bool _advancedExpanded = false;

  @override
  void dispose() {
    _recipeUrlController.dispose();
    _nameController.dispose();
    _portionsController.dispose();
    super.dispose();
  }

  Future<void> _handleClipboardPaste() async {
    unawaited(HapticFeedback.lightImpact());
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text;
      if (text != null && text.trim().isNotEmpty) {
        final normalized = normalizePreparedMealRecipeUrl(text.trim());
        if (normalized != null) {
          _recipeUrlController.text = normalized;
          _onRecipeUrlChanged(normalized);
          if (mounted) {
            final l10n = AppLocalizations.of(context)!;
            var host = normalized;
            try {
              final uri = Uri.parse(normalized);
              host = uri.host.replaceFirst('www.', '');
            } on Object catch (error, stackTrace) {
              log(
                'Failed to extract host from normalized recipe URL.',
                name: _preparedMealRecipeTemplateSheetLogName,
                error: error,
                stackTrace: stackTrace,
              );
            }

            setState(() {
              _recipeUrlErrorText = null;
            });

            ScaffoldMessenger.of(context).showAppSnackBar(
              l10n.preparedMealTemplateClipboardPasteSuccess(host),
            );
          }
          return;
        }
      }

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _recipeUrlErrorText = l10n.preparedMealTemplateClipboardNoLinkFound;
        });
      }
    } on Object catch (error, stackTrace) {
      log(
        'Failed to read recipe URL from clipboard.',
        name: _preparedMealRecipeTemplateSheetLogName,
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _recipeUrlErrorText = l10n.preparedMealTemplateClipboardNoLinkFound;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          bottomInset + AppSpacing.xxl,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MealTemplateRecipeSheetHandle(colors: colors),
                  MealTemplateRecipeSheetHeader(
                    title: l10n.preparedMealTemplateRecipeSheetTitle,
                    subtitle: l10n.preparedMealTemplateRecipeSheetSubtitle,
                    onClose: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MealTemplateRecipeWelcomeHeader(
                    message: l10n.preparedMealTemplateRecipeGreetingSubtitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _recipeUrlController,
                    keyboardType: TextInputType.url,
                    onChanged: _onRecipeUrlChanged,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      labelText: l10n.preparedMealTemplateRecipeUrlLabel,
                      hintText: l10n.preparedMealTemplateRecipeUrlHint,
                      errorText: _recipeUrlErrorText,
                      prefixIcon: const Icon(Icons.link_rounded),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _recipeUrlController,
                        builder: (context, value, _) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _recipeUrlController.clear();
                              _onRecipeUrlChanged('');
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _recipeUrlController,
                    builder: (context, value, _) {
                      if (value.text.isNotEmpty) {
                        return const SizedBox.shrink();
                      }
                      return MealTemplateClipboardPasteCard(
                        onTap: _handleClipboardPaste,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MealTemplateRecipeOptionsPanel(
                    isExpanded: _advancedExpanded,
                    nameController: _nameController,
                    portionsController: _portionsController,
                    portionsErrorText: _portionsErrorText,
                    onToggle: () {
                      setState(() {
                        _advancedExpanded = !_advancedExpanded;
                      });
                      unawaited(HapticFeedback.selectionClick());
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  MealTemplateRecipeActionsRow(
                    onCancel: () {
                      unawaited(HapticFeedback.lightImpact());
                      Navigator.of(context).pop();
                    },
                    onSubmit: () {
                      unawaited(HapticFeedback.mediumImpact());
                      _submit(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final normalizedRecipeUrl = normalizePreparedMealRecipeUrl(
      _recipeUrlController.text,
    );
    final rawPortions = _portionsController.text.trim();
    final portions = rawPortions.isEmpty ? null : int.tryParse(rawPortions);

    setState(() {
      _recipeUrlErrorText = normalizedRecipeUrl == null
          ? l10n.preparedMealTemplateRecipeUrlInvalid
          : null;
      _portionsErrorText =
          rawPortions.isNotEmpty && (portions == null || portions < 1)
          ? l10n.preparedMealInvalidPortionsRange
          : null;
    });
    if (_recipeUrlErrorText != null || _portionsErrorText != null) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(
      PreparedMealRecipeTemplateDraft(
        recipeUrl: normalizedRecipeUrl!,
        name: _nameController.text.trim(),
        totalPortions: portions,
      ),
    );
  }

  void _onRecipeUrlChanged(String value) {
    final normalizedRecipeUrl = normalizePreparedMealRecipeUrl(value);
    final shouldAutoclean = value.contains(RegExp(r'\s'));

    if (shouldAutoclean &&
        normalizedRecipeUrl != null &&
        normalizedRecipeUrl != value.trim()) {
      _recipeUrlController.value = TextEditingValue(
        text: normalizedRecipeUrl,
        selection: TextSelection.collapsed(offset: normalizedRecipeUrl.length),
      );
    }

    if (_recipeUrlErrorText != null) {
      setState(() {
        _recipeUrlErrorText = null;
      });
    }
  }
}
