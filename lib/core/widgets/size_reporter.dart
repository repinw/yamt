import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Reports the size of its child after a frame, whenever the size changes and
/// once after the first layout.
///
/// The report comes after the frame, never during layout, so the receiver may
/// call `setState`.
class SizeReporter extends SingleChildRenderObjectWidget {
  /// Reports the size of [child] to [onChanged].
  const new({required this.onChanged, required super.child, super.key});

  /// Called with the new size of the child.
  final ValueChanged<Size> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderObject renderObject,
  ) {
    (renderObject as _RenderSizeReporter).onChanged = onChanged;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  new(this.onChanged);

  ValueChanged<Size> onChanged;

  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reported) {
      return;
    }
    final changed = size;
    _reported = changed;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) {
        onChanged(changed);
      }
    });
  }
}
