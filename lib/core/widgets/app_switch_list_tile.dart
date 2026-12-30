// Mirrors Flutter's switch tile APIs; delegated property docs stay in SDK.
// ignore_for_file: deprecated_member_use, public_member_api_docs

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_haptic_feedback.dart';

/// App-standard [SwitchListTile] with Material feedback disabled centrally.
class AppSwitchListTile extends StatelessWidget {
  /// Creates an app switch list tile.
  const new({
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.activeThumbColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    this.activeThumbImage,
    this.onActiveThumbImageError,
    this.inactiveThumbImage,
    this.onInactiveThumbImageError,
    this.thumbColor,
    this.trackColor,
    this.trackOutlineColor,
    this.thumbIcon,
    this.materialTapTargetSize,
    this.dragStartBehavior = DragStartBehavior.start,
    this.mouseCursor,
    this.overlayColor,
    this.splashRadius,
    this.focusNode,
    this.onFocusChange,
    this.autofocus = false,
    this.tileColor,
    this.title,
    this.subtitle,
    this.isThreeLine,
    this.dense,
    this.contentPadding,
    this.secondary,
    this.selected = false,
    this.controlAffinity,
    this.shape,
    this.selectedTileColor,
    this.visualDensity,
    this.horizontalTitleGap,
    this.minVerticalPadding,
    this.minLeadingWidth,
    this.minTileHeight,
    this.hoverColor,
    this.internalAddSemanticForOnTap = false,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;
  final Color? activeThumbColor;
  final Color? activeTrackColor;
  final Color? inactiveThumbColor;
  final Color? inactiveTrackColor;
  final ImageProvider? activeThumbImage;
  final ImageErrorListener? onActiveThumbImageError;
  final ImageProvider? inactiveThumbImage;
  final ImageErrorListener? onInactiveThumbImageError;
  final WidgetStateProperty<Color?>? thumbColor;
  final WidgetStateProperty<Color?>? trackColor;
  final WidgetStateProperty<Color?>? trackOutlineColor;
  final WidgetStateProperty<Icon?>? thumbIcon;
  final MaterialTapTargetSize? materialTapTargetSize;
  final DragStartBehavior dragStartBehavior;
  final MouseCursor? mouseCursor;
  final WidgetStateProperty<Color?>? overlayColor;
  final double? splashRadius;
  final FocusNode? focusNode;
  final ValueChanged<bool>? onFocusChange;
  final bool autofocus;
  final Color? tileColor;
  final Widget? title;
  final Widget? subtitle;
  final bool? isThreeLine;
  final bool? dense;
  final EdgeInsetsGeometry? contentPadding;
  final Widget? secondary;
  final bool selected;
  final ListTileControlAffinity? controlAffinity;
  final ShapeBorder? shape;
  final Color? selectedTileColor;
  final VisualDensity? visualDensity;
  final double? horizontalTitleGap;
  final double? minVerticalPadding;
  final double? minLeadingWidth;
  final double? minTileHeight;
  final Color? hoverColor;
  final bool internalAddSemanticForOnTap;

  @override
  Widget build(BuildContext context) {
    final onChanged = AppHapticFeedback.wrapValueChanged<bool>(this.onChanged);
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        internalAddSemanticForOnTap: internalAddSemanticForOnTap,
        hoverColor: hoverColor,
        minTileHeight: minTileHeight,
        minLeadingWidth: minLeadingWidth,
        minVerticalPadding: minVerticalPadding,
        horizontalTitleGap: horizontalTitleGap,
        visualDensity: visualDensity,
        selectedTileColor: selectedTileColor,
        shape: shape,
        controlAffinity: controlAffinity,
        selected: selected,
        secondary: secondary,
        contentPadding: contentPadding,
        dense: dense,
        isThreeLine: isThreeLine,
        title: title,
        subtitle: subtitle,
        tileColor: tileColor,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
        focusNode: focusNode,
        splashRadius: splashRadius,
        overlayColor: overlayColor,
        mouseCursor: mouseCursor,
        dragStartBehavior: dragStartBehavior,
        materialTapTargetSize: materialTapTargetSize,
        thumbIcon: thumbIcon,
        trackOutlineColor: trackOutlineColor,
        trackColor: trackColor,
        thumbColor: thumbColor,
        onInactiveThumbImageError: onInactiveThumbImageError,
        inactiveThumbImage: inactiveThumbImage,
        onActiveThumbImageError: onActiveThumbImageError,
        activeThumbImage: activeThumbImage,
        inactiveTrackColor: inactiveTrackColor,
        inactiveThumbColor: inactiveThumbColor,
        activeTrackColor: activeTrackColor,
        activeThumbColor: activeThumbColor,
        activeColor: activeColor,
        onChanged: onChanged,
        value: value,
        enableFeedback: false,
      ),
    );
  }
}
