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

  /// 「上次看到这里」提示的插入位置，为前一批数据的条数
  int? lastRefreshAt;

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

  /// 本次请求是否首页首批（app 源会提前把 page 改掉，不能再用 page == 0 判断）
  bool _isFirstBatch = false;

  @override
  Future<LoadingState> customGetData() {
    _isFirstBatch = page == 0;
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

  /// 推荐流去重用的 key
  static String? _keyOf(dynamic item) =>
      item.bvid ?? (item.aid != null ? 'av${item.aid}' : null);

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
            final key = _keyOf(item);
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
    return enableSaveLastData &&
        loadingState.value.dataOrNull?.isNotEmpty == true;
  }

  @override
  void handleListResponse(List dataList, bool isRefresh) {
    if (!isRefresh) return;
    if (enableSaveLastData && _isFirstBatch) {
      if (loadingState.value case Success(:final response)) {
        if (response != null && response.isNotEmpty) {
          // 提示插在新数据之后，所以要记 addAll 之前的长度；开关每次现读，切了就生效
          if (Pref.savedRcmdTip) lastRefreshAt = dataList.length;
          // 追加上次数据时跳过新数据里已有的，避免刷新后重复
          final seen = {for (final item in dataList) _keyOf(item)};
          dataList.addAll(
            (response.length > 200 ? response.take(50) : response).where((item) {
              final key = _keyOf(item);
              return key == null || seen.add(key);
            }),
          );
        }
      }
    }
  }

  @override
  Future<void> onRefresh() async {
    page = 0;
    isEnd = false;
    lastRefreshAt = null;
    await queryData();
    SmartDialog.showToast('推荐已刷新');
  }

  void toTopAndRefresh() {
    scrollController.jumpToTop();
    showRefresh();
  }
}
