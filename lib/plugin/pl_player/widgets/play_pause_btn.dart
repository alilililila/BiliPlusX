import 'dart:async';

import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

class PlayOrPauseButton extends StatefulWidget {
  final PlPlayerController plPlayerController;
  final double width;
  final double height;

  const PlayOrPauseButton({
    super.key,
    required this.plPlayerController,
    this.width = 42,
    this.height = 34,
  });

  @override
  PlayOrPauseButtonState createState() => PlayOrPauseButtonState();
}

class PlayOrPauseButtonState extends State<PlayOrPauseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  StreamSubscription<bool>? subscription;
  Player? player;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      value: 0,
      duration: const Duration(milliseconds: 200),
    );
    widget.plPlayerController.videoControllerChanged.addListener(_bindPlayer);
    _bindPlayer();
  }

  void _bindPlayer() {
    final next = widget.plPlayerController.videoPlayerController;
    if (next == null || identical(next, player)) return;
    subscription?.cancel();
    player = next;
    controller.value = next.state.playing ? 1 : 0;
    subscription = next.stream.playing.listen((playing) {
      if (playing) {
        controller.forward();
      } else {
        controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    widget.plPlayerController.videoControllerChanged.removeListener(_bindPlayer);
    subscription?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.plPlayerController.onDoubleTapCenter,
        child: Center(
          child: AnimatedIcon(
            semanticLabel: (player?.state.playing ?? false) ? '暂停' : '播放',
            progress: controller,
            icon: AnimatedIcons.play_pause,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }
}
