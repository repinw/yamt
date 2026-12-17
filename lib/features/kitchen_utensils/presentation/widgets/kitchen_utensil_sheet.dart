import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_leave_guard.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_image_url_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_image_field.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Kitchen utensil sheet result.
class KitchenUtensilSheetResult {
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
    final initialUtensil = widget.initialUtensil;
    final imagePath = initialUtensil?.imageStoragePath;
    final existingImageUrl = imagePath == null
        ? null
        : ref.watch(kitchenUtensilImageUrlProvider(imagePath)).asData?.value;
    final visibleImageUrl = _imageChanged ? null : existingImageUrl;
    final supportsCamera = ref
        .read(preparedMealImagePickerProvider)
        .supportsCamera;

    final name = initialUtensil == null
        ? widget.title ?? l10n.kitchenUtensilAddTitle
        : l10n.kitchenUtensilEditTitle;
    return ListenableBuilder(
      listenable: Listenable.merge([_nameController, _weightController]),
      builder: (context, _) => AppLeaveGuard(
        isDirty: _isDirty,
        title: initialUtensil == null
            ? l10n.kitchenUtensilDiscardNewQuestion
            : l10n.commonDiscardChangesQuestion,
        consequence: initialUtensil == null
            ? l10n.kitchenUtensilDiscardNewConsequence
            : l10n.kitchenUtensilDiscardChangesConsequence,
        child: AppSheet(
          title: name,
          footer: FilledButton(
            onPressed: _submit,
            child: Text(
              initialUtensil == null
                  ? l10n.kitchenUtensilAddShort
                  : l10n.inventoryReceiptReviewEditAction,
            ),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.kitchenUtensilNameLabel,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.kitchenUtensilWeightLabel,
                    helperText: l10n.kitchenUtensilWeightHelper,
                    helperMaxLines: 2,
                  ),
                  validator: _validateWeight,
                ),
                const SizedBox(height: AppSpacing.md),
                KitchenUtensilImageField(
                  label: _nameController.text,
                  imageBytes: _imageBytes,
                  imageUrl: visibleImageUrl,
                  supportsCamera: supportsCamera,
                  isPickingImage: _isPickingImage,
                  onPickImage: _pickImage,
                  onClearImage: _clearImage,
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

  String? _validateWeight(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final weight = int.tryParse(value?.trim() ?? '');
    if (weight == null || weight <= 0) {
      return l10n.kitchenUtensilInvalidWeight;
    }
    return null;
  }

  Future<void> _pickImage(KitchenUtensilImageSource source) async {
    setState(() {
      _isPickingImage = true;
    });

    final picker = ref.read(preparedMealImagePickerProvider);
    try {
      final imageBytes = await switch (source) {
        KitchenUtensilImageSource.camera => picker.pickFromCamera(),
        KitchenUtensilImageSource.file => picker.pickFromFile(),
      };
      if (!mounted || imageBytes == null) {
        return;
      }
      setState(() {
        _imageBytes = imageBytes;
        _imageChanged = true;
      });
    } on Object catch (error, stackTrace) {
      if (!mounted) {
        return;
      }
      log(
        'Failed to pick kitchen utensil image.',
        name: 'KitchenUtensilSheet',
        error: error,
        stackTrace: stackTrace,
      );
      _showSnackBar(
        AppLocalizations.of(context)!.kitchenUtensilImagePickFailed,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _imageChanged = true;
    });
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final formState = _formKey.currentState;
    if (formState == null) {
      _showSnackBar(l10n.kitchenUtensilSaveFailed);
      return;
    }
    if (!formState.validate()) {
      _showSnackBar(l10n.preparedMealFixFormErrorsMessage);
      return;
    }

    final hasName = _nameController.text.trim().isNotEmpty;
    final hasNewImage = _imageBytes != null;
    final keepsExistingImage =
        !_imageChanged && widget.initialUtensil?.imageStoragePath != null;
    if (!hasName && !hasNewImage && !keepsExistingImage) {
      _showSnackBar(l10n.kitchenUtensilIdentityRequired);
      return;
    }

    final weightGrams = int.tryParse(_weightController.text.trim());
    if (weightGrams == null || weightGrams <= 0) {
      _showSnackBar(l10n.kitchenUtensilInvalidWeight);
      return;
    }

    Navigator.of(context).pop(
      KitchenUtensilSheetResult(
        name: _nameController.text,
        imageBytes: _imageBytes,
        imageChanged: _imageChanged,
        weightGrams: weightGrams,
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showAppSnackBar(message, tone: AppSnackBarTone.error);
  }
}
