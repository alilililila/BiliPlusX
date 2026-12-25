import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/rcmd_source.dart';
import 'package:PiliPlus/pages/common/common_controller.dart'
    show RefreshImplMixin;
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class RcmdController extends CommonListController with RefreshImplMixin {
  late bool enableSaveLastData = Pref.enableSaveLastData;

  /// 可在设置页切换后立即生效，无需重启
  RcmdSource rcmdSource = Pref.rcmdSource;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    page = 0;
    queryData();
  }

  @override
  Future<LoadingState> customGetData() {
    return switch (rcmdSource) {
      RcmdSource.app => _appRcmd(page),
      // 桌面端：与官方 Windows 客户端一致，每次请求 30 条
      RcmdSource.desktop => VideoHttp.rcmdVideoList(
        freshIdx: page,
        ps: 30,
        desktop: true,
      ),
      RcmdSource.web => VideoHttp.rcmdVideoList(freshIdx: page, ps: 30),
    };
  }

  /// App 端推荐接口单次固定约 10 条（不支持 ps），这里一次取 3 页合并，
  /// 减少请求次数和滚到底的等待。已消费 3 页，queryData 里还会 ++，这里补 2。
  Future<LoadingState> _appRcmd(int freshIdx) async {
    final res = await Future.wait([
      for (var i = 0; i < 3; i++)
        VideoHttp.rcmdVideoListApp(freshIdx: freshIdx + i),
    ]);
    final merged = <dynamic>[];
    final seen = <String>{};
    for (final e in res) {
      switch (e) {
        case Success(:final response):
          for (final item in response as List) {
            final key = item.bvid ?? (item.aid != null ? 'av${item.aid}' : null);
            if (key == null || seen.add(key)) merged.add(item);
          }
        default:
          return e;
      }
    }
    page += 2;
    return Success(merged);
  }

  @override
  bool handleError(String? errMsg) {
    return enableSaveLastData;
  }

  @override
  void handleListResponse(List dataList) {
    if (enableSaveLastData && page == 0) {
      if (loadingState.value case Success(:final response)) {
        if (response != null && response.isNotEmpty) {
          if (response.length > 200) {
            dataList.addAll(response.take(50));
          } else {
            dataList.addAll(response);
          }
        }
      }
    }
  }

  @override
  Future<void> onRefresh() async {
    page = 0;
    isEnd = false;
    await queryData();
    SmartDialog.showToast('推荐已刷新');
  }

  void toTopAndRefresh() {
    scrollController.jumpToTop();
    showRefresh();
  }
}
