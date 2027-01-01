/*
 * This file is part of PiliPlus
 *
 * PiliPlus is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * PiliPlus is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with PiliPlus.  If not, see <https://www.gnu.org/licenses/>.
 */

// ignore_for_file: library_private_types_in_public_api, invalid_use_of_protected_member

import 'package:PiliPlus/pages/video/widgets/video_layout_constraints.dart';
import 'package:flutter/rendering.dart'
    show
        RenderObjectWithChildMixin,
        RenderObjectWithLayoutCallbackMixin,
        BoxHitTestResult,
        Constraints,
        LayoutCallback;
import 'package:flutter/widgets.dart';

class VideoLayoutBuilder extends AbstractLayoutBuilder<VideoLayoutConstraints> {
  const VideoLayoutBuilder({
    super.key,
    required this.theme,
    required this.isVertical,
    required this.horizontalScreen,
    required this.padding,
    required this.builder,
  });

  final int theme;
  final bool isVertical;
  final bool horizontalScreen;
  final EdgeInsets padding;

  @override
  final Widget Function(BuildContext context, VideoLayoutConstraints layoutInfo)
  builder;

  @override
  RenderObjectElement createElement() => _VideoLayoutElement(this);

  @override
  _RenderVideoLayoutBuilder createRenderObject(BuildContext context) =>
      _RenderVideoLayoutBuilder(
        theme: theme,
        padding: padding,
        isVertical: isVertical,
        horizontalScreen: horizontalScreen,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVideoLayoutBuilder renderObject,
  ) {
    renderObject
      ..theme = theme
      ..padding = padding
      ..isVertical = isVertical;
  }
}

class _VideoLayoutElement extends RenderObjectElement {
  _VideoLayoutElement(AbstractLayoutBuilder<VideoLayoutConstraints> super.widget);

  @override
  _RenderVideoLayoutBuilder get renderObject =>
      super.renderObject as _RenderVideoLayoutBuilder;

  Element? _child;
  VideoLayoutConstraints? _previousLayoutInfo;
  VideoLayoutConstraints? _lastLayoutInfo;
  bool _needsBuild = true;

  static bool _isSameLayout(
    VideoLayoutConstraints? lastLayoutInfo,
    VideoLayoutConstraints layoutInfo,
  ) {
    return lastLayoutInfo != null &&
        lastLayoutInfo.theme == layoutInfo.theme &&
        lastLayoutInfo.padding == layoutInfo.padding &&
        lastLayoutInfo.layoutType == layoutInfo.layoutType &&
        lastLayoutInfo.isVertical == layoutInfo.isVertical;
  }

  @override
  void visitChildren(ElementVisitor visitor) {
    if (_child != null) {
      visitor(_child!);
    }
  }

  @override
  void forgetChild(Element child) {
    assert(child == _child);
    _child = null;
    super.forgetChild(child);
  }

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    renderObject.updateCallback(rebuildWithConstraints);
  }

  @override
  void update(AbstractLayoutBuilder<VideoLayoutConstraints> newWidget) {
    assert(widget != newWidget);
    final oldWidget = widget as AbstractLayoutBuilder<VideoLayoutConstraints>;
    super.update(newWidget);
    assert(widget == newWidget);
    renderObject.updateCallback(rebuildWithConstraints);
    if (newWidget.updateShouldRebuild(oldWidget)) {
      _needsBuild = true;
      renderObject.scheduleLayoutCallback();
    }
  }

  @override
  void markNeedsBuild() {
    renderObject.scheduleLayoutCallback();
    _needsBuild = true;
  }

  @override
  void performRebuild() {
    renderObject.scheduleLayoutCallback();
    _needsBuild = true;
    super.performRebuild();
  }

  @override
  void unmount() {
    renderObject.updateCallback(null);
    super.unmount();
  }

  void rebuildWithConstraints(Constraints constraints) {
    final layoutInfo = renderObject.layoutInfo;
    if (!_needsBuild && _isSameLayout(_lastLayoutInfo, layoutInfo)) {
      return;
    }
    _lastLayoutInfo = layoutInfo;
    _rebuildWithConstraints(constraints);
  }

  void _rebuildWithConstraints(Constraints _) {
    final layoutInfo = renderObject.layoutInfo;
    @pragma('vm:notify-debugger-on-exception')
    void updateChildCallback() {
      Widget built;
      try {
        built = (widget as AbstractLayoutBuilder<VideoLayoutConstraints>)
            .builder(this, layoutInfo);
      } catch (e, stack) {
        built = ErrorWidget.builder(
          FlutterErrorDetails(
            exception: e,
            stack: stack,
            library: 'video_layout_builder',
            context: ErrorDescription('building $widget'),
          ),
        );
      }
      try {
        _child = updateChild(_child, built, null);
        assert(_child != null);
      } catch (e, stack) {
        built = ErrorWidget.builder(
          FlutterErrorDetails(
            exception: e,
            stack: stack,
            library: 'video_layout_builder',
            context: ErrorDescription('building $widget'),
          ),
        );
        _child = updateChild(null, built, slot);
      } finally {
        _needsBuild = false;
        _previousLayoutInfo = layoutInfo;
      }
    }

    final callback = _needsBuild || layoutInfo != _previousLayoutInfo
        ? updateChildCallback
        : null;
    owner!.buildScope(this, callback);
  }

  @override
  void insertRenderObjectChild(RenderObject child, Object? slot) {
    assert(slot == null);
    renderObject.child = child as RenderBox;
  }

  @override
  void moveRenderObjectChild(
    RenderObject child,
    Object? oldSlot,
    Object? newSlot,
  ) {
    assert(false);
  }

  @override
  void removeRenderObjectChild(RenderObject child, Object? slot) {
    assert(renderObject.child == child);
    renderObject.child = null;
  }
}

class _RenderVideoLayoutBuilder extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<VideoLayoutConstraints, RenderBox> {
  _RenderVideoLayoutBuilder({
    required this._theme,
    required this._isVertical,
    required this._horizontalScreen,
    required this._padding,
  });

  LayoutCallback<Constraints>? _callback;
  void updateCallback(LayoutCallback<Constraints>? value) {
    if (value == _callback) return;
    _callback = value;
    scheduleLayoutCallback();
  }

  @override
  void layoutCallback() => _callback?.call(constraints);

  int _theme;
  set theme(int value) {
    if (_theme == value) return;
    _theme = value;
    markNeedsLayout();
  }

  bool _isVertical;
  set isVertical(bool value) {
    if (_isVertical == value) return;
    _isVertical = value;
    markNeedsLayout();
  }

  final bool _horizontalScreen;

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (_padding == value) return;
    _padding = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    layoutInfo = VideoLayoutConstraints.tightFor(
      theme: _theme,
      padding: _padding,
      isVertical: _isVertical,
      layoutType: defineVideoLayoutType(
        constraints,
        horizontalScreen: _horizontalScreen,
        isVertical: _isVertical,
      ),
      width: constraints.maxWidth,
      height: constraints.maxHeight,
    );
    runLayoutCallback();
    child!.layout(constraints);
    size = constraints.biggest;
  }

  @override
  late VideoLayoutConstraints layoutInfo;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return child!.hitTest(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(child!, offset);
  }
}
