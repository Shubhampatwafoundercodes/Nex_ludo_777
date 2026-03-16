
import 'package:just_audio/just_audio.dart';

/// 🎵 Audio Event Types
enum AudioEvent {
  pawnMove,
  pawnKill,
  pawnSafe,
  pawnHome,
  pawnFinished,
  diceRoll,
  extraTurn,
  gameWin,
  gameLose,
}

/// 🎵 Singleton AudioService — bina context ke kahin bhi call karo
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();
  factory AudioService() => instance;

  // ---- 5 alag players — overlap nahi hoga ----
  final AudioPlayer _bgPlayer   = AudioPlayer(); // background music loop
  final AudioPlayer _dicePlayer = AudioPlayer(); // sirf dice sound
  final AudioPlayer _movePlayer = AudioPlayer(); // sirf pawn step sound
  final AudioPlayer _sfxPlayer  = AudioPlayer(); // baki sare SFX
  final AudioPlayer _btnPlayer  = AudioPlayer();// button tap sound
  final List<AudioPlayer> _movePlayers =
  List.generate(6, (_) => AudioPlayer());

  int _moveIndex = 0;
  // ---- Settings ----
  bool _bgMusicEnabled = true;
  bool _soundEnabled   = true;

  bool get bgMusicEnabled => _bgMusicEnabled;
  bool get soundEnabled   => _soundEnabled;

  // ---- Asset Paths — tumhare actual paths ----
  static const _bgMusicPath = 'assets/images/audio/ludu_king_music.mp3';
  static const _pawnMovePath = 'assets/images/audio/pawn_move.mp3';
  static const _diceRollPath = 'assets/images/audio/dice_throw.mp3';
  static const _pawnKillPath = 'assets/images/audio/laugh.mp3';
  static const _pawnSafePath = 'assets/images/audio/stop_sound.mp3';
  static const _pawnHomePath = 'assets/images/audio/home_sound.mp3';
  static const _pawnFinishPath = 'assets/images/audio/home_sound.mp3';
  static const _buttonSoundPath = 'assets/images/audio/buttonsound.mp3';
  // ⚠️ Ye files nahi hain — koi bhi existing file se replace karo
  static const String _extraTurnPath  = 'images/audio/extra_turn.mp3';
  static const String _gameWinPath    = 'images/audio/game_win.mp3';
  static const String _gameLosePath   = 'images/audio/game_lose.mp3';

  // ================================================================
  // INIT
  // ================================================================
  Future<void> init() async {
    await _bgPlayer.setAsset(_bgMusicPath);
    await _bgPlayer.setLoopMode(LoopMode.one);
    _bgPlayer.setVolume(0.45);
    await _dicePlayer.setAsset(_diceRollPath);
    await _btnPlayer.setAsset(_buttonSoundPath);

    /// MOVE POOL
    for (var p in _movePlayers) {
      await p.setAsset(_pawnMovePath);
    }
    /// DICE SOUND PRELOAD
    // await _dicePlayer.setReleaseMode(ReleaseMode.stop);
    // await _dicePlayer.setSource(AssetSource(_diceRollPath));

    // await _movePlayer.setReleaseMode(ReleaseMode.stop);
    // await _movePlayer.setSource(AssetSource(_pawnMovePath));

  //   await _movePlayer.setVolume(1.0);
  //
  //   await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
  //   await _sfxPlayer.setVolume(1.0);
  //
  //   for (var player in _movePlayers) {
  //     await player.setReleaseMode(ReleaseMode.stop);
  //     await player.setSource(AssetSource(_pawnMovePath));
  //   }
  //   /// BUTTON SOUND PRELOAD
  //   await _btnPlayer.setReleaseMode(ReleaseMode.stop);
  //   await _btnPlayer.setSource(AssetSource(_buttonSoundPath));
  }

  // ================================================================
  // 🎵 BACKGROUND MUSIC
  // ================================================================


  Future<void> playBgMusic() async {
    if (!_bgMusicEnabled) return;

    if (!_bgPlayer.playing) {
      await _bgPlayer.play();
    }
  }

  Future<void> pauseBgMusic() async {
    await _bgPlayer.pause();
  }

  Future<void> stopBgMusic() async {
    await _bgPlayer.stop();
  }



  Future<void> playDiceStart() async {
    if (!_soundEnabled) return;

    await _dicePlayer.seek(Duration.zero);
    await _dicePlayer.play();
  }


  Future<void> stopDiceSound() async {
    await _dicePlayer.stop();
  }



  // Future<void> playMoveStep({int stepDurationMs = 260}) async {
  //   if (!_soundEnabled) return;
  //   // await _movePlayer.stop();
  //   await _movePlayer.seek(Duration.zero);
  //   await _movePlayer.resume();
  //   // await _movePlayer.play(AssetSource(_pawnMovePath));
  //   // Future.delayed(Duration(milliseconds: stepDurationMs - 40), () async {
  //   //   await _movePlayer.stop();
  //   // });
  // }

  Future<void> playMoveStep() async {

    if (!_soundEnabled) return;

    final player = _movePlayers[_moveIndex];

    // await player.stop();     // important
    await player.seek(Duration.zero);
    await player.play();

    _moveIndex++;

    if (_moveIndex >= _movePlayers.length) {
      _moveIndex = 0;
    }
  }

  Future<void> stopMoveSound() async {
    await _movePlayer.stop();
  }




  Future<void> playButtonSound() async {

    if (!_soundEnabled) return;

    await _btnPlayer.seek(Duration.zero);
    await _btnPlayer.play();
  }

  // ================================================================
  // 🔊 GENERAL SFX — kill / home / finish / extra / win / lose
  // ================================================================

  Future<void> play(AudioEvent event) async {

    if (!_soundEnabled) return;

    final path = _pathFor(event);

    if (path == null) return;

    await _sfxPlayer.setAsset(path);
    await _sfxPlayer.seek(Duration.zero);
    await _sfxPlayer.play();
  }

  String? _pathFor(AudioEvent event) {
    switch (event) {
      case AudioEvent.pawnKill:     return _pawnKillPath;
      case AudioEvent.pawnSafe:     return _pawnSafePath;
      case AudioEvent.pawnHome:     return _pawnHomePath;
      case AudioEvent.pawnFinished: return _pawnFinishPath;
      case AudioEvent.extraTurn:    return _extraTurnPath;
      case AudioEvent.gameWin:      return _gameWinPath;
      case AudioEvent.gameLose:     return _gameLosePath;
      default:                      return null;
    }
  }

  // ================================================================
  // ⚙️ TOGGLE — BG Music aur Sound alag alag
  // ================================================================

  Future<bool> toggleBgMusic() async {

    _bgMusicEnabled = !_bgMusicEnabled;

    if (_bgMusicEnabled) {
      await playBgMusic();
    } else {
      await pauseBgMusic();
    }

    return _bgMusicEnabled;
  }

  /// Sound toggle — dice + move + sfx + btn sab band


  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      await _dicePlayer.stop();
      // await _movePlayer.stop();
      await _sfxPlayer.stop();
      await _btnPlayer.stop();
      for (var p in _movePlayers) {
        await p.stop();
      }
    }
  }

  Future<void> setBgMusic(bool val) async {
    _bgMusicEnabled = val;
    val ? await playBgMusic() : await pauseBgMusic();
  }

  Future<void> setSound(bool val) async {
    _soundEnabled = val;
    if (!val) {
      await _dicePlayer.stop();
      await _movePlayer.stop();
      await _sfxPlayer.stop();
      await _btnPlayer.stop();
    }
  }

  // ================================================================
  // 🧹 DISPOSE
  // ================================================================

  Future<void> dispose() async {
    await _bgPlayer.dispose();
    await _dicePlayer.dispose();
    await _movePlayer.dispose();
    await _sfxPlayer.dispose();
    await _btnPlayer.dispose();
  }
}