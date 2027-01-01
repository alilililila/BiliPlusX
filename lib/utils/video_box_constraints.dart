/*
 * This file is part of PiliPlus
 *
 * PiliPlus is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * PiliPlus is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with PiliPlus.  If not, see <https://www.gnu.org/licenses/>.
 */

import 'package:flutter/rendering.dart' show BoxConstraints;

class VideoBoxConstraints extends BoxConstraints {
  const VideoBoxConstraints({
    super.minWidth,
    super.maxWidth,
    super.minHeight,
    super.maxHeight,
    required this.videoHeight,
    required this.minVideoHeight,
  });

  VideoBoxConstraints.tight(
    super.size, {
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.tight();

  const VideoBoxConstraints.tightFor({
    super.width,
    super.height,
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.tightFor();

  const VideoBoxConstraints.tightForFinite({
    super.width,
    super.height,
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.tightForFinite();

  VideoBoxConstraints.loose(
    super.size, {
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.loose();

  const VideoBoxConstraints.expand({
    super.width,
    super.height,
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.expand();

  VideoBoxConstraints.fromViewConstraints(
    super.constraints, {
    required this.videoHeight,
    required this.minVideoHeight,
  }) : super.fromViewConstraints();

  final double videoHeight;
  final double minVideoHeight;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is VideoBoxConstraints &&
        other.videoHeight == videoHeight &&
        other.minVideoHeight == minVideoHeight &&
        other.minWidth == minWidth &&
        other.maxWidth == maxWidth &&
        other.minHeight == minHeight &&
        other.maxHeight == maxHeight;
  }

  @override
  int get hashCode => Object.hash(
    videoHeight,
    minVideoHeight,
    minWidth,
    maxWidth,
    minHeight,
    maxHeight,
  );

  @override
  String toString() {
    return 'VideoBoxConstraints(videoHeight=$videoHeight, minVideoHeight=$minVideoHeight), ${super.toString()}';
  }
}
