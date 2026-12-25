import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_names.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook chose in [RecipeSaveSheet].
typedef RecipeSaveChoice = ({String name, bool asNew});

/// "Als Fassung speichern": what differs from the Original, the name, and
/// whether it becomes a new Fassung or changes the own one.
class RecipeSaveSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.difference,
    required this.names,
    required this.ownName,
    required this.offerNew,
    this.onSave,
    super.key,
  });

  /// Key of the sheet.
  static const sheetKey = ValueKey<String>('recipe-save-sheet');

  /// Key of the name field.
  static const nameKey = ValueKey<String>('recipe-save-name');

  /// Key of the difference line.
  static const differenceKey = ValueKey<String>('recipe-save-difference');

  /// What differs from the Original.
  final String difference;

  /// The names of the recipe's own Fassungen.
  final List<String> names;

  /// The name of the Fassung that can be changed; `null` without one.
  final String? ownName;

  /// Whether a new Fassung can be saved.
  final bool offerNew;

  /// Saves the choice while the sheet stays open and says so when that
  /// failed; without it the sheet closes and the caller saves.
  final Future<RecipeVersionSaveResult> Function(RecipeSaveChoice choice)?
  onSave;

  @override
  State<RecipeSaveSheet> createState() => _RecipeSaveSheetState();
}

class _RecipeSaveSheetState extends State<RecipeSaveSheet> {
  final _controller = TextEditingController();
  String? _default;
  bool _isTaken = false;
  bool _isSaving = false;
  bool _hasFailed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_default != null) return;
    final l10n = AppLocalizations.of(context)!;
    final name = nextRecipeVersionName(
      widget.names,
      l10n.recipeVersionNameDefault,
    );
    _default = name;
    _controller.text = name;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save({required bool asNew}) async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    final typed = _controller.text.trim();
    final own = widget.ownName;
    // Changing the own Fassung without a new name keeps its name.
    final name = !asNew && own != null && (typed.isEmpty || typed == _default)
        ? own
        : typed.isEmpty
        ? _default!
        : typed;
    final isTaken = recipeVersionNameTaken(
      name,
      widget.names,
      reserved: [l10n.recipeVersionOriginal, l10n.recipeVersionLastTimeName],
      except: asNew ? null : own,
    );
    if (isTaken) {
      setState(() => _isTaken = true);
      return;
    }
    final choice = (name: name, asNew: asNew);
    final onSave = widget.onSave;
    if (onSave != null) {
      setState(() {
        _isSaving = true;
        _hasFailed = false;
      });
      final result = await onSave(choice);
      if (!mounted) return;
      if (result != RecipeVersionSaveResult.saved) {
        setState(() {
          _isSaving = false;
          _isTaken = result == RecipeVersionSaveResult.nameTaken;
          _hasFailed = result == RecipeVersionSaveResult.failed;
        });
        return;
      }
    }
    Navigator.of(context).pop<RecipeSaveChoice>(choice);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final own = widget.ownName;
    return AppSheet(
      key: RecipeSaveSheet.sheetKey,
      title: l10n.recipeVersionSaveTitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (widget.offerNew)
            FilledButton(
              onPressed: () => _save(asNew: true),
              child: Text(l10n.recipeVersionSaveAsNew),
            ),
          if (own != null)
            OutlinedButton(
              onPressed: () => _save(asNew: false),
              child: Text(l10n.recipeVersionSaveChanges(own)),
            ),
          if (_hasFailed)
            Text(
              l10n.recipeVersionSaveFailed,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          Text(
            l10n.recipeVersionOriginalStays,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          KeyedSubtree(
            key: RecipeSaveSheet.differenceKey,
            child: Text(
              widget.difference,
              style: textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
          ),
          TextField(
            key: RecipeSaveSheet.nameKey,
            controller: _controller,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_isTaken) setState(() => _isTaken = false);
            },
            decoration: InputDecoration(
              // A widget wraps with large text; `labelText` is cut.
              label: Text(l10n.recipeVersionNameLabel),
              errorText: _isTaken ? l10n.recipeVersionNameTaken : null,
              errorMaxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}
