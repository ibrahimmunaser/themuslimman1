import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays [child] out so it always fits the space it is given, without
/// scrolling.
///
/// When the child is too tall at full size, it is laid out again slightly
/// smaller. The text is made smaller and given a wider line, so it wraps
/// into fewer lines. That keeps type larger than shrinking a finished
/// picture of the same text would. It never grows past its natural size.
///
/// Touches, painting and the position of text inside it all follow the
/// scaling, so links keep working.
class FitContent extends SingleChildRenderObjectWidget {
  const FitContent({super.key, super.child, this.minScale = 0.15});

  /// The smallest the content may become. Below this it is clipped rather
  /// than made unreadable.
  final double minScale;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFitContent(minScale: minScale);

  @override
  void updateRenderObject(BuildContext context, RenderFitContent renderObject) {
    renderObject.minScale = minScale;
  }
}

class RenderFitContent extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  RenderFitContent({required double minScale}) : _minScale = minScale;

  double _minScale;
  set minScale(double value) {
    if (_minScale == value) return;
    _minScale = value;
    markNeedsLayout();
  }

  double _scale = 1;
  bool _clipped = false;

  /// How much the content is scaled: 1 when it fits as it is.
  double get scale => _scale;

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  /// The child is laid out [scale] times wider, so that after scaling it
  /// exactly fills the width given.
  BoxConstraints _childConstraints(double width, double scale) {
    final inner = width / scale;
    return BoxConstraints(minWidth: inner, maxWidth: inner);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : null;
    if (width == null) {
      child.layout(constraints.loosen(), parentUsesSize: true);
      _scale = 1;
      _clipped = false;
      size = constraints.constrain(child.size);
      return;
    }

    double heightAt(double scale) {
      child.layout(_childConstraints(width, scale), parentUsesSize: true);
      return child.size.height * scale;
    }

    final room = constraints.maxHeight;
    var scale = 1.0;
    var height = heightAt(1);
    _clipped = false;
    if (room.isFinite && height > room) {
      if (heightAt(_minScale) > room) {
        scale = _minScale;
        _clipped = true;
      } else {
        // Biggest scale that still fits. Height only falls as the scale
        // does, so the answer can be found by halving.
        var low = _minScale;
        var high = 1.0;
        for (var i = 0; i < 12; i++) {
          final mid = (low + high) / 2;
          if (heightAt(mid) <= room) {
            low = mid;
          } else {
            high = mid;
          }
        }
        scale = low;
      }
      height = heightAt(scale);
    }
    _scale = scale;
    size = constraints.constrain(Size(width, height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(constraints.maxWidth, 0));

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    void paintScaled(PaintingContext context, Offset offset) {
      context.pushTransform(
        needsCompositing,
        offset,
        _transform,
        (context, offset) => context.paintChild(child, offset),
      );
    }

    if (_clipped) {
      context.pushClipRect(
        needsCompositing,
        offset,
        Offset.zero & size,
        paintScaled,
      );
    } else {
      paintScaled(context, offset);
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    return result.addWithPaintTransform(
      transform: _transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
