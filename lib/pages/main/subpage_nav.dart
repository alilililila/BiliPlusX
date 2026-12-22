import 'package:PiliPlus/pages/main/aux_nav.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 在平板侧栏模式下将页面压入内嵌 Navigator，保留侧栏；
/// 其它环境回退到原路由跳转。
Future<void>? openMainSubPage(
  Widget page,
  Future<dynamic>? Function() fallback,
) {
  final controller = Get.isRegistered<MainController>()
      ? Get.find<MainController>()
      : null;
  if (controller != null && !controller.useBottomNav) {
    final nav = MainAuxNav.navigator;
    if (MainAuxNav.subPage.value != null && nav != null) {
      return nav
          .push<void>(MaterialPageRoute<void>(builder: (_) => page))
          .then((_) {});
    }
    return controller.openSubPage(page);
  }
  return fallback()?.then((_) {});
}