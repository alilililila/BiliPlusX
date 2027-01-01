import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// 临时诊断（验证完删除）：
/// 记录视频页转场/首屏各阶段时间点与期间帧耗时，显示在页面左上角。
class PerfProbe {
  static final PerfProbe I = PerfProbe._();
  PerfProbe._();

  final ValueNotifier<String> text = ValueNotifier('');
  final List<String> _lines = [];
  final Stopwatch _sw = Stopwatch();
  bool _active = false;

  bool get active => _active;

  void start() {
    _lines.clear();
    _sw
      ..reset()
      ..start();
    if (!_active) {
      _active = true;
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    }
  }

  void mark(String label) {
    if (!_active) return;
    _add('$label@${_sw.elapsedMilliseconds}');
  }

  void _add(String line) {
    _lines.add(line);
    if (_lines.length > 34) _lines.removeAt(0);
    text.value = _lines.join('\n');
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    if (!_active) return;
    final deliverMs = _sw.elapsedMilliseconds;
    for (final t in timings) {
      final build = t.buildDuration.inMicroseconds / 1000;
      final raster = t.rasterDuration.inMicroseconds / 1000;
      final total = t.totalSpan.inMicroseconds / 1000;
      if (build < 4 && raster < 6 && total < 12) continue;
      final startRel = deliverMs - total.round();
      _add(
        'F~$startRel(${total.round()}) b${build.round()} r${raster.round()}',
      );
    }
  }
}

class PerfProbeOverlay extends StatelessWidget {
  const PerfProbeOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ValueListenableBuilder<String>(
        valueListenable: PerfProbe.I.text,
        builder: (_, s, _) => s.isEmpty
            ? const SizedBox.shrink()
            : Container(
                color: const Color(0x99000000),
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  s,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    height: 1.2,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
      ),
    );
  }
}
