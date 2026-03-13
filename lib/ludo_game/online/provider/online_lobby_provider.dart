import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';

import 'package:ludo_game/ludo_game/online/service/socket_service.dart';

// ================================================================
// OnlineLobbyProvider — Room create/join/lobby UI state
//
// SCREENS:
//   1. OnlineMenuScreen  → Create Room / Join Room buttons
//   2. CreateRoomScreen  → Enter name → createRoom()
//   3. JoinRoomScreen    → Enter code + name → joinRoom()
//   4. LobbyScreen       → Show players, ready up, start
//   5. OnlineBoardScreen → Game board (uses OnlineGameProvider)
// ================================================================
class OnlineLobbyProvider extends ChangeNotifier {
  final _socket = SocketService.instance;

  LobbyState _state = LobbyState.idle;
  LobbyState get state => _state;

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  String _enteredRoomCode = '';
  String get enteredRoomCode => _enteredRoomCode;

  void setRoomCode(String code) {
    _enteredRoomCode = code.toUpperCase();
    notifyListeners();
  }

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }

  // ── Create Room ──
  void createRoom({
    required String playerName,
    required OnlineGameProvider gameProvider,
  }) {
    if (playerName.trim().isEmpty) {
      _setError('Please enter your name');
      return;
    }
    _setState(LobbyState.loading);
    gameProvider.createRoom(playerName: playerName.trim());
  }

  // ── Join Room ──
  void joinRoom({
    required String roomCode,
    required String playerName,
    required OnlineGameProvider gameProvider,
  }) {
    if (playerName.trim().isEmpty) {
      _setError('Please enter your name');
      return;
    }
    if (roomCode.trim().length != 6) {
      _setError('Enter valid 6-digit room code');
      return;
    }
    _setState(LobbyState.loading);
    gameProvider.joinRoom(
      roomCode: roomCode.trim().toUpperCase(),
      playerName: playerName.trim(),
    );
  }

  void onRoomJoined() {
    _setState(LobbyState.inLobby);
  }

  void onError(String msg) {
    _setError(msg);
    _setState(LobbyState.idle);
  }

  void _setState(LobbyState s) {
    _state = s;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      _errorMsg = null;
      notifyListeners();
    });
  }
}

enum LobbyState { idle, loading, inLobby }