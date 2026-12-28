import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Obx(() {
      GlobalData().settingsVersion.value;
      final colorScheme = ColorScheme.of(context);
      final child = Container(
        clipBehavior: .hardEdge,
        margin: const .symmetric(horizontal: Style.safeSpace),
        decoration: const BoxDecoration(borderRadius: Style.mdRadius),
        child: refreshIndicator(
          key: controller.refreshKey,
          onRefresh: controller.onRefresh,
          child: CustomScrollView(
            controller: controller.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const .only(top: Style.cardSpace, bottom: 100),
                sliver: Obx(
                  () => _buildBody(controller.loadingState.value),
                ),
              ),
            ],
          ),
        ),
      );
      if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
        return ScaffoldLayout(
          body: child,
          fab: Padding(
            padding: const .only(
              right: kFloatingActionButtonMargin,
              bottom: 80 + kFloatingActionButtonMargin,
            ),
            child: FloatingActionButton(
              tooltip: '刷新',
              onPressed: controller.toTopAndRefresh,
              backgroundColor: colorScheme.secondaryContainer,
              foregroundColor: colorScheme.onSecondaryContainer,
              child: const Icon(Icons.refresh),
            ),
          ),
        );
      }
      return child;
    });
  }

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.cardSpace,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Pref.recommendCardWidth,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(85),
  );

  Widget _buildBody(LoadingState<List<dynamic>?> loadingState) {
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  // 还剩 4 条就预取下一批，滚到底不白
                  if (index >= response.length - 4) {
                    controller.onLoadMore();
                  }
                  final lastRefreshAt = controller.lastRefreshAt;
                  if (index == lastRefreshAt) {
                    return GestureDetector(
                      onTap: controller.toTopAndRefresh,
                      child: Card(
                        child: Container(
                          alignment: Alignment.center,
                          padding: const .symmetric(horizontal: 10),
                          child: Text(
                            '上次看到这里\n点击刷新',
                            textAlign: .center,
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  // 插入提示卡片后，后面的卡片要顺延一位
                  final itemIndex = lastRefreshAt != null &&
                          index > lastRefreshAt
                      ? index - 1
                      : index;
                  return VideoCardV(
                    videoItem: response[itemIndex],
                    smallFont: !MediaQuery.isTabletOf(context),
                    onRemove: () {
                      if (lastRefreshAt != null && itemIndex < lastRefreshAt) {
                        controller.lastRefreshAt = lastRefreshAt - 1;
                      }
                      controller.loadingState
                        ..value.data!.removeAt(itemIndex)
                        ..refresh();
                    },
                  );
                },
                itemCount: controller.lastRefreshAt != null
                    ? response.length + 1
                    : response.length,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 20,
      child: VideoCardVSkeleton(),
    ),
  );
}
