import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';

class GlobalData {
  late int imgQuality = Pref.picQuality;

  num? coins;

  void afterCoin(num coin) {
    if (coins != null) {
      coins = coins! - coin;
    }
  }

  late Set<int> blackMids = Pref.blackMids;

  late Set<int> dynamicsBlockedMids = Pref.dynamicsBlockedMids;
  late Map<int, String> whitelistMids = Pref.whitelistMids;
  late Map<int, String> recommendBlockedMids = Pref.recommendBlockedMids;

  late bool dynamicsWaterfallFlow = Pref.dynamicsWaterfallFlow;

  late bool showMedal = Pref.showMedal;

  /// 少数无需重启即可生效的设置变更信号，页面按需监听，避免重建整棵应用树。
  final RxInt settingsVersion = 0.obs;

  void notifySettingsChanged() => settingsVersion.value++;

  // 私有构造函数
  GlobalData._();

  // 单例实例
  static final GlobalData _instance = GlobalData._();

  // 获取全局实例
  factory GlobalData() => _instance;
}

/// 上游在搜索等结果里统一按本地黑名单过滤用
///
/// 同时尊重本地白名单：白名单用户即使进了黑名单也保留，
/// 与本 fork 在推荐/热门/相关视频里的豁免行为保持一致。
extension BlockedMidsIterableExt<E> on Iterable<E> {
  Iterable<E> whereNotBlocked(Object? /* mid */ Function(E element) test) =>
      where((e) {
        final mid = test(e);
        if (mid is int && GlobalData().whitelistMids.containsKey(mid)) {
          return true;
        }
        return !GlobalData().blackMids.contains(mid);
      });
}