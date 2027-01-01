import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// 临时诊断（验证完删除）：
/// 记录视频页转场/首屏各阶段时间点与期间帧耗时分解，显示在页面左上角。
///
/// 帧行格式：`F@起始ms t总 b0=vsync→build g2=build→raster b构建 r光栅`
/// b0 大 = 主线程(UI线程)被占住；g2 大 = 光栅线程/GPU 被占住。
class PerfProbe {
  static final PerfProbe I = PerfProbe._();
  PerfProbe._();

  final ValueNotifier<String> text = ValueNotifier('');
  final List<String> _lines = [];
  final Stopwatch _sw = Stopwatch();
  int _t0EpochUs = 0;
  bool _active = false;

  bool get active => _active;

  void start() {
    _lines.clear();
    _sw
      ..reset()
      ..start();
    _t0EpochUs = DateTime.now().microsecondsSinceEpoch;
    if (!_active) {
      _active = true;
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
    }
  }

  void mark(String label) {
    if (!_active) return;
    final prefix = '$label@';
    if (_lines.any((e) => e.startsWith(prefix))) return;
    _add('$label@${_sw.elapsedMilliseconds}');
  }

  void _add(String line) {
    _lines.add(line);
    if (_lines.length > 64) _lines.removeAt(0);
    text.value = _lines.join('\n');
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    if (!_active) return;
    for (final t in timings) {
      final vsync = t.timestampInMicroseconds(ui.FramePhase.vsyncStart);
      final rel = (vsync - _t0EpochUs) / 1000;
      if (rel < -100 || rel > 2000) continue;
      final total = t.totalSpan.inMicroseconds / 1000;
      final build = t.buildDuration.inMicroseconds / 1000;
      final raster = t.rasterDuration.inMicroseconds / 1000;
      if (total < 20 && build < 8 && raster < 8) continue;
      final b0 =
          (t.timestampInMicroseconds(ui.FramePhase.buildStart) - vsync) / 1000;
      final g2 =
          (t.timestampInMicroseconds(ui.FramePhase.rasterStart) -
              t.timestampInMicroseconds(ui.FramePhase.buildFinish)) /
          1000;
      _add(
        'F@${rel.round()} t${total.round()} b0=${b0.round()} '
        'g2=${g2.round()} b${build.round()} r${raster.round()}',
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
