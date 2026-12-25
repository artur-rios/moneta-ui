import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Sets text buttons so their labels, not their padding, meet the column's edges: the [child] is drawn wider by the
/// text button theme's padding on the edges asked for, [start] and [end], and that padding hangs past them.
///
/// A text button's label sits inside its padding, so a link set on the keyline starts off it. Wrapped round a row or
/// a wrap of text buttons, each line's first label starts on the keyline ([start]) or its last label ends on the
/// column's edge ([end]).
class Flush extends SingleChildRenderObjectWidget {
  const Flush({
    required Widget super.child,
    this.start = false,
    this.end = false,
    super.key,
  });

  final bool start;
  final bool end;

  EdgeInsets _overhang(BuildContext context) {
    final direction = Directionality.of(context);
    final padding =
        Theme.of(context).textButtonTheme.style?.padding
            ?.resolve(const {})
            ?.resolve(direction) ??
        EdgeInsets.zero;
    final (leading, trailing) = direction == TextDirection.ltr
        ? (padding.left, padding.right)
        : (padding.right, padding.left);
    final before = start ? leading : 0.0;
    final after = end ? trailing : 0.0;
    return direction == TextDirection.ltr
        ? EdgeInsets.only(left: before, right: after)
        : EdgeInsets.only(left: after, right: before);
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFlush(_overhang(context));

  @override
  void updateRenderObject(BuildContext context, RenderFlush renderObject) {
    renderObject.overhang = _overhang(context);
  }
}

/// Lays [Flush]'s child out wider by its overhang and hangs that past its own edges.
class RenderFlush extends RenderShiftedBox {
  RenderFlush(this._overhang) : super(null);

  EdgeInsets _overhang;

  set overhang(EdgeInsets value) {
    if (value != _overhang) {
      _overhang = value;
      markNeedsLayout();
    }
  }

  double _less(double width) => math.max(0, width - _overhang.horizontal);

  BoxConstraints _wider(BoxConstraints constraints) => BoxConstraints(
    minWidth: constraints.minWidth + _overhang.horizontal,
    maxWidth: constraints.maxWidth + _overhang.horizontal,
    minHeight: constraints.minHeight,
    maxHeight: constraints.maxHeight,
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _less(child?.getMinIntrinsicWidth(height) ?? 0);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _less(child?.getMaxIntrinsicWidth(height) ?? 0);

  @override
  double computeMinIntrinsicHeight(double width) =>
      child?.getMinIntrinsicHeight(width + _overhang.horizontal) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child?.getMaxIntrinsicHeight(width + _overhang.horizontal) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child?.getDryLayout(_wider(constraints)) ?? Size.zero;
    return constraints.constrain(Size(_less(size.width), size.height));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_wider(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(-_overhang.left, 0);
    size = constraints.constrain(
      Size(_less(child.size.width), child.size.height),
    );
  }

  // The padding hanging past the edges still takes a tap, as far as the box this sits in lets one reach it.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) {
      return false;
    }
    final offset = (child.parentData! as BoxParentData).offset;
    if (!(offset & child.size).contains(position)) {
      return false;
    }
    if (hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
