import 'package:flutter/material.dart';
import 'package:my_progress_bar/loaders.dart';
import 'package:sign_language/Data/animations.dart';
import 'package:sign_language/Data/helping_verb.dart';
import 'package:sign_language/dummy_video_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:video_player/video_player.dart';

class SpeechToSignlanguage extends StatefulWidget {
  const SpeechToSignlanguage({super.key});

  @override
  State<SpeechToSignlanguage> createState() => _SpeechToSignlanguageState();
}

class _SpeechToSignlanguageState extends State<SpeechToSignlanguage>
    with TickerProviderStateMixin {
  //
  //
  bool isImage = true;
  int currentIndex = 0;
  String text = 'Hello';
  String currentSign = '';
  bool isPlaying = false;
  bool isListening = false;
  late stt.SpeechToText speech;

  Widget currentContent = Container();

  late Animation<double> _imageAnimation;
  late Animation<double> _videoAnimation;
  late Animation<double> _spaceAnimation;

  late AnimationController _imageController;
  late AnimationController _videoController;
  late AnimationController _spaceController;

  late void Function(AnimationStatus) _statusListener;

  List<String> displaySigns = ['H', 'E', 'L', 'L', 'O'];
  VideoPlayerController _videoPlayerController =
      VideoPlayerController.asset('assets/animations/age.mp4');
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    speech = stt.SpeechToText();

    // Initializing controllers for image animation
    _imageController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _imageAnimation =
        Tween<double>(begin: 1.0, end: 0.6).animate(_imageController);

    // Initializing controllers for video animation
    _videoController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3500));
    _videoAnimation =
        Tween<double>(begin: 1.0, end: 0.8).animate(_videoController);

    // Initializing controllers for space animation
    _spaceController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _spaceAnimation =
        Tween<double>(begin: 1.0, end: 0.0).animate(_spaceController);
  }

  void updateInput() {
    List<String> words = text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '')
        .split(' ');
    text = words.join(" ");
    setState(() {
      
    });
    words.removeWhere((e) => e == '');
    displaySigns = [];

    // Determine what to display (video or images)
    for (String word in words) {
      if (animations.contains(word)) {
        displaySigns.addAll([word, ' ']); // If it's an animation/video
      } else {
        displaySigns.addAll(word
            .toUpperCase()
            .split('')); // If it's a word, split into characters
        displaySigns.add(' ');
      }
    }
    displaySigns.removeLast();
    currentIndex = 0;
    setState(() {});
  }

  void displayContent() {
    final sign = displaySigns[currentIndex];
    if (animations.contains(sign)) {
      isImage = false;
      _videoPlayerController.dispose();
      setState(() {});
      _videoPlayerController =
          VideoPlayerController.asset('assets/animations/$sign.mp4');
      _videoPlayerController.initialize().then((_) {
        setState(() {});
      });
      currentContent = AspectRatio(
          aspectRatio: _videoPlayerController.value.aspectRatio,
          child: VideoPlayer(_videoPlayerController));
      setState(() {});
      _imageController.reset();
      _videoController.reset();
      _spaceController.reset();
      _videoController.forward();
      _videoPlayerController.play();
    } else if (sign == ' ') {
      isImage = true;
      _videoPlayerController.dispose();
      setState(() {});
      currentContent = const SizedBox(height: 200, child: Placeholder());
      _videoController.reset();
      _imageController.reset();
      _spaceController.reset();
      _spaceController.forward();
    } else {
      isImage = true;
      _videoPlayerController.dispose();
      setState(() {});
      currentContent = Image.asset('assets/characters/$sign.jpg');
      setState(() {});
      _videoController.reset();
      _imageController.reset();
      _spaceController.reset();
      _imageController.forward();
    }
  }

  void play() async {
    isPlaying = true;
    displayContent();
    setState(() {});

    _statusListener = (status) {
      if (status == AnimationStatus.completed) {
        if (currentIndex < displaySigns.length - 1) {
          currentIndex++;
          displayContent();
        } else {
          currentIndex = 0;
          isPlaying = false;
          _imageAnimation.removeStatusListener(_statusListener);
          _videoAnimation.removeStatusListener(_statusListener);
          _spaceAnimation.removeStatusListener(_statusListener);
          _imageController.reset();
          _videoController.reset();
          _spaceController.reset();
          setState(() {});
        }
      }
    };

    // Adding listeners.
    _imageAnimation.addStatusListener(_statusListener);
    _videoAnimation.addStatusListener(_statusListener);
    _spaceAnimation.addStatusListener(_statusListener);
  }

  void pause() {
    isPlaying = false;
    _imageController.stop();
    _videoController.stop();
    _spaceController.stop();
    _videoPlayerController.dispose();
    _imageAnimation.removeStatusListener(_statusListener);
    _videoAnimation.removeStatusListener(_statusListener);
    _spaceAnimation.removeStatusListener(_statusListener);
    setState(() {});
  }

  void refresh() {
    _imageController.reset();
    _videoController.reset();
    _spaceController.reset();
    _videoPlayerController.dispose();
    _imageAnimation.removeStatusListener(_statusListener);
    _videoAnimation.removeStatusListener(_statusListener);
    _spaceAnimation.removeStatusListener(_statusListener);
    currentIndex = 0;
    play();
  }

  void listen() async {
    if (!isListening) {
      bool available = await speech.initialize(
        onStatus: (val) => debugPrint('onStatus: $val'),
        onError: (val) => debugPrint('onError: $val'),
      );
      if (available) {
        setState(() {
          isListening = true;
        });
        speech.listen(onResult: (val) {
          text = '';
          setState(() {});
          List input = val.recognizedWords.split(' ');
          input.removeWhere((e) => helpingVerb.contains(e));
          text = input.join(" ");
          currentIndex = 0;
          _imageController.reset();
          updateInput();
          setState(() {});
        });
      }
    }
  }

  @override
  void dispose() {
    _imageController.dispose();
    _videoController.dispose();
    _spaceController.dispose();
    _videoPlayerController.dispose();
    speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 200, 200, 200),
      appBar: AppBar(
        title: const Text(
          'Speech to Sign Language',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueGrey,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  // Text input.
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                            hintText: 'Input here...',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                                onPressed: () {
                                  if (_controller.text.isNotEmpty) {
                                    text = '';
                                    List input = _controller.text.split(' ');
                                    input.removeWhere(
                                        (e) => helpingVerb.contains(e));
                                    text = input.join(" ");
                                    currentIndex = 0;
                                    _controller.clear();
                                    updateInput();
                                    setState(() {});
                                  }
                                },
                                icon: const Icon(Icons.search))),
                      )),
                  const SizedBox(
                    height: 100,
                  ),
                  Text(
                    text,
                    style: const TextStyle(fontSize: 18),
                  ),
                  isListening
                      ? const ExpandingBoxLoader(
                          boxWidth: 10,
                          maxHeight: 45,
                        )
                      : Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: isPlaying
                              ? FadeTransition(
                                  opacity: displaySigns[currentIndex] == ' '
                                      ? _spaceAnimation
                                      : isImage
                                          ? _imageAnimation
                                          : _videoAnimation,
                                  child: currentContent)
                              : displaySigns[currentIndex] == ' '
                                  ? const SizedBox(
                                      height: 200, child: Placeholder())
                                  : animations
                                          .contains(displaySigns[currentIndex])
                                      ? DummyVideoScreen(
                                          videoPlayerController:
                                              VideoPlayerController.asset(
                                                  'assets/animations/${displaySigns[currentIndex]}.mp4'))
                                      : Image.asset(
                                          'assets/characters/${displaySigns[currentIndex].toUpperCase()}.jpg'),
                        ),
                  if (text.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                            onPressed: isPlaying ? pause : play,
                            icon: Icon(
                              isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 35,
                            )),
                        if (currentIndex > 0)
                          IconButton(
                              onPressed: refresh,
                              icon: const Icon(
                                Icons.refresh,
                                size: 35,
                              ))
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),

      // floating action button
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: isListening ? Colors.blue : Colors.white,
              shape: BoxShape.circle,
            ),
            child: isListening
                ? IconButton(
                    onPressed: () {
                      speech.stop();
                      setState(() {
                        isListening = false;
                      });
                    },
                    icon: Icon(
                      Icons.mic_none,
                      size: isListening ? 50 : 30,
                      color: isListening ? Colors.white : Colors.black,
                    ))
                : IconButton(
                    onPressed: listen,
                    icon: Icon(
                      Icons.mic,
                      size: isListening ? 50 : 30,
                    )),
          ),
          if (isListening) const Text('Listening...'),
          if (!isListening) const Text('Tap to speak'),
          const SizedBox(
            height: 10,
          )
        ],
      ),
    );
  }
}
