import 'dart:async';
import 'dart:math';

import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/pages/common/common_controller.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/wbi_sign.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class HomeController extends GetxController
    with GetSingleTickerProviderStateMixin, ScrollOrRefreshMixin {
  late List<HomeTabType> tabs;
  late TabController tabController;
  bool _tabInitialized = false;
  final RxInt tabConfigVersion = 0.obs;

  RxBool? showTopBar;
  late final bool hideTopBar;

  bool enableSearchWord = Pref.enableSearchWord;
  late final RxString defaultSearch = ''.obs;
  late int lateCheckSearchAt = 0;

  ScrollOrRefreshMixin get controller => tabs[tabController.index].ctr();

  @override
  ScrollController get scrollController => controller.scrollController;

  AccountService accountService = Get.find<AccountService>();

  @override
  void onInit() {
    super.onInit();

    hideTopBar = !(Pref.useSideBar && DeviceUtils.isTablet) && Pref.hideTopBar;
    if (hideTopBar) {
      final mainCtr = Get.find<MainController>();
      switch (mainCtr.barHideType) {
        case .instant:
          showTopBar = RxBool(true);
        case .sync:
          mainCtr.barOffset ??= RxDouble(0.0);
      }
    }

    if (enableSearchWord) {
      lateCheckSearchAt = DateTime.now().millisecondsSinceEpoch;
      querySearchDefault();
    }

    setTabConfig();
  }

  @override
  Future<void> onRefresh() => controller.onRefresh();

  @override
  Future<void> showRefresh() => controller.showRefresh();

  void setTabConfig() {
    final oldController = _tabInitialized ? tabController : null;
    final currentType =
        oldController != null &&
            oldController.index >= 0 &&
            oldController.index < tabs.length
        ? tabs[oldController.index]
        : HomeTabType.rcmd;
    final available = HomeTabType.visible(
      showHk: Pref.apiHKUrl.isNotEmpty,
    );
    final cached = GStorage.setting.get(SettingBoxKey.tabBarSort) as List?;
    final configured = cached
        ?.map((i) => HomeTabType.values[i])
        .where(available.contains)
        .toList();
    tabs = configured == null || configured.isEmpty
        ? available.toList()
        : configured;
    final initialType = tabs.contains(currentType)
        ? currentType
        : HomeTabType.rcmd;
    tabController = TabController(
      initialIndex: max(0, tabs.indexOf(initialType)),
      length: tabs.length,
      vsync: this,
    );
    _tabInitialized = true;
    if (oldController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        oldController.dispose();
      });
    }
    tabConfigVersion.value++;
  }

  @override
  void dispose() {
    if (_tabInitialized) {
      tabController.dispose();
    }
    super.dispose();
  }

  Future<void> querySearchDefault() async {
    try {
      final res = await Request().get(
        Api.searchDefault,
        queryParameters: await WbiSign.makSign({'web_location': 333.1365}),
      );
      if (res.data['code'] == 0) {
        defaultSearch.value = res.data['data']?['name'] ?? '';
        // defaultSearch.value = res.data['data']?['show_name'] ?? '';
      }
    } catch (_) {}
  }
}
