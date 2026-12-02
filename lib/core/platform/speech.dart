import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract class Speech {
  Future<void> speak(String text);
  Future<void> stop();
}

/// On-device text to speech in English (India). Uses en-IN when the phone
/// has it, preferring an installed voice that does not need the network;
/// otherwise the device default.
class FlutterTtsSpeech implements Speech {
  FlutterTtsSpeech([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  static const _language = 'en-IN';

  final FlutterTts _tts;
  Future<void>? _ready;

  Future<void> _configure() async {
    try {
      final available = await _tts.isLanguageAvailable(_language);
      if (available != true && available != 1) return;
      await _tts.setLanguage(_language);
      final voices = await _tts.getVoices;
      final voice = pickOfflineVoice(voices);
      if (voice != null) await _tts.setVoice(voice);
    } on Object catch (e) {
      debugPrint('speech setup failed: $e');
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      await (_ready ??= _configure());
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

/// The first en-IN voice that does not need the network, as the map that
/// `setVoice` takes. Null when there is none.
@visibleForTesting
Map<String, String>? pickOfflineVoice(Object? voices) {
  if (voices is! List) return null;
  for (final v in voices) {
    if (v is! Map) continue;
    final locale = '${v['locale']}'.replaceAll('_', '-').toLowerCase();
    final network = '${v['network_required']}';
    if (locale != 'en-in' || network == '1' || network == 'true') continue;
    return {'name': '${v['name']}', 'locale': '${v['locale']}'};
  }
  return null;
}
