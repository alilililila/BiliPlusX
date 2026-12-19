import 'dart:math' as math;

import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:material_ui/material_ui.dart';

/// 参考 YuiBili `TabletRailNav` 的平板侧栏：
/// - 78dp 宽；
/// - 主区导航可滚动（首页 / 动态等），「我的」底部锚定；
/// - 选中项为浅粉圆角底 + 主题粉线框图标/文字，未选中灰色；
/// - 图标为 YuiBili 同款自绘细线图标（20dp，选中加粗）。
class TabletRailNav extends StatelessWidget {
  const TabletRailNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.colorScheme,
    this.showLabels = true,
    this.showDynBadge = false,
    this.dynCount = 0,
    this.showDynBadgeNumber = false,
    this.bottomExtras,
  });

  static const double railWidth = 78;

  final List<NavigationBarType> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ColorScheme colorScheme;
  final bool showLabels;
  final bool showDynBadge;
  final int dynCount;
  final bool showDynBadgeNumber;
  final Widget? bottomExtras;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final homeIndex = items.indexOf(NavigationBarType.home);
    final mineIndex = items.indexOf(NavigationBarType.mine);

    final primary = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final type = items[i];
      if (type == NavigationBarType.mine) continue;
      primary.add(
        Padding(
          padding: EdgeInsets.only(top: primary.isEmpty ? 0 : 10),
          child: _RailItem(
            type: type,
            selected: i == selectedIndex,
            showLabel: showLabels,
            colorScheme: colorScheme,
            badge: type == NavigationBarType.dynamics && showDynBadge
                ? Badge(
                    isLabelVisible: true,
                    label: showDynBadgeNumber ? Text('$dynCount') : null,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _RailIcon(
                      kind: _RailIconKind.dynamics,
                      color: i == selectedIndex
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      selected: i == selectedIndex,
                    ),
                  )
                : null,
            onTap: () => onSelected(i),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: padding.left),
      child: SizedBox(
        width: railWidth,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            8,
            padding.top + 16,
            8,
            padding.bottom + 28,
          ),
          child: Column(
            children: [
              if (homeIndex >= 0) ...[
                _BrandMark(
                  color: colorScheme.primary,
                  onTap: () => onSelected(homeIndex),
                ),
                const SizedBox(height: 14),
              ],
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(children: primary),
                ),
              ),
              if (bottomExtras != null) ...[
                bottomExtras!,
                const SizedBox(height: 12),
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

/// 顶部品牌标：粉色圆角方块（38dp，圆角 10dp），中间白色 P；与 Android 启动图标同款。
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '首页',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          size: const Size.square(38),
          painter: _BrandMarkPainter(color: color),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.shortestSide * 28 / 108),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..isAntiAlias = true
        ..color = color,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: 'P',
        style: TextStyle(
          color: Colors.white,
          fontSize: size.shortestSide * 0.58,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(_BrandMarkPainter oldDelegate) =>
      oldDelegate.color != color;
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
    final kind = switch (type) {
      NavigationBarType.home => _RailIconKind.home,
      NavigationBarType.dynamics => _RailIconKind.dynamics,
      NavigationBarType.mine => _RailIconKind.profile,
    };
    final icon = _RailIcon(kind: kind, color: color, selected: selected);

    return Semantics(
      button: true,
      selected: selected,
      label: type.label,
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
                SizedBox(width: 20, height: 20, child: Center(child: badge ?? icon)),
                if (showLabel) ...[
                  const SizedBox(height: 4),
                  Text(
                    type.label,
                    style: TextStyle(
                      fontSize: 10.5,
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

enum _RailIconKind { home, dynamics, profile }

class _RailIcon extends StatelessWidget {
  const _RailIcon({
    required this.kind,
    required this.color,
    required this.selected,
  });

  final _RailIconKind kind;
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(20),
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
          ..quadraticBezierTo(cx + 5.2 * s, floor, cx + 5.2 * s, floor - 1.4 * s)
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
    }
  }

  @override
  bool shouldRepaint(_RailIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.bold != bold;
}

/// YuiBili 同款细线搜索图标，供侧栏底部搜索入口使用。
class YuiRailSearchIcon extends StatelessWidget {
  const YuiRailSearchIcon({
    super.key,
    required this.color,
    this.size = 20,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SearchIconPainter(color: color),
    );
  }
}

class _SearchIconPainter extends CustomPainter {
  const _SearchIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.8
      ..color = color;
    final r = size.shortestSide * 0.31;
    final cx = size.width * 0.44;
    final cy = size.height * 0.44;
    canvas.drawCircle(Offset(cx, cy), r, paint);
    final offset = r * 0.72;
    canvas.drawLine(
      Offset(cx + offset, cy + offset),
      Offset(size.width * 0.88, size.height * 0.88),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SearchIconPainter oldDelegate) =>
      oldDelegate.color != color;
}