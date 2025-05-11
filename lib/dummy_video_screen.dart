import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class DummyVideoScreen extends StatefulWidget {
  const DummyVideoScreen({super.key, required this.videoPlayerController});
  final VideoPlayerController videoPlayerController;

  @override
  State<DummyVideoScreen> createState() => _DummyVideoScreenState();
}

class _DummyVideoScreenState extends State<DummyVideoScreen> {
  @override
  void initState() {
    super.initState();
    widget.videoPlayerController.initialize().then((state) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    widget.videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: widget.videoPlayerController.value.aspectRatio,
      child: VideoPlayer(widget.videoPlayerController),
    );
  }
}
