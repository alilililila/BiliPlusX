import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// 只有在 [visible] 持续为 true 超过 [delay] 后才显示 [child]；
/// [visible] 变为 false 时立即隐藏。
///
/// 用于播放器加载指示等：短暂（1.5 秒内就加载完）的情况不再闪现一个加载图标。
class DelayedVisibility extends StatefulWidget {
  const DelayedVisibility({
    super.key,
    required this.visible,
    required this.child,
    this.delay = const Duration(milliseconds: 1500),
    this.duration = const Duration(milliseconds: 120),
  });

  final bool visible;
  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<DelayedVisibility> createState() => _DelayedVisibilityState();
}

class _DelayedVisibilityState extends State<DelayedVisibility> {
  Timer? _timer;
  bool _show = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(DelayedVisibility oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _sync();
    }
  }

  void _sync() {
    _timer?.cancel();
    if (widget.visible) {
      if (!_show) {
        _timer = Timer(widget.delay, () {
          if (mounted && widget.visible) {
            setState(() => _show = true);
          }
        });
      }
    } else if (_show) {
      _show = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 隐藏时只把不透明度降到 0（不绘制），点击穿透，避免出现"一闪而过"的加载图标
    return IgnorePointer(
      ignoring: !_show,
      child: AnimatedOpacity(
        opacity: _show ? 1 : 0,
        duration: widget.duration,
        child: widget.child,
      ),
    );
  }
}