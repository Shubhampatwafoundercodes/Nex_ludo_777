import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraManager {
  static const String appId = "018e61c6636f4fe38b665599c0fa7477";

  RtcEngine? _engine;
  bool _isInitialized = false;

  // 🔥 Ek Set rakhein active users ka pata karne ke liye
  final Set<int> _remoteUsers = {};

  Future<void> initAgora() async {
    if (_isInitialized) return;
    await [Permission.microphone].request();

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint("✅ Voice Connected to Room: ${connection.channelId}");
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          _remoteUsers.add(remoteUid); // Naya player join hua
          debugPrint("👤 Player $remoteUid is talking...");
        },
        onUserOffline: (connection, remoteUid, reason) {
          _remoteUsers.remove(remoteUid); // Player chala gaya
        },
        onError: (err, msg) {
          debugPrint("❌ Agora Error: $err - $msg");
        },
      ),
    );

    _isInitialized = true;
  }

  Future<void> joinVoiceChannel(String roomCode, int userId) async {
    try {
      if (!_isInitialized) await initAgora();

      await _engine!.joinChannel(
        token: '',
        channelId: roomCode,
        uid: userId,
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true, // Mike start
          autoSubscribeAudio: true,     // Dusron ki awaaz suno
        ),
      );

      await _engine!.setEnableSpeakerphone(true);
    } catch (e) {
      debugPrint("❌ Join Error: $e");
    }
  }

  // 🔥 Smart Toggle: Mute/Unmute
  Future<void> toggleMic(bool mute) async {
    await _engine!.muteLocalAudioStream(mute);
  }

  Future<void> leave() async {
    if (_engine != null) {
      await _engine!.leaveChannel();
      _remoteUsers.clear();
      debugPrint("🚪 Voice Channel Left");
    }
  }
}