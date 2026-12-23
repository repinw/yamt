import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_step_foot.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the sheet of a line adds to the keypad: the line's picture beside its
/// title, and under the main button `action` ("Weglassen" or "Doch
/// dazugeben") and `notWeighed` ("Nicht wiegen"), `null` where that holds
/// already.
typedef KochmodusWeighLine = ({
  Widget picture,
  String action,
  String? notWeighed,
});

/// How the sheet of a line was answered: with the `grams` typed, or with a
/// button under the main one, then `grams` is `null` and `notWeighed` says
/// whether it was "Nicht wiegen".
typedef KochmodusWeighAnswer = ({int? grams, bool notWeighed});

/// "Wiegen": a keypad for the grams on the scale, for a line or a pot. With
/// [estimate] it changes an estimate instead ("Schätzung ändern").
class KochmodusWeighSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.title,
    required this.sub,
    this.line,
    this.estimate = false,
    super.key,
  });

  /// Key of the confirm button.
  static const confirmKey = ValueKey<String>('kochmodus-weigh-confirm');

  /// Key of "Weglassen" or "Doch dazugeben", on the sheet of a line.
  static const actionKey = ValueKey<String>('kochmodus-weigh-action');

  /// Key of "Nicht wiegen", on the sheet of a line.
  static const notWeighedKey = ValueKey<String>('kochmodus-weigh-not');

  /// Key of the key for [digit].
  static ValueKey<String> digitKey(int digit) =>
      ValueKey<String>('kochmodus-weigh-$digit');

  // A scale shows at most 99999 g.
  static const _maxDigits = 5;

  /// What is weighed, such as "2 Zwiebeln" or the pot's name.
  final String title;

  /// A line below [title], such as "Zwiebeln rot".
  final String? sub;

  /// What the sheet of a line adds; `null` for a plain keypad.
  final KochmodusWeighLine? line;

  /// Whether the sheet changes an estimate instead of a weighing.
  final bool estimate;

  /// Shows the plain keypad and returns the grams, or `null` when it is
  /// closed.
  static Future<int?> show(
    BuildContext context, {
    required String title,
    String? sub,
    bool estimate = false,
  }) async {
    final answer = await _open(
      context,
      KochmodusWeighSheet(title: title, sub: sub, estimate: estimate),
    );
    return answer?.grams;
  }

  /// Shows "Wiegen" of a line, or `null` when it is closed.
  static Future<KochmodusWeighAnswer?> showLine(
    BuildContext context, {
    required String title,
    required String sub,
    required KochmodusWeighLine line,
  }) => _open(context, KochmodusWeighSheet(title: title, sub: sub, line: line));

  static Future<KochmodusWeighAnswer?> _open(
    BuildContext context,
    KochmodusWeighSheet sheet,
  ) => showModalBottomSheet<KochmodusWeighAnswer>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => sheet,
  );

  @override
  State<KochmodusWeighSheet> createState() => _KochmodusWeighSheetState();
}

class _KochmodusWeighSheetState extends State<KochmodusWeighSheet> {
  String _value = '';

  void _press(int digit) {
    if (_value.length >= KochmodusWeighSheet._maxDigits) return;
    setState(() => _value = '$_value$digit'.replaceFirst(RegExp('^0+'), ''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final title = widget.title;
    final sub = widget.sub;
    final line = widget.line;
    final grams = int.tryParse(_value) ?? 0;
    Widget row(List<int> digits) => Row(
      children: [
        for (final digit in digits)
          _KeypadKey(
            key: KochmodusWeighSheet.digitKey(digit),
            onTap: () => _press(digit),
            child: Text('$digit', style: textTheme.titleLarge),
          ),
      ],
    );
    final head = [
      Text(title, style: textTheme.titleLarge?.copyWith(color: colors.ink)),
      if (sub != null)
        Text(sub, style: textTheme.bodySmall?.copyWith(color: colors.muted)),
    ];
    return SafeArea(
      // Scrolls where large text makes the keypad higher than the screen.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(
              widget.estimate
                  ? l10n.kochmodusEstimateKicker
                  : l10n.kochmodusWeigh,
              style: textTheme.labelMedium?.copyWith(color: colors.muted),
            ),
            if (line == null)
              ...head
            else
              Row(
                spacing: AppSpacing.md,
                children: [
                  line.picture,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xxs,
                      children: head,
                    ),
                  ),
                ],
              ),
            Center(
              child: Text(
                l10n.cookAmountGrams('$grams'),
                style: context
                    .graphitNumberOn(textTheme.displaySmall)
                    ?.copyWith(color: colors.ink),
              ),
            ),
            row(const [1, 2, 3]),
            row(const [4, 5, 6]),
            row(const [7, 8, 9]),
            Row(
              children: [
                // Keeps "0" in the middle of the keypad.
                const Spacer(),
                _KeypadKey(
                  key: KochmodusWeighSheet.digitKey(0),
                  onTap: () => _press(0),
                  child: Text('0', style: textTheme.titleLarge),
                ),
                _KeypadKey(
                  onTap: _value.isEmpty
                      ? null
                      : () => setState(
                          () => _value = _value.substring(0, _value.length - 1),
                        ),
                  child: Icon(
                    Icons.backspace_rounded,
                    semanticLabel: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                  ),
                ),
              ],
            ),
            FilledButton(
              key: KochmodusWeighSheet.confirmKey,
              onPressed: _value.isEmpty ? null : () => _close(grams),
              style: KochmodusStepFoot.mainButtonStyle(context),
              child: Text(_confirmLabel(l10n, grams)),
            ),
            if (line != null)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.xs,
                children: [
                  TextButton(
                    key: KochmodusWeighSheet.actionKey,
                    onPressed: () => _close(null),
                    child: Text(line.action),
                  ),
                  if (line.notWeighed case final label?)
                    TextButton(
                      key: KochmodusWeighSheet.notWeighedKey,
                      onPressed: () => _close(null, notWeighed: true),
                      child: Text(label),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _close(int? grams, {bool notWeighed = false}) =>
      Navigator.of(context).pop((grams: grams, notWeighed: notWeighed));

  String _confirmLabel(AppLocalizations l10n, int grams) {
    if (widget.line != null) {
      return _value.isEmpty
          ? l10n.cookPickerApply
          : l10n.kochmodusWeighTakeAction('$grams');
    }
    return widget.estimate
        ? l10n.kochmodusEstimateConfirm(grams)
        : l10n.kochmodusWeighConfirm(grams);
  }
}

class _KeypadKey extends StatelessWidget {
  const new({required this.onTap, required this.child, super.key});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: FilledButton.tonal(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppGraphit.toolButton),
        ),
        child: child,
      ),
    ),
  );
}
