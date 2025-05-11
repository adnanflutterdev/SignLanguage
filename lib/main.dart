import 'package:flutter/material.dart';
import 'package:sign_language/speech_to_signlanguage.dart';

void main() {
  runApp(const STSL());
}

class STSL extends StatelessWidget {
  const STSL({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false, 
      home: SpeechToSignlanguage(),
    );
  }
}