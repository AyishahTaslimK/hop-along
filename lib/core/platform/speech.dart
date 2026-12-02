import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract class Speech {
  Future<void> speak(String text);
  Future<void> stop();
}

class FlutterTtsSpeech implements Speech {
  final FlutterTts _tts = FlutterTts();

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.speak(text);
    } on Object catch (e) {
      debugPrint('speech failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object catch (e) {
      debugPrint('speech stop failed: $e');
    }
  }
}
