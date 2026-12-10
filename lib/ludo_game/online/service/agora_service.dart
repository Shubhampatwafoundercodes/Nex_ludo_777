import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/cupertino.dart';
import 'package:permission_handler/permission_handler.dart';



class AgoraManager {
  static const String _appId = "01e281a1e3a64cf9a711315ff54515dc";

  RtcEngine? _engine;
  bool _isInitialized = false;
  bool _isMuted = false;

  Function(int uid)? onUserJoined;
  Function(int uid)? onUserLeft;
  Function(int uid, bool isSpeaking)? onSpeakingUpdate; // NEW
  Function(String error)? onError;                       // NEW

  bool get isMuted => _isMuted;
  bool get isInitialized => _isInitialized;

  Future<void> initAgora() async {
    if (_isInitialized) return;

    try {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        onError?.call('Microphone permission denied');
        return;
      }
    } catch (e) {
      print("⚠️ Microphone permission request skipped or in progress: $e");
    }

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(
      appId: _appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _engine!.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) async {
        print("✅ Agora joined success: ${connection.channelId}");
        try {
          await _engine?.setEnableSpeakerphone(true);
          print("🔊 Speakerphone enabled");
        } catch (e) {
          print("⚠️ Speakerphone error: $e");
        }
      },
      onUserJoined: (connection, remoteUid, elapsed) {
        onUserJoined?.call(remoteUid);
      },
      onUserOffline: (connection, remoteUid, reason) {
        onUserLeft?.call(remoteUid);
      },

      onAudioVolumeIndication: (connection, speakers, speakerNumber, totalVolume) {
        for (final speaker in speakers) {
          final uid = speaker.uid ?? 0;
          final isSpeaking = (speaker.volume ?? 0) > 30;
          onSpeakingUpdate?.call(uid, isSpeaking);
        }
      },
      // ── NEW: error handling ────────────────────────────────────
      onError: (err, msg) {
        onError?.call('Agora error: $err — $msg');
        print("❌ Agora error: $err $msg");
      },
      onLeaveChannel: (connection, stats) {
        _isChannelJoined = false;
        _currentChannelId = null;
        print("🚪 Agora left channel");
      },
    ));

    // ── NEW: speaking detection on karo ───────────────────────────
    // interval: 200ms, smooth: 3 = stable reading
    await _engine!.enableAudioVolumeIndication(
      interval: 200,
      smooth: 3,
      reportVad: true,
    );

    _isInitialized = true;
  }

  bool _isChannelJoined = false;
  String? _currentChannelId;

  bool get isChannelJoined => _isChannelJoined;

  Future<void> joinVoiceChannel(String roomCode, int uid) async {
    if (!_isInitialized) await initAgora();
    if (_engine == null) return;

    // Already in this channel? Do not join again (prevents error -17)
    if (_isChannelJoined && _currentChannelId == roomCode) {
      debugPrint("ℹ️ Agora: Already in channel $roomCode, skipping join");
      return;
    }

    // In a different channel? Leave first
    if (_isChannelJoined) {
      try {
        await _engine!.leaveChannel();
      } catch (e) {
        debugPrint("⚠️ Agora leave channel before re-join error: $e");
      }
      _isChannelJoined = false;
    }

    debugPrint("🎤 Agora: Joining channel $roomCode with UID $uid");

    try {
      await _engine!.joinChannel(
        token: '', // Ensure Agora project is "App ID only" (No token mode)
        channelId: roomCode,
        uid: uid,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
        ),
      );
      _isChannelJoined = true;
      _currentChannelId = roomCode;
    } on AgoraRtcException catch (e) {
      // Error -17: ERR_JOIN_CHANNEL_REJECTED (Already joined or joining)
      if (e.code == -17) {
        debugPrint("ℹ️ Agora joinChannel: Already joined or in progress (-17)");
        _isChannelJoined = true;
        _currentChannelId = roomCode;
      } else {
        rethrow;
      }
    }

    try {
      await _engine?.enableAudio();
      await _engine?.enableLocalAudio(true);
      await _engine?.setEnableSpeakerphone(true);
    } catch (e) {
      debugPrint("⚠️ Agora audio config error: $e");
    }
    
    // Ensure local stream is NOT muted initially
    _isMuted = false;
    try {
      await _engine?.muteLocalAudioStream(false);
    } catch (e) {
      debugPrint("⚠️ Agora muteLocalAudioStream error: $e");
    }
  }

  // ── FIXED: isMuted state track karo ───────────────────────────
  Future<void> toggleMic() async {
    _isMuted = !_isMuted;
    await _engine?.muteLocalAudioStream(_isMuted);
  }

  // ── App background mein jaye toh auto mute ────────────────────
  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
    await _engine?.muteLocalAudioStream(_isMuted);
  }

  Future<void> leave() async {
    _isChannelJoined = false;
    _currentChannelId = null;
    if (_engine != null) {
      try {
        await _engine!.leaveChannel();
        await _engine!.release();
      } catch (e) {
        debugPrint("⚠️ Agora leave/release error: $e");
      }
      _engine = null;
      _isInitialized = false;
      _isMuted = false;
    }
  }
}

