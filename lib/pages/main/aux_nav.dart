import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// 平板侧栏内嵌页面内使用的二级导航入口。
/// 二级页直接压在当前内嵌 Navigator 上，侧栏保持可见。
abstract final class MainAuxNav {
  static const baseRouteName = '/__mainAuxBase__';

  static GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>(
    debugLabel: 'mainAuxNav',
  );

  static final Rxn<Widget> subPage = Rxn<Widget>();
  static final observer = _MainAuxNavigatorObserver();
  static Completer<void>? _subPageCompleter;

  static void reset() {
    key = GlobalKey<NavigatorState>(debugLabel: 'mainAuxNav');
  }

  static NavigatorState? get navigator {
    final state = key.currentState;
    return state != null && state.mounted ? state : null;
  }

  static bool push(Widget page) {
    final nav = navigator;
    if (nav == null) return false;
    nav.push(MaterialPageRoute<void>(builder: (_) => page));
    return true;
  }

  static Future<T?>? pushOr<T>(
    Widget page,
    Future<T?>? Function() fallback,
  ) {
    final nav = navigator;
    if (nav == null) return fallback();
    return nav.push<T>(MaterialPageRoute<T>(builder: (_) => page));
  }

  static Future<void> openSubPage(Widget page) {
    closeSubPage();
    reset();
    final completer = Completer<void>();
    _subPageCompleter = completer;
    subPage.value = page;
    return completer.future;
  }

  static void closeSubPage() {
    if (subPage.value == null) return;
    subPage.value = null;
    final completer = _subPageCompleter;
    _subPageCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }
}

class _MainAuxNavigatorObserver extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute?.settings.name == MainAuxNav.baseRouteName) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        MainAuxNav.closeSubPage();
      });
    }
  }
}