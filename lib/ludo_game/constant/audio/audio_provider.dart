import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart' show AudioService;

class AudioProvider extends ChangeNotifier {
  final AudioService _audio = AudioService.instance;

  bool get bgMusicEnabled => _audio.bgMusicEnabled;
  bool get soundEnabled => _audio.soundEnabled;

  Future<void> toggleBgMusic() async {
    // await _audio.toggleBgMusic();
    AudioService.instance.toggleBgMusic(); // async chalne do

    notifyListeners(); // 🔥 UI update
  }

  Future<void> toggleSound() async {
    await _audio.toggleSound();
    notifyListeners(); // 🔥 UI update
  }

  void playButton() {
    _audio.playButtonSound();
  }
}