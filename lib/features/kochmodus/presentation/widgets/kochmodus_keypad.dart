import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// [typed] after the key [digit]: at most [maxDigits] digits, no leading 0.
String kochmodusTypedDigits(
  String typed,
  int digit, {
  required int maxDigits,
}) => typed.length >= maxDigits
    ? typed
    : '$typed$digit'.replaceFirst(RegExp('^0+'), '');

/// The keys 0 to 9 and ⌫ of the number pad, three in a row.
class KochmodusKeypad extends StatelessWidget {
  /// Creates the keys.
  const new({
    required this.digitKey,
    required this.onDigit,
    required this.onDelete,
    super.key,
  });

  /// The key of the key for a digit.
  final Key Function(int digit) digitKey;

  /// A digit was tapped.
  final ValueChanged<int> onDigit;

  /// ⌫ was tapped; `null` while there is nothing to delete.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;
    Widget digit(int value) => _KeypadKey(
      key: digitKey(value),
      onTap: () => onDigit(value),
      child: Text('$value', style: style),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Row(children: [digit(1), digit(2), digit(3)]),
        Row(children: [digit(4), digit(5), digit(6)]),
        Row(children: [digit(7), digit(8), digit(9)]),
        Row(
          children: [
            // Keeps "0" in the middle of the keypad.
            const Spacer(),
            digit(0),
            _KeypadKey(
              onTap: onDelete,
              child: Icon(
                Icons.backspace_rounded,
                semanticLabel: MaterialLocalizations.of(context)
                    .deleteButtonTooltip,
              ),
            ),
          ],
        ),
      ],
    );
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
