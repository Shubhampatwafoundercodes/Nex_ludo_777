import 'package:flutter/material.dart';

class PlayerVoiceInfo {
  final int uid;
  final String name;
  final Color color;
  final bool isMuted;

  const PlayerVoiceInfo({
    required this.uid,
    required this.name,
    required this.color,
    this.isMuted = false,
  });

  PlayerVoiceInfo copyWith({
    String? name,
    Color? color,
    bool? isMuted,
  }) =>
      PlayerVoiceInfo(
        uid: uid,
        name: name ?? this.name,
        color: color ?? this.color,
        isMuted: isMuted ?? this.isMuted,
      );
}

class VoiceProvider extends ChangeNotifier {
  bool _isJoined = false;
  bool _isMuted = false;

  bool get isJoined => _isJoined;
  bool get isMuted => _isMuted;

  int? _mySeat;
  int? get mySeat => _mySeat;

  final Map<int, PlayerVoiceInfo> playersMap = {};
  final Map<int, bool> speakingMap = {};

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  static const List<Color> seatColors = [
    Color(0xFF3B82F6),
    Color(0xFFEF4444),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
  ];

  Future<void> init() async {}

  int? nextAvailableSeat() {
    for (int i = 0; i < 4; i++) {
      if (!playersMap.containsKey(i)) return i;
    }
    return null;
  }

  bool get isRoomFull => playersMap.length >= 4;

  Future<String?> joinVoice({
    required String roomCode,
    required String playerName,
    int? forceSeat,
  }) async {
    final int seat = forceSeat ?? nextAvailableSeat() ?? 0;
    _mySeat = seat;
    _isJoined = true;
    playersMap[seat] = PlayerVoiceInfo(
      uid: seat,
      name: playerName,
      color: seatColors[seat % 4],
    );
    speakingMap[seat] = false;
    notifyListeners();
    return null;
  }

  Future<void> leaveVoice() async {
    if (_mySeat != null) {
      playersMap.remove(_mySeat);
      speakingMap.remove(_mySeat);
    }
    _isJoined = false;
    _mySeat = null;
    notifyListeners();
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    if (_mySeat != null && playersMap.containsKey(_mySeat)) {
      playersMap[_mySeat!] = playersMap[_mySeat!]!.copyWith(
        isMuted: _isMuted,
      );
    }
    notifyListeners();
  }

  bool isSpeaking(int uid) => speakingMap[uid] ?? false;
  bool isInChannel(int uid) => playersMap.containsKey(uid);
  PlayerVoiceInfo? getPlayer(int uid) => playersMap[uid];

  void onAppBackground() {}
  void onAppForeground() {}

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }
}
