import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/sidebar_page_layout.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/sub/sub/list.dart';
import 'package:PiliPlus/models_new/sub/sub_detail/data.dart';
import 'package:PiliPlus/models_new/sub/sub_detail/media.dart';
import 'package:PiliPlus/pages/common/page_order/page_order_btn_mixin.dart';
import 'package:PiliPlus/pages/subscription_detail/controller.dart';
import 'package:PiliPlus/pages/subscription_detail/widget/sub_video_card.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SubDetailPage extends StatefulWidget {
  const SubDetailPage({super.key});

  @override
  State<SubDetailPage> createState() => _SubDetailPageState();

  static Future<void>? toSubDetailPage(
    int id, {
    String? heroTag,
    SubItemModel? subInfo,
  }) {
    return Get.toNamed(
      '/subDetail',
      arguments: {
        'id': id,
        'subInfo': subInfo,
        'heroTag': heroTag,
      },
    );
  }
}

class _SubDetailPageState extends State<SubDetailPage>
    with
        GridMixin,
        PageOrderBtnMixin<SubDetailPage, SubDetailData, SubDetailItemModel> {
  @override
  late final SubDetailController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      SubDetailController(),
      tag: Utils.makeHeroTag(Get.parameters['id']),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final padding = MediaQuery.viewPaddingOf(context);
    final isWide = MediaQuery.isTabletOf(context);
    final Widget child = isWide
        ? _buildWide(theme, padding)
        : refreshIndicator(
            onRefresh: controller.onRefresh,
            child: CustomScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _appBar(theme, padding),
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: 7,
                    left: padding.left,
                    right: padding.right,
                    bottom: padding.bottom + 100,
                  ),
                  sliver: Obx(
                    () => _buildBody(controller.loadingState.value),
                  ),
                ),
              ],
            ),
          );
    return Material(color: theme.colorScheme.surface, child: child);
  }

  Widget _buildWide(ThemeData theme, EdgeInsets padding) {
    return Obx(
      () {
        final info = controller.subInfo;
        if (info == null) {
          final state = controller.loadingState.value;
          return SidebarPageLayout(
            sidebar: const SizedBox.shrink(),
            toolbar: const Row(children: [BackButton()]),
            child: switch (state) {
              Loading() => const Center(child: CircularProgressIndicator()),
              Error(:final errMsg) => Center(
                child: HttpError(
                  errMsg: errMsg,
                  onReload: controller.onReload,
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          );
        }
        final style = TextStyle(
          height: 1.2,
          fontSize: 12.5,
          color: theme.colorScheme.outline,
        );
        return SidebarPageLayout(
          sidebar: Padding(
            padding: const .all(16),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    Widget cover = NetworkImgLayer(
                      width: constraints.maxWidth,
                      height: constraints.maxWidth * 110 / 176,
                      src: info.cover,
                      borderRadius: const .all(.circular(6)),
                    );
                    if (controller.heroTag != null) {
                      cover = Hero(tag: controller.heroTag!, child: cover);
                    }
                    return cover;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  info.title!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () =>
                      Get.toNamed('/member?mid=${info.upper!.mid}'),
                  child: Text(
                    info.upper!.name!,
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(height: 8),
                Text('共${info.mediaCount}条视频', style: style),
                const SizedBox(height: 4),
                Text(
                  '${NumUtils.numFormat(info.viewCount ?? info.cntInfo?.play)}次播放',
                  style: style,
                ),
              ],
            ),
          ),
          toolbar: Row(
            children: [
              const BackButton(),
              Expanded(
                child: Column(
                  mainAxisAlignment: .center,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      info.title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '共${info.mediaCount}条视频',
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              pageOrderBtn,
              const SizedBox(width: 10),
            ],
          ),
          child: refreshIndicator(
            onRefresh: controller.onRefresh,
            child: CustomScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: 7,
                    left: padding.left,
                    right: padding.right,
                    bottom: 100,
                  ),
                  sliver: Obx(
                    () => _buildBody(controller.loadingState.value),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(LoadingState<List<SubDetailItemModel>?> loadingState) {
    return switch (loadingState) {
      Loading() => gridSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  if (index == response.length - 1) {
                    controller.onLoadMore();
                  }
                  return SubVideoCardH(
                    videoItem: response[index],
                  );
                },
                itemCount: response.length,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _appBar(ThemeData theme, EdgeInsets padding) {
    final info = controller.subInfo;
    if (info != null) return _buildAppBar(theme, padding, info);
    return Obx(() {
      return switch (controller.loadingState.value) {
        Loading() || Error() => const SliverAppBar(),
        Success() => _buildAppBar(
          theme,
          padding,
          controller.subInfo!,
        ),
      };
    });
  }

  Widget _buildAppBar(ThemeData theme, EdgeInsets padding, SubItemModel info) {
    final style = TextStyle(
      height: 1,
      fontSize: 12.5,
      color: theme.colorScheme.outline,
    );
    Widget cover = NetworkImgLayer(
      width: 176,
      height: 110,
      src: info.cover,
    );
    if (controller.heroTag != null) {
      cover = Hero(
        tag: controller.heroTag!,
        child: cover,
      );
    }
    return SliverAppBar.medium(
      expandedHeight: kToolbarHeight + 132,
      pinned: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info.title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          Text(
            '共${info.mediaCount}条视频',
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: theme.dividerColor.withValues(alpha: 0.2),
              ),
            ),
          ),
          padding: EdgeInsets.only(
            top: kToolbarHeight + padding.top + 10,
            left: 12 + padding.left,
            right: 12,
            bottom: 12,
          ),
          child: Row(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cover,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        info.title!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          Get.toNamed('/member?mid=${info.upper!.mid}'),
                      child: Text(
                        info.upper!.name!,
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('共${info.mediaCount}条视频', style: style),
                    const SizedBox(height: 4),
                    Text(
                      '${NumUtils.numFormat(info.viewCount ?? info.cntInfo?.play)}次播放',
                      style: style,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [pageOrderBtn, const SizedBox(width: 10)],
    );
  }
}
