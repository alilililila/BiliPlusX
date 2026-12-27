import 'dart:math' as math;
import 'dart:ui' show ColorFilter;

/// 视频画面参数，每项 -100~100，0 为原始画面
///
/// 用 Flutter 颜色矩阵实现而不是写 mpv 的 brightness/contrast/... 属性：
/// 硬解直出（mediacodec）时 mpv 的画面均衡器不生效，颜色矩阵与解码路径无关。
/// 全 0 时不套任何滤镜，默认路径零额外开销。
class PictureParams {
  const PictureParams({
    this.brightness = 0,
    this.contrast = 0,
    this.saturation = 0,
    this.gamma = 0,
    this.hue = 0,
  });

  final int brightness;
  final int contrast;
  final int saturation;
  final int gamma;
  final int hue;

  static const empty = PictureParams();

  bool get isDefault =>
      brightness == 0 &&
      contrast == 0 &&
      saturation == 0 &&
      gamma == 0 &&
      hue == 0;

  /// [key] 沿用 mpv 属性名，菜单按同一套 key 读写
  int get(String key) => switch (key) {
    'brightness' => brightness,
    'contrast' => contrast,
    'saturation' => saturation,
    'gamma' => gamma,
    _ => hue,
  };

  PictureParams set(String key, int value) => switch (key) {
    'brightness' => copyWith(brightness: value),
    'contrast' => copyWith(contrast: value),
    'saturation' => copyWith(saturation: value),
    'gamma' => copyWith(gamma: value),
    _ => copyWith(hue: value),
  };

  PictureParams copyWith({
    int? brightness,
    int? contrast,
    int? saturation,
    int? gamma,
    int? hue,
  }) => PictureParams(
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    saturation: saturation ?? this.saturation,
    gamma: gamma ?? this.gamma,
    hue: hue ?? this.hue,
  );

  ColorFilter get colorFilter {
    // 亮度 ±100 → 通道偏移 ±100（0~255 尺度，约 ±39%）；对比度 ±100% 绕 128 中点缩放
    // 伽马是幂函数，矩阵只能线性近似：提亮中间调 ≈ 降对比 + 抬亮度
    final scale = 1 + contrast / 100 - gamma / 250;
    final around = 128 * (1 - scale) + brightness + gamma * 0.15;
    final contrastBrightness = <double>[
      scale, 0, 0, 0, around, //
      0, scale, 0, 0, around, //
      0, 0, scale, 0, around, //
      0, 0, 0, 1, 0,
    ];

    final s = 1 + saturation / 100;
    final ir = 0.2126 * (1 - s);
    final ig = 0.7152 * (1 - s);
    final ib = 0.0722 * (1 - s);
    final saturationMatrix = <double>[
      ir + s, ig, ib, 0, 0, //
      ir, ig + s, ib, 0, 0, //
      ir, ig, ib + s, 0, 0, //
      0, 0, 0, 1, 0,
    ];

    // 绕灰度轴旋转色相
    final r = hue / 100 * math.pi;
    final cosA = math.cos(r);
    final sinA = math.sin(r);
    const k = 1 / 3;
    final h1 = cosA + (1 - cosA) * k;
    final h2 = k * (1 - cosA) - math.sqrt(k) * sinA;
    final h3 = k * (1 - cosA) + math.sqrt(k) * sinA;
    final hueMatrix = <double>[
      h1, h2, h3, 0, 0, //
      h3, h1, h2, 0, 0, //
      h2, h3, h1, 0, 0, //
      0, 0, 0, 1, 0,
    ];

    return ColorFilter.matrix(
      _concat(_concat(hueMatrix, saturationMatrix), contrastBrightness),
    );
  }

  /// 先 [b] 后 [a] 的 4x5 仿射矩阵复合
  static List<double> _concat(List<double> a, List<double> b) {
    final out = List<double>.filled(20, 0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        var v = col == 4 ? a[row * 5 + 4] : 0.0;
        for (var k = 0; k < 4; k++) {
          v += a[row * 5 + k] * b[k * 5 + col];
        }
        out[row * 5 + col] = v;
      }
    }
    return out;
  }
}