class PlayerVoiceInfo {
  final int    uid;
  final String name;
  final Color  color;
  final bool   isMuted;

  const PlayerVoiceInfo({
    required this.uid,
    required this.name,
    required this.color,
    this.isMuted = false,
  });

  PlayerVoiceInfo copyWith({
    String? name,
    Color?  color,
    bool?   isMuted,
  }) => PlayerVoiceInfo(
    uid:     uid,
    name:    name    ?? this.name,
    color:   color   ?? this.color,
    isMuted: isMuted ?? this.isMuted,
  );
}

class VoiceProvider extends ChangeNotifier {
  final AgoraManager _manager = AgoraManager();

  // ── State ──
  bool _isJoined = false;
  bool get isJoined => _isJoined;
  bool get isMuted  => _manager.isMuted;

  int? _mySeat;
  int? get mySeat => _mySeat;

  // uid → PlayerVoiceInfo (uid = seatIndex)
  final Map<int, PlayerVoiceInfo> playersMap = {};

  // uid → speaking
  final Map<int, bool> speakingMap = {};

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  // Seat colors — Ludo colors
  static const List<Color> seatColors = [
    Color(0xFF3B82F6), // 0 = blue
    Color(0xFFEF4444), // 1 = red
    Color(0xFF22C55E), // 2 = green
    Color(0xFFF59E0B), // 3 = yellow
  ];

  VoiceProvider() {
    _manager.onUserJoined = (uid) {

      if (!playersMap.containsKey(uid)) {
        playersMap[uid] = PlayerVoiceInfo(
          uid:   uid,
          name:  'Player ${uid + 1}',
          color: seatColors[uid % 4],
        );
      }
      speakingMap[uid] = false;
      notifyListeners();
    };

    _manager.onUserLeft = (uid) {
      playersMap.remove(uid);
      speakingMap.remove(uid);
      notifyListeners();
    };

    _manager.onSpeakingUpdate = (uid, isSpeaking) {
      if (speakingMap[uid] != isSpeaking) {
        speakingMap[uid] = isSpeaking;
        notifyListeners();
      }
    };

    _manager.onError = (msg) {
      _errorMsg = msg;
      notifyListeners();
    };
  }

  Future<void> init() async {
    await _manager.initAgora();
  }

  // ── Next available seat (0-3) ──
  int? nextAvailableSeat() {
    for (int i = 0; i < 4; i++) {
      if (!playersMap.containsKey(i)) return i;
    }
    return null; // full
  }

  bool get isRoomFull => playersMap.length >= 4;

  // ── JOIN ──
  Future<String?> joinVoice({
    required String roomCode,
    required String playerName,
    int? forceSeat, // Server assigned seatIndex
  }) async {
    // uid unique hona chahiye for each player in channel
    final int seat = forceSeat ?? nextAvailableSeat() ?? (DateTime.now().millisecondsSinceEpoch % 1000000);
    
    debugPrint("🎙️ [VoiceProvider] joinVoice: room=$roomCode, name=$playerName, seat=$seat");

    await _manager.joinVoiceChannel(roomCode, seat);

    _mySeat = seat;
    _isJoined = true;

    // Apna info add karo
    playersMap[seat] = PlayerVoiceInfo(
      uid:   seat,
      name:  playerName,
      color: seatColors[seat % 4],
    );
    speakingMap[seat] = false;

    notifyListeners();
    return null; // null = success
  }

  // ── LEAVE ──
  Future<void> leaveVoice() async {
    if (_mySeat != null) {
      playersMap.remove(_mySeat);
      speakingMap.remove(_mySeat);
    }
    await _manager.leave();
    _isJoined = false;
    _mySeat   = null;
    notifyListeners();
  }

  // ── MUTE ──
  Future<void> toggleMute() async {
    await _manager.toggleMic();
    if (_mySeat != null && playersMap.containsKey(_mySeat)) {
      playersMap[_mySeat!] = playersMap[_mySeat!]!.copyWith(
        isMuted: _manager.isMuted,
      );
    }
    notifyListeners();
  }

  bool isSpeaking(int uid) => speakingMap[uid] ?? false;
  bool isInChannel(int uid) => playersMap.containsKey(uid);

  PlayerVoiceInfo? getPlayer(int uid) => playersMap[uid];

  void onAppBackground() => _manager.setMuted(true);
  void onAppForeground() => _manager.setMuted(false);

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _manager.leave();
    super.dispose();
  }
}