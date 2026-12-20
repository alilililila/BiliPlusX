import 'package:material_ui/material_ui.dart';

/// YuiBili 风格的浅粉底图标：圆角方块 + 主题粉图标。
///
/// 设置项与「我的」页快捷入口复用同一套视觉：
/// - 默认 34dp、圆角 10dp、图标 20dp；
/// - 底色取主题主色的浅色叠加（亮色 15%，暗色 12%）。
class PinkIconChip extends StatelessWidget {
  const PinkIconChip({
    super.key,
    required this.child,
    this.size = 38,
    this.iconSize = 20,
    this.radius = 11,
  });

  final Widget child;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    final primary = scheme.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.12 : 0.15,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(
        width: iconSize,
        height: iconSize,
        child: IconTheme.merge(
          data: IconThemeData(color: primary, size: iconSize),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// 为可空的 leading 图标套上粉底；为空时原样返回 null。
Widget? pinkIconChip(Widget? child, {double size = 38, double iconSize = 20}) {
  if (child == null) return null;
  return PinkIconChip(size: size, iconSize: iconSize, child: child);
}
