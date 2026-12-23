import 'dart:math' as math;
import 'dart:typed_data' show Float64List;

import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:material_ui/material_ui.dart';

/// 参考 YuiBili `TabletRailNav` 的平板侧栏：
/// - 78dp 宽；
/// - 主区导航可滚动（首页 / 动态等），「我的」底部锚定；
/// - 选中项为浅粉圆角底 + 主题粉线框图标/文字，未选中灰色；
/// - 图标为 YuiBili 同款自绘细线图标（22dp，选中加粗）。
class TabletRailNav extends StatelessWidget {
  const TabletRailNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.colorScheme,
    this.showLabels = true,
    this.dynCount = 0,
    this.showDynBadgeNumber = false,
    this.afterDynamics,
    this.bottomExtras,
  });

  static const double railWidth = 72;

  final List<NavigationBarType> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ColorScheme colorScheme;
  final bool showLabels;
  final int dynCount;
  final bool showDynBadgeNumber;
  final Widget? afterDynamics;
  final Widget? bottomExtras;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final mineIndex = items.indexOf(NavigationBarType.mine);

    final primary = <Widget>[];
    var insertedAfterDynamics = false;
    void addPrimary(Widget child) {
      primary.add(
        Padding(
          padding: EdgeInsets.only(top: primary.isEmpty ? 0 : 12),
          child: child,
        ),
      );
    }

    for (var i = 0; i < items.length; i++) {
      final type = items[i];
      if (type == NavigationBarType.mine) continue;
      addPrimary(
        _RailItem(
          type: type,
          selected: i == selectedIndex,
          showLabel: showLabels,
          colorScheme: colorScheme,
          badge: type == NavigationBarType.dynamics && dynCount > 0
              ? NavDynBadge(
                  count: dynCount,
                  showNumber: showDynBadgeNumber,
                  child: YuiNavIcon(
                    type: type,
                    color: i == selectedIndex
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                    selected: i == selectedIndex,
                  ),
                )
              : null,
          onTap: () => onSelected(i),
        ),
      );
      if (type == NavigationBarType.dynamics && afterDynamics != null) {
        addPrimary(afterDynamics!);
        insertedAfterDynamics = true;
      }
    }
    if (!insertedAfterDynamics && afterDynamics != null) {
      addPrimary(afterDynamics!);
    }

    return Padding(
      padding: EdgeInsets.only(left: padding.left),
      child: SizedBox(
        width: railWidth,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            padding.top + 20,
            8,
            padding.bottom + 36,
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(children: primary),
                ),
              ),
              if (bottomExtras != null) ...[
                bottomExtras!,
                const SizedBox(height: 14),
              ],
              if (mineIndex >= 0)
                _RailItem(
                  type: NavigationBarType.mine,
                  selected: mineIndex == selectedIndex,
                  showLabel: showLabels,
                  colorScheme: colorScheme,
                  onTap: () => onSelected(mineIndex),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.type,
    required this.selected,
    required this.showLabel,
    required this.colorScheme,
    required this.onTap,
    this.badge,
  });

  final NavigationBarType type;
  final bool selected;
  final bool showLabel;
  final ColorScheme colorScheme;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final color = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;
    final icon =
        badge ?? YuiNavIcon(type: type, color: color, selected: selected);

    return TabletRailAction(
      icon: icon,
      label: type.label,
      selected: selected,
      showLabel: showLabel,
      colorScheme: colorScheme,
      onTap: onTap,
    );
  }
}

/// 侧栏通用按钮：统一导航项与底部搜索/消息入口的尺寸、圆角与文字样式。
class TabletRailAction extends StatelessWidget {
  const TabletRailAction({
    super.key,
    required this.icon,
    required this.label,
    required this.colorScheme,
    required this.onTap,
    this.selected = false,
    this.showLabel = true,
  });

  final Widget icon;
  final String label;
  final ColorScheme colorScheme;
  final VoidCallback onTap;
  final bool selected;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final color = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected
            ? colorScheme.primary.withValues(alpha: 0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Center(child: icon),
                ),
                if (showLabel) ...[
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.0,
                      color: color,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _RailIconKind { home, dynamics, profile, search, message }

class _RailIcon extends StatelessWidget {
  const _RailIcon({
    required this.kind,
    required this.color,
    required this.selected,
    this.size = 22,
  });

  final _RailIconKind kind;
  final Color color;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RailIconPainter(kind: kind, color: color, bold: selected),
    );
  }
}

/// 坐标与线宽直接照搬 YuiBili `TabletRailNav.RailIconCanvas`。
class _RailIconPainter extends CustomPainter {
  const _RailIconPainter({
    required this.kind,
    required this.color,
    required this.bold,
  });

  final _RailIconKind kind;
  final Color color;
  final bool bold;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 20;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = (bold ? 1.9 : 1.6) * s
      ..color = color;

