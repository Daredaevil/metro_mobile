import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Shared coordinate space for all transparent Start faces.
class StartWallpaper extends InheritedWidget {
  const StartWallpaper({
    required this.image,
    required this.viewport,
    required this.frame,
    required this.scroll,
    required super.child,
    super.key,
  });
  final ImageProvider? image;
  final GlobalKey viewport;
  final Size frame;
  final ScrollController scroll;
  @override
  bool updateShouldNotify(StartWallpaper oldWidget) =>
      image != oldWidget.image ||
      frame != oldWidget.frame ||
      scroll != oldWidget.scroll;

  static Widget? window(BuildContext context) {
    final data = context.dependOnInheritedWidgetOfExactType<StartWallpaper>();
    if (data == null || data.image == null) return null;
    return _Window(
      data: data,
      reduced: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      child: Image(
        image: data.image!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _Window extends SingleChildRenderObjectWidget {
  const _Window({
    required this.data,
    required this.reduced,
    required super.child,
  });
  final StartWallpaper data;
  final bool reduced;
  @override
  _WindowBox createRenderObject(BuildContext context) =>
      _WindowBox(data, reduced);
  @override
  void updateRenderObject(BuildContext context, _WindowBox renderObject) =>
      renderObject.update(data, reduced);
}

// Lay out every copy at the same size and only paint the area behind this
// face. Flutter's image cache shares the decoded image between all windows.
class _WindowBox extends RenderProxyBox {
  _WindowBox(this.data, this.reduced);
  StartWallpaper data;
  bool reduced;
  void update(StartWallpaper next, bool disable) {
    if (attached) data.scroll.removeListener(markNeedsPaint);
    data = next;
    reduced = disable;
    if (attached) data.scroll.addListener(markNeedsPaint);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    data.scroll.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    data.scroll.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    child!.layout(
      BoxConstraints.tight(Size(data.frame.width, data.frame.height * 1.24)),
      parentUsesSize: true,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
  @override
  void paint(PaintingContext context, Offset offset) {
    final viewport = data.viewport.currentContext?.findRenderObject();
    if (viewport == null || !data.scroll.hasClients) return;
    final local = localToGlobal(Offset.zero, ancestor: viewport);
    final position = data.scroll.position;
    final extent = math.max(1.0, position.maxScrollExtent);
    final travel = math.min(
      extent * .35,
      child!.size.height - data.frame.height,
    );
    final shift = reduced
        ? 0.0
        : travel * (position.pixels / extent).clamp(0.0, 1.0);
    context.pushClipRect(needsCompositing, offset, Offset.zero & size, (
      context,
      offset,
    ) {
      context.paintChild(child!, offset - local - Offset(0, shift));
    });
  }
}
