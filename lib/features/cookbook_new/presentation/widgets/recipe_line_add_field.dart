import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// The field of the recipe editor that adds a line: the typed text of
/// [controller] goes to [onAdd] with the plus button or Enter, and the field
/// empties and keeps the keyboard for the next line. An empty field adds
/// nothing, and Enter then closes the keyboard. The plus button looks active
/// only while the field holds text. After adding, the page shows the new line.
class RecipeLineAddField extends StatefulWidget {
  /// Creates the field that adds the text of [controller] with [onAdd].
  const new({
    required this.controller,
    required this.hint,
    required this.addTooltip,
    required this.onAdd,
    required this.fieldKey,
    this.autofocus = false,
    this.maxLines = 1,
    this.listBelowKey,
    super.key,
  });

  /// The most lines the field of a step grows to.
  static const stepMaxLines = 4;

  /// The typed text, which the page may also read while it is not added.
  final TextEditingController controller;

  /// The hint of the empty field, such as "z. B. 1 Zwiebel".
  final String hint;

  /// Name of the plus button.
  final String addTooltip;

  /// Adds a typed line.
  final ValueChanged<String> onAdd;

  /// Key of the text field.
  final Key fieldKey;

  /// Whether the field takes the focus when it shows.
  final bool autofocus;

  /// How many lines the field grows to with its text.
  final int maxLines;

  /// Key of the list that stands below the field, whose end holds the new
  /// line; `null` where the list stands above the field.
  final GlobalKey? listBelowKey;

  @override
  State<RecipeLineAddField> createState() => _RecipeLineAddFieldState();
}

class _RecipeLineAddFieldState extends State<RecipeLineAddField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final text = widget.controller.text;
    if (text.trim().isEmpty) {
      _focus.unfocus();
      return;
    }
    final top = _topInPage();
    widget.onAdd(text);
    widget.controller.clear();
    // The new line pushes the field down, or stands below it; once it is laid
    // out, scroll just enough to show it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.listBelowKey?.currentContext case final list?) {
        Scrollable.ensureVisible(
          list,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        return;
      }
      // The new line stands where the field was, a gap higher: show all of
      // it, down to the end of the field.
      final box = context.findRenderObject()! as RenderBox;
      final above = math.max<double>(0, _topInPage() - top) + AppSpacing.md;
      box.showOnScreen(
        rect: Rect.fromLTRB(0, -above, box.size.width, box.size.height),
      );
    });
  }

  /// How far the top of the field is from the top of the scrolled page.
  double _topInPage() {
    final box = context.findRenderObject()!;
    final page = RenderAbstractViewport.maybeOf(box);
    return page?.getOffsetToReveal(box, 0).offset ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: widget.fieldKey,
      controller: widget.controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      minLines: 1,
      maxLines: widget.maxLines,
      // Enter adds the line; it never starts a new one.
      keyboardType: TextInputType.text,
      onEditingComplete: _submit,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      // Beside the 48 high plus the text would stand at the top.
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: widget.hint,
        // Its own colors: the field would draw the plus in its icon grey.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: widget.controller,
          builder: (context, value, _) {
            final colors = Theme.of(context).colorScheme;
            final hasText = value.text.trim().isNotEmpty;
            return IconButton.filled(
              tooltip: widget.addTooltip,
              onPressed: _submit,
              style: IconButton.styleFrom(
                backgroundColor: hasText
                    ? colors.primary
                    : colors.onSurface.withValues(
                        alpha: AppOpacities.disabledContainer,
                      ),
                foregroundColor: hasText
                    ? colors.onPrimary
                    : colors.onSurface.withValues(
                        alpha: AppOpacities.disabledContent,
                      ),
              ),
              icon: const Icon(Icons.add_rounded),
            );
          },
        ),
      ),
    );
  }
}