    switch (kind) {
      case _RailIconKind.home:
        final side = 7.0 * s;
        final roof = cy - 6.2 * s;
        final floor = cy + 6.2 * s;
        final path = Path()
          ..moveTo(cx - side, cy - 0.5 * s)
          ..lineTo(cx, roof)
          ..lineTo(cx + side, cy - 0.5 * s)
          ..moveTo(cx - 5.2 * s, cy + 1.0 * s)
          ..lineTo(cx - 5.2 * s, floor - 1.4 * s)
          ..quadraticBezierTo(cx - 5.2 * s, floor, cx - 3.8 * s, floor)
          ..lineTo(cx + 3.8 * s, floor)
          ..quadraticBezierTo(
            cx + 5.2 * s,
            floor,
            cx + 5.2 * s,
            floor - 1.4 * s,
          )
          ..lineTo(cx + 5.2 * s, cy + 1.0 * s);
        canvas
          ..drawPath(path, paint)
          ..drawLine(
            Offset(cx, floor - 3.2 * s),
            Offset(cx, floor),
            paint,
          );
      case _RailIconKind.dynamics:
        // YuiBili 动态图标：开口圆弧 + 两条短横 + 右上角圆点（d * 0.92）
        final d = s * 0.92;
        final radius = 6.8 * d;
        canvas
          ..drawArc(
            Rect.fromCircle(center: Offset(cx, cy), radius: radius),
            -12 * math.pi / 180,
            294 * math.pi / 180,
            false,
            paint,
          )
          ..drawLine(
            Offset(cx - 3 * d, cy),
            Offset(cx - 2 * d, cy),
            paint,
          )
          ..drawLine(
            Offset(cx + 2 * d, cy),
            Offset(cx + 3 * d, cy),
            paint,
          )
          ..drawCircle(
            Offset(cx + 4.9 * d, cy - 4.9 * d),
            2 * d,
            Paint()
              ..isAntiAlias = true
              ..style = PaintingStyle.fill
              ..color = color,
          );
      case _RailIconKind.profile:
        canvas.drawCircle(Offset(cx, cy - 3.4 * s), 3.0 * s, paint);
        final path = Path()
          ..moveTo(cx - 6.0 * s, cy + 6.2 * s)
          ..cubicTo(
            cx - 5.4 * s,
            cy + 1.2 * s,
            cx + 5.4 * s,
            cy + 1.2 * s,
            cx + 6.0 * s,
            cy + 6.2 * s,
          );
        canvas.drawPath(path, paint);
      case _RailIconKind.message:
        // 纵向上拉到和其他导航图标一致的高度，描边宽度保持不变
        const stretchY = 1.28;
        final stretch = Float64List.fromList([
          1,
          0,
          0,
          0,
          0,
          stretchY,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          -(stretchY - 1) * cy,
          0,
          1,
        ]);
        final bell =
            (Path()
                  ..moveTo(cx - 5.4 * s, cy + 2.8 * s)
                  ..quadraticBezierTo(
                    cx - 3.5 * s,
                    cy + 1.6 * s,
                    cx - 3.5 * s,
                    cy - 1.0 * s,
                  )
                  ..cubicTo(
                    cx - 3.5 * s,
                    cy - 6.2 * s,
                    cx + 3.5 * s,
                    cy - 6.2 * s,
                    cx + 3.5 * s,
                    cy - 1.0 * s,
                  )
                  ..quadraticBezierTo(
                    cx + 3.5 * s,
                    cy + 1.6 * s,
                    cx + 5.4 * s,
                    cy + 2.8 * s,
                  )
                  ..close())
                .transform(stretch);
        final clapper =
            (Path()
                  ..moveTo(cx - 1.9 * s, cy + 3.6 * s)
                  ..quadraticBezierTo(
                    cx,
                    cy + 6.0 * s,
                    cx + 1.9 * s,
                    cy + 3.6 * s,
                  ))
                .transform(stretch);
        canvas
          ..drawPath(bell, paint)
          ..drawPath(clapper, paint);
      case _RailIconKind.search:
        paint.strokeWidth = 1.8 * s;
        final circleCenter = Offset(cx - 0.9 * s, cy - 0.9 * s);
        final r = 5.9 * s;
        canvas.drawCircle(circleCenter, r, paint);
        final offset = r * 0.72;
        canvas.drawLine(
          Offset(circleCenter.dx + offset, circleCenter.dy + offset),
          Offset(cx + 7.2 * s, cy + 7.2 * s),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_RailIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.bold != bold;
}

/// 动态未读红点/数字角标：平板侧栏与手机底部导航共用。
class NavDynBadge extends StatelessWidget {
  const NavDynBadge({
    super.key,
    required this.count,
    required this.showNumber,
    required this.child,
  });

  final int count;
  final bool showNumber;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: showNumber ? Text('$count') : null,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: child,
    );
  }
}

/// 导航栏通用图标（首页 / 动态 / 我的）：平板侧栏与手机底部导航共用同一套 YuiBili 细线图标。
class YuiNavIcon extends StatelessWidget {
  const YuiNavIcon({
    super.key,
    required this.type,
    required this.color,
    this.selected = false,
    this.size = 22,
  });

  final NavigationBarType type;
  final Color color;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final kind = switch (type) {
      NavigationBarType.home => _RailIconKind.home,
      NavigationBarType.dynamics => _RailIconKind.dynamics,
      NavigationBarType.mine => _RailIconKind.profile,
    };
    return _RailIcon(kind: kind, color: color, selected: selected, size: size);
  }
}

/// YuiBili 同款细线搜索图标，供侧栏底部搜索入口使用。
class YuiRailSearchIcon extends StatelessWidget {
  const YuiRailSearchIcon({
    super.key,
    required this.color,
    this.selected = false,
    this.size = 22,
  });

  final Color color;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _RailIcon(
      kind: _RailIconKind.search,
      color: color,
      selected: selected,
      size: size,
    );
  }
}

/// YuiBili 同款细线消息图标，供侧栏底部消息入口使用。
class YuiRailMessageIcon extends StatelessWidget {
  const YuiRailMessageIcon({
    super.key,
    required this.color,
    this.selected = false,
    this.size = 22,
  });

  final Color color;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    return _RailIcon(
      kind: _RailIconKind.message,
      color: color,
      selected: selected,
      size: size,
    );
  }
}
