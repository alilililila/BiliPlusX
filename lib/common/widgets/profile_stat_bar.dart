import 'package:material_ui/material_ui.dart';

/// 个人主页统计条（粉丝 / 关注 / 获赞等）统一的灰色圆角底。
class ProfileStatBar extends StatelessWidget {
  const ProfileStatBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
    this.filled = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    if (!filled) return content;
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.09 : 0.055,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: content,
    );
  }
}