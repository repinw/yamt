import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_confirm_question.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_image_url_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_fields.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_photo_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the kitchen utensil sheet closes with.
sealed class KitchenUtensilSheetResult {
  const new();
}

/// The cook saves these values.
class KitchenUtensilSheetSave extends KitchenUtensilSheetResult {
  /// Creates result.
  const new({
    required this.name,
    required this.imageBytes,
    required this.imageChanged,
    required this.weightGrams,
  });

  /// Name.
  final String name;

  /// New image bytes.
  final Uint8List? imageBytes;

  /// Whether image was changed.
  final bool imageChanged;

  /// Weight in grams.
  final int weightGrams;
}

/// The cook deletes the utensil; the sheet has asked already.
class KitchenUtensilSheetDelete extends KitchenUtensilSheetResult {
  /// Creates result.
  const new();
}

/// Shows kitchen utensil sheet: [initialUtensil] to edit, else a new one
/// under [title], or "Utensil hinzufügen" without one.
Future<KitchenUtensilSheetResult?> showKitchenUtensilSheet({
  required BuildContext context,
  KitchenUtensil? initialUtensil,
  String? title,
}) {
  return showAppSheet<KitchenUtensilSheetResult>(
    context,
    builder: (_) =>
        KitchenUtensilSheet(initialUtensil: initialUtensil, title: title),
  );
}

/// Kitchen utensil add/edit sheet.
class KitchenUtensilSheet extends ConsumerStatefulWidget {
  /// Creates sheet.
  const new({super.key, this.initialUtensil, this.title});

  /// Initial utensil for edit.
  final KitchenUtensil? initialUtensil;

  /// The title of a new utensil, such as "Topf oder Pfanne hinzufügen";
  /// "Utensil hinzufügen" without one.
  final String? title;

  @override
  ConsumerState<KitchenUtensilSheet> createState() =>
      _KitchenUtensilSheetState();
}

class _KitchenUtensilSheetState extends ConsumerState<KitchenUtensilSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  Uint8List? _imageBytes;
  bool _imageChanged = false;
  bool _isPickingImage = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initialUtensil = widget.initialUtensil;
    _nameController = TextEditingController(text: initialUtensil?.name ?? '');
    _weightController = TextEditingController(
      text: initialUtensil?.weightGrams.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final utensil = widget.initialUtensil;
    final imagePath = _imageChanged ? null : utensil?.imageStoragePath;
    final imageUrl = imagePath == null
        ? null
        : ref.watch(kitchenUtensilImageUrlProvider(imagePath)).asData?.value;
    final supportsCamera = ref
        .watch(preparedMealImagePickerProvider)
        .supportsCamera;

    return ListenableBuilder(
      listenable: Listenable.merge([_nameController, _weightController]),
      builder: (context, _) => AppLeaveGuard(
        isDirty: _isDirty,
        title: utensil == null
            ? l10n.kitchenUtensilDiscardNewQuestion
            : l10n.commonDiscardChangesQuestion,
        consequence: utensil == null
            ? l10n.kitchenUtensilDiscardNewConsequence
            : l10n.kitchenUtensilDiscardChangesConsequence,
        child: AppSheet(
          title: utensil == null
              ? widget.title ?? l10n.kitchenUtensilAddTitle
              : l10n.kitchenUtensilEditTitle,
          error: _error,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // With the frame's own space above the footer, the button
              // stands clear of the fields.
              const SizedBox(height: AppSpacing.xs),
              FilledButton(
                onPressed: _submit,
                child: Text(
                  utensil == null
                      ? l10n.kitchenUtensilAddShort
                      : l10n.inventoryReceiptReviewSaveAction,
                ),
              ),
              if (utensil != null)
                TextButton(
                  onPressed: () => _askDelete(utensil),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: Text(l10n.kitchenUtensilDeleteAction),
                ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                KitchenUtensilPhotoField(
                  hasPhoto: _imageBytes != null || imagePath != null,
                  imageBytes: _imageBytes,
                  imageUrl: imageUrl,
                  supportsCamera: supportsCamera,
                  onAction: _isPickingImage ? null : _onPhotoAction,
                ),
                KitchenUtensilFields(
                  nameController: _nameController,
                  weightController: _weightController,
                  onNameChanged: () => _setError(null),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Whether the sheet holds input that differs from what it opened with: a
  /// new utensil from an empty form, an edit from the utensil's own values.
  bool get _isDirty {
    final utensil = widget.initialUtensil;
    // A photo added and removed again leaves the image as it was.
    final imageDiffers =
        _imageBytes != null ||
        (_imageChanged && utensil?.imageStoragePath != null);
    return imageDiffers ||
        _nameController.text.trim() != (utensil?.name ?? '') ||
        _weightController.text.trim() !=
            (utensil?.weightGrams.toString() ?? '');
  }

  void _setError(String? error) {
    if (_error != error) setState(() => _error = error);
  }

  Future<void> _onPhotoAction(KitchenUtensilPhotoAction action) async {
    _setError(null);
    if (action == KitchenUtensilPhotoAction.remove) {
      setState(() {
        _imageBytes = null;
        _imageChanged = true;
      });
      return;
    }

    setState(() => _isPickingImage = true);
    final picker = ref.read(preparedMealImagePickerProvider);
    try {
      final imageBytes = action == KitchenUtensilPhotoAction.camera
          ? await picker.pickFromCamera()
          : await picker.pickFromFile();
      if (!mounted || imageBytes == null) {
        return;
      }
      setState(() {
        _imageBytes = imageBytes;
        _imageChanged = true;
      });
    } on Object catch (error, stackTrace) {
      log(
        'Failed to pick kitchen utensil image.',
        name: 'KitchenUtensilSheet',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        _setError(AppLocalizations.of(context)!.kitchenUtensilImagePickFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  /// Asks before the delete. Without a yes the sheet stays as it was.
  Future<void> _askDelete(KitchenUtensil utensil) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await askConfirmation(
      context,
      title: l10n.kitchenUtensilDeleteQuestion(
        utensil.name ?? l10n.kitchenUtensilUnnamedLabel,
      ),
      deed: l10n.kitchenUtensilDeleteAction,
      consequence: l10n.kitchenUtensilDeleteConsequence,
    );
    if (!mounted || !confirmed) return;
    Navigator.of(context).pop(const KitchenUtensilSheetDelete());
  }

  void _submit() {
    _setError(null);
    if (!_formKey.currentState!.validate()) return;

    final hasName = _nameController.text.trim().isNotEmpty;
    final hasNewImage = _imageBytes != null;
    final keepsExistingImage =
        !_imageChanged && widget.initialUtensil?.imageStoragePath != null;
    if (!hasName && !hasNewImage && !keepsExistingImage) {
      _setError(AppLocalizations.of(context)!.kitchenUtensilIdentityRequired);
      return;
    }

    Navigator.of(context).pop(
      KitchenUtensilSheetSave(
        name: _nameController.text,
        imageBytes: _imageBytes,
        imageChanged: _imageChanged,
        weightGrams: int.parse(_weightController.text.trim()),
      ),
    );
  }
}
