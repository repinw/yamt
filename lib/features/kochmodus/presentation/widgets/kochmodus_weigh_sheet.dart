import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_keypad.dart';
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

/// How the sheet was answered: with the number `typed`, or with a button
/// under the main one, then `typed` is `null` and `notWeighed` says whether
/// it was "Nicht wiegen".
typedef KochmodusWeighAnswer = ({int? typed, bool notWeighed});

/// What the number typed on [KochmodusWeighSheet] is.
enum KochmodusPadUse {
  /// Grams on the scale ("Wiegen").
  weigh,

  /// Grams of an estimate ("Schätzung ändern").
  estimate,

  /// Minutes of a free timer ("Andere Zeit").
  minutes,
}

/// "Wiegen": a keypad for the grams on the scale, for a line or a pot; [use]
/// lets it type an estimate or the minutes of a timer instead.
class KochmodusWeighSheet extends StatefulWidget {
  /// Creates the sheet.
  const new({
    required this.title,
    required this.sub,
    this.line,
    this.use = KochmodusPadUse.weigh,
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

  // A scale shows at most 99999 g; a timer takes at most 999 minutes.
  static const _maxDigits = 5;
  static const _maxMinuteDigits = 3;

  /// What is weighed, such as "2 Zwiebeln" or the pot's name.
  final String title;

  /// A line below [title], such as "Zwiebeln rot".
  final String? sub;

  /// What the sheet of a line adds; `null` for a plain keypad.
  final KochmodusWeighLine? line;

  /// What the typed number is.
  final KochmodusPadUse use;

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
      KochmodusWeighSheet(
        title: title,
        sub: sub,
        use: estimate ? KochmodusPadUse.estimate : KochmodusPadUse.weigh,
      ),
    );
    return answer?.typed;
  }

  /// Shows the keypad for the minutes of the timer [title] and returns them,
  /// or `null` when it is closed.
  static Future<int?> showMinutes(
    BuildContext context, {
    required String title,
  }) async {
    final answer = await _open(
      context,
      KochmodusWeighSheet(
        title: title,
        sub: null,
        use: KochmodusPadUse.minutes,
      ),
    );
    return answer?.typed;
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
    final maxDigits = widget.use == KochmodusPadUse.minutes
        ? KochmodusWeighSheet._maxMinuteDigits
        : KochmodusWeighSheet._maxDigits;
    if (_value.length >= maxDigits) return;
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
    final number = int.tryParse(_value) ?? 0;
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
            Text(switch (widget.use) {
              KochmodusPadUse.weigh => l10n.kochmodusWeigh,
              KochmodusPadUse.estimate => l10n.kochmodusEstimateKicker,
              KochmodusPadUse.minutes => l10n.kochmodusTimerAction,
            }, style: textTheme.labelMedium?.copyWith(color: colors.muted)),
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
                widget.use == KochmodusPadUse.minutes
                    ? l10n.kochmodusTimerMinutes(number)
                    : l10n.cookAmountGrams('$number'),
                style: context
                    .graphitNumberOn(textTheme.displaySmall)
                    ?.copyWith(color: colors.ink),
              ),
            ),
            KochmodusKeypad(
              digitKey: KochmodusWeighSheet.digitKey,
              onDigit: _press,
              onDelete: _value.isEmpty
                  ? null
                  : () => setState(
                      () => _value = _value.substring(0, _value.length - 1),
                    ),
            ),
            FilledButton(
              key: KochmodusWeighSheet.confirmKey,
              onPressed: _value.isEmpty ? null : () => _close(number),
              style: KochmodusStepFoot.mainButtonStyle(context),
              child: Text(_confirmLabel(l10n, number)),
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

  void _close(int? typed, {bool notWeighed = false}) =>
      Navigator.of(context).pop((typed: typed, notWeighed: notWeighed));

  String _confirmLabel(AppLocalizations l10n, int number) {
    if (widget.line != null) {
      return _value.isEmpty
          ? l10n.cookPickerApply
          : l10n.kochmodusWeighTakeAction('$number');
    }
    return switch (widget.use) {
      KochmodusPadUse.weigh => l10n.kochmodusWeighConfirm(number),
      KochmodusPadUse.estimate => l10n.kochmodusEstimateConfirm(number),
      KochmodusPadUse.minutes => l10n.kochmodusTimerStart(
        l10n.kochmodusTimerMinutes(number),
      ),
    };
  }
}
