import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 大屏详情页的通用双栏布局：左侧为封面信息侧栏，右侧为工具栏 + 内容区。
class SidebarPageLayout extends StatelessWidget {
  const SidebarPageLayout({
    super.key,
    required this.sidebar,
    required this.toolbar,
    required this.child,
  });

  final Widget sidebar;
  final Widget toolbar;
  final Widget child;

  static double sidebarWidthOf(BuildContext context) {
    final width = MediaQuery.widthOf(context);
    return math.min(310.0, math.max(250.0, width * 0.28));
  }

  @override
  Widget build(BuildContext context) {
    final theme = ColorScheme.of(context);
    final padding = MediaQuery.viewPaddingOf(context);
    return Row(
      crossAxisAlignment: .stretch,
      children: [
        SizedBox(
          width: sidebarWidthOf(context),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.light
                  ? theme.surfaceContainerLowest
                  : theme.surfaceContainerLow,
              border: Border(
                right: BorderSide(
                  color: theme.outlineVariant.withValues(alpha: 0.4),
                  width: 0.5,
                ),
              ),
            ),
            child: SingleChildScrollView(
              padding: .only(
                top: padding.top,
                bottom: padding.bottom + 16,
              ),
              child: sidebar,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: .only(
              top: padding.top,
              bottom: padding.bottom,
            ),
            child: Column(
              children: [
                SizedBox(height: kToolbarHeight, child: toolbar),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ],
    );
  }
}