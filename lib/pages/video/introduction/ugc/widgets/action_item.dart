import 'package:PiliPlus/common/widgets/custom_arc.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    this.icon,
    this.selectIcon,
    this.iconBuilder,
    this.selectIconBuilder,
    this.color,
    this.onTap,
    this.onLongPress,
    this.text,
    this.selectStatus = false,
    required this.semanticsLabel,
    this.expand = true,
    this.animation,
    this.onStartTriple,
    this.onCancelTriple,
  }) : assert(icon != null || iconBuilder != null),
       assert(
         !selectStatus || selectIcon != null || selectIconBuilder != null,
       ),
       _isThumbsUp = onStartTriple != null;

  final Icon? icon;
  final Icon? selectIcon;

  /// 自定义图标构建器（入参为按选中状态算好的颜色），优先于 [icon]/[selectIcon]
  final Widget Function(Color color)? iconBuilder;
  final Widget Function(Color color)? selectIconBuilder;

  /// 未选中状态下的图标颜色，缺省取 [icon] 的颜色，再缺省取 colorScheme.outline
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final bool selectStatus;
  final String semanticsLabel;
  final bool expand;
  final Animation<double>? animation;
  final VoidCallback? onStartTriple;
  final void Function([bool])? onCancelTriple;
  final bool _isThumbsUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    late final primary = !expand && colorScheme.isLight
        ? colorScheme.inversePrimary
        : colorScheme.primary;
    final iconColor = selectStatus
        ? primary
        : icon?.color ?? color ?? colorScheme.outline;
    Widget child = selectStatus
        ? selectIconBuilder?.call(iconColor) ??
              Icon(
                selectIcon!.icon,
                size: selectIcon!.size ?? icon?.size ?? 18,
                color: iconColor,
                semanticLabel: semanticsLabel,
              )
        : iconBuilder?.call(iconColor) ??
              Icon(
                icon!.icon,
                size: icon!.size ?? 18,
                color: iconColor,
                semanticLabel: semanticsLabel,
              );

    if (animation != null) {
      child = SizedBox.square(
        dimension: 28,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: animation!,
              builder: (context, child) =>
                  Arc(size: 28, color: primary, progress: -animation!.value),
            ),
            child,
          ],
        ),
      );
    } else {
      child = SizedBox.square(
        dimension: 28,
        child: Center(child: child),
      );
    }

    child = Material(
      type: .transparency,
      child: InkWell(
        borderRadius: const .all(.circular(6)),
        onTap: _isThumbsUp ? null : onTap,
        onLongPress: _isThumbsUp ? null : onLongPress,
        onSecondaryTap: PlatformUtils.isMobile || _isThumbsUp
            ? null
            : onLongPress,
        onTapDown: _isThumbsUp ? (_) => onStartTriple?.call() : null,
        onTapUp: _isThumbsUp ? (_) => onCancelTriple?.call(true) : null,
        onTapCancel: _isThumbsUp ? () => onCancelTriple?.call() : null,
        child: expand
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [child, _buildText(theme)],
              )
            : child,
      ),
    );
    return expand ? Expanded(child: child) : child;
  }

  Widget _buildText(ThemeData theme) {
    final hasText = text != null;
    final child = Text(
      hasText ? text! : '-',
      key: hasText ? ValueKey(text!) : null,
      style: TextStyle(
        color: selectStatus
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
        fontSize: theme.textTheme.labelSmall!.fontSize,
      ),
    );
    if (hasText) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: child,
      );
    }
    return child;
  }
}
