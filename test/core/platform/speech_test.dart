import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hop_along/core/platform/speech.dart';

class _FakeTts extends FlutterTts {
  _FakeTts({this.inAvailable = true, this.voices = const []});

  final bool inAvailable;
  final List<Map<String, String>> voices;
  final calls = <String>[];

  @override
  Future<dynamic> isLanguageAvailable(String language) async =>
      language == 'en-IN' && inAvailable;

  @override
  Future<dynamic> setLanguage(String language) async {
    calls.add('lang $language');
    return 1;
  }

  @override
  Future<dynamic> get getVoices async => voices;

  @override
  Future<dynamic> setVoice(Map<String, String> voice) async {
    calls.add('voice ${voice['name']}');
    return 1;
  }

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    calls.add('speak $text');
    return 1;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'R4: sets en-IN and an offline en-IN voice before the first prompt',
    () async {
      final tts = _FakeTts(
        voices: [
          {'name': 'en-us-x', 'locale': 'en-US'},
          {'name': 'en-in-net', 'locale': 'en-IN', 'network_required': '1'},
          {'name': 'en-in-local', 'locale': 'en_IN', 'network_required': '0'},
        ],
      );
      final speech = FlutterTtsSpeech(tts);
      await speech.speak('Hop');
      await speech.speak('Again');
      expect(tts.calls, [
        'lang en-IN',
        'voice en-in-local',
        'speak Hop',
        'speak Again',
      ]);
    },
  );

  test('R4: falls back to the device default when en-IN is missing', () async {
    final tts = _FakeTts(inAvailable: false);
    final speech = FlutterTtsSpeech(tts);
    await speech.speak('Hop');
    expect(tts.calls, ['speak Hop']);
  });

  test('R4: a failing setup still speaks', () async {
    final tts = _ThrowingTts();
    await FlutterTtsSpeech(tts).speak('Hop');
    expect(tts.calls, ['speak Hop']);
  });
}

class _ThrowingTts extends _FakeTts {
  @override
  Future<dynamic> isLanguageAvailable(String language) async =>
      throw Exception('no engine');
}
