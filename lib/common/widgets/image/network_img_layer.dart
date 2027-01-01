import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Hero 飞行时复用来源侧已解码的图片，避免飞行途中闪占位图
Widget heroImgShuttle(
  BuildContext context,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext fromContext,
  BuildContext toContext,
) => (fromContext.widget as Hero).child;

class NetworkImgLayer extends StatelessWidget {
  const NetworkImgLayer({
    super.key,
    required this.src,
    required this.width,
    required this.height,
    this.type = .def,
    this.fadeOutDuration = const Duration(milliseconds: 120),
    this.fadeInDuration = const Duration(milliseconds: 120),
    this.quality = 1,
    this.borderRadius = Style.mdRadius,
    this.getPlaceHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.cacheWidth,
    this.color,
    this.colorBlendMode,
  });

  final String? src;
  final double width;
  final double height;
  final ImageType type;
  final Duration fadeOutDuration;
  final Duration fadeInDuration;
  final int quality;
  final BorderRadius borderRadius;
  final ValueGetter<Widget>? getPlaceHolder;
  final BoxFit fit;
  final Alignment alignment;
  final bool? cacheWidth;
  final Color? color;
  final BlendMode? colorBlendMode;

  static Color? reduceLuxColor = Pref.reduceLuxColor;
  static bool reduce = false;

  @override
  Widget build(BuildContext context) {
    final isEmote = type == ImageType.emote;
    final isAvatar = type == ImageType.avatar;
    if (src?.isNotEmpty == true) {
      Widget child = _buildImage(context, isEmote: isEmote, isAvatar: isAvatar);
      if (isEmote) {
        return child;
      } else if (isAvatar) {
        return ClipOval(child: child);
      } else {
        return ClipRRect(borderRadius: borderRadius, child: child);
      }
    } else {
      return getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar);
    }
  }

  Widget _buildImage(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    final double? w = width.isFinite ? width : null;
    final double? h = height.isFinite ? height : null;
    int? memCacheWidth, memCacheHeight;
    if (w != null && h != null) {
      if (cacheWidth ?? w <= h) {
        memCacheWidth = w.cacheSize(context);
      } else {
        memCacheHeight = h.cacheSize(context);
      }
    }
    if (isAvatar) {
      return Image(
        image: ResizeImage.resizeIfNeeded(
          memCacheWidth,
          memCacheHeight,
          CachedNetworkImageProvider(ImageUtils.thumbnailUrl(src, quality)),
        ),
        width: w,
        height: h,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        filterQuality: FilterQuality.low,
        colorBlendMode: colorBlendMode ?? (reduce ? BlendMode.modulate : null),
        color: color ?? (reduce ? reduceLuxColor : null),
        errorBuilder: (_, _, _) => SizedBox(width: w, height: h),
      );
    }
    return CachedNetworkImage(
      gaplessPlayback: true,
      imageUrl: ImageUtils.thumbnailUrl(src, quality),
      width: w,
      height: h,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fit: fit,
      alignment: alignment,
      fadeOutDuration: fadeOutDuration,
      fadeInDuration: fadeInDuration,
      filterQuality: FilterQuality.low,
      placeholder: (_, _) =>
          getPlaceHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      errorBuilder: (_, _, _) =>
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      colorBlendMode: colorBlendMode ?? (reduce ? BlendMode.modulate : null),
      color: color ?? (reduce ? reduceLuxColor : null),
    );
  }

  Widget _placeholder(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    final double? w = width.isFinite ? width : null;
    final double? h = height.isFinite ? height : null;
    if (isAvatar) {
      return SizedBox(width: w, height: h);
    }
    return Container(
      width: w,
      height: h,
      clipBehavior: isEmote ? Clip.none : Clip.antiAlias,
      decoration: BoxDecoration(
        color: ColorScheme.of(context).onInverseSurface.withValues(alpha: 0.4),
        borderRadius: isEmote ? null : borderRadius,
      ),
      child: Center(
        child: Image.asset(
          Assets.loading,
          width: w,
          height: h,
          cacheWidth: w?.cacheSize(context),
          colorBlendMode: reduce ? BlendMode.modulate : null,
          color: reduce ? reduceLuxColor : null,
        ),
      ),
    );
  }
}
