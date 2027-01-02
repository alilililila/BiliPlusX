import 'package:PiliPlus/grpc/bilibili/app/archive/v1.pb.dart' show Dimension;
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart'
    as video;

extension DimensionExt on Dimension {
  bool get isVertical => rotate == .ONE ? width > height : height > width;
}

extension StringExt on String {
  video.Dimension? get dimensionFromUri {
    try {
      final params = Uri.parse(this).queryParameters;
      final width = int.parse(params['player_width']!);
      final height = int.parse(params['player_height']!);
      final rotate = params['player_rotate'] == '1';
      return video.Dimension(
        width: rotate ? height : width,
        height: rotate ? width : height,
      );
    } catch (_) {
      return null;
    }
  }

  bool get isVerticalFromUri => dimensionFromUri?.isVertical ?? false;
}
