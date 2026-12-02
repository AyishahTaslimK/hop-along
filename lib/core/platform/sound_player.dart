import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

abstract class SoundPlayer {
  Future<void> playMusic();
  Future<void> stopMusic();
  Future<void> playCheer();
}

class AudioSoundPlayer implements SoundPlayer {
  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _cheer = AudioPlayer();

  @override
  Future<void> playMusic() async {
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.play(AssetSource('sounds/music_loop.wav'));
    } on Object catch (e) {
      debugPrint('music failed: $e');
    }
  }

  @override
  Future<void> stopMusic() async {
    try {
      await _music.stop();
    } on Object catch (e) {
      debugPrint('music stop failed: $e');
    }
  }

  @override
  Future<void> playCheer() async {
    try {
      await _cheer.play(AssetSource('sounds/cheer.wav'));
    } on Object catch (e) {
      debugPrint('cheer failed: $e');
    }
  }
}
