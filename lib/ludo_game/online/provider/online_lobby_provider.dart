import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/service/socket_service.dart';
import 'package:ludo_game/ludo_game/repo/create_join_repo.dart';


class OnlineLobbyProvider extends ChangeNotifier {
  final _socket = SocketService.instance;
  final _createJoinRepo = CreateJoinRepo();


  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  String _enteredRoomCode = '';
  String get enteredRoomCode => _enteredRoomCode;

  String? _apiRoomCode;
  String? get apiRoomCode => _apiRoomCode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setRoomCode(String code) {
    _enteredRoomCode = code.toUpperCase();
    notifyListeners();
  }

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // CREATE ROOM
  // STEP 1: API call → room reserve + bet amount deduct
  // STEP 2: success → socket connect
  // STEP 3: socket emit createRoom → OnlineGameProvider → state = inLobby
  // ════════════════════════════════════════════════════════════════
  Future<void> createRoom({
    required String playerId,
    required String playerName,
    required String amount,        // bet amount
    required OnlineGameProvider gameProvider,
  }) async {
    if (playerName.trim().isEmpty) {
      _setError('Please enter your name');
      return;
    }
    if (amount.trim().isEmpty || double.tryParse(amount) == null) {
      _setError('Please enter valid amount');
      return;
    }

    _setLoading(true);

    try {
      final Map<String, dynamic> data = {
        'playerId':   playerId,
        'playerName': playerName.trim(),
        'amount':     amount.trim(),
      };

      final apiResult = await _createJoinRepo.createRoomApi(data);

      if (apiResult == null || !apiResult.success) {
        _setError(apiResult?.message ?? 'Failed to create room');
        _setLoading(false);
        return;
      }

      debugPrint('✅ API: Room created | code: ${apiResult.roomCode}');
      _apiRoomCode = apiResult.roomCode;

      // STEP 2: Socket connect
      if (!_socket.isConnected) {
        _socket.connect();
        final connected = await _waitForConnection(timeout: 5);
        if (!connected) {
          _setError('Could not connect to server. Please try again.');
          _setLoading(false);
          return;
        }
      }

      gameProvider.init();
      gameProvider.createRoom(playerName: playerName.trim());



    } catch (e) {
      debugPrint('❌ createRoom error: $e');
      _setError('Something went wrong. Please try again.');
      _setLoading(false);
    }
  }

  // ════════════════════════════════════════════════════════════════
  // JOIN ROOM
  // STEP 1: API call → room validate + bet amount deduct from joiner
  // STEP 2: success → socket connect
  // STEP 3: socket emit joinRoom → OnlineGameProvider → state = inLobby
  // ════════════════════════════════════════════════════════════════


  Future<void> joinRoom({
    required String playerId,
    required String playerName,
    required String roomCode,
    required OnlineGameProvider gameProvider,
  }) async {
    if (playerName.trim().isEmpty) {
      _setError('Please enter your name');
      return;
    }
    if (roomCode.trim().length != 6) {
      _setError('Enter valid 6-digit room code');
      return;
    }

    _setLoading(true);

    try {
      // STEP 1: API call — join karo, amount auto deduct hoga server pe
      final Map<String, dynamic> data = {
        'playerId':   playerId,
        'playerName': playerName.trim(),
        'roomCode':   roomCode.trim().toUpperCase(),
      };

      final apiResult = await _createJoinRepo.joinRoomApi(data);

      if (apiResult == null || !apiResult.success) {
        _setError(apiResult?.message ?? 'Room not found or full');
        _setLoading(false);
        return;
      }

      debugPrint('✅ API: Room joined | code: ${apiResult.roomCode}');
      _apiRoomCode = apiResult.roomCode;

      // STEP 2: Socket connect
      if (!_socket.isConnected) {
        _socket.connect();
        final connected = await _waitForConnection(timeout: 5);
        if (!connected) {
          _setError('Could not connect to server. Please try again.');
          _setLoading(false);
          return;
        }
      }

      // STEP 3: Socket emit → OnlineGameProvider state = loading → inLobby
      gameProvider.init();
      gameProvider.joinRoom(
        roomCode:   roomCode.trim().toUpperCase(),
        playerName: playerName.trim(),
      );

    } catch (e) {
      debugPrint('❌ joinRoom error: $e');
      _setError('Something went wrong. Please try again.');
      _setLoading(false);
    }
  }

  // ════════════════════════════════════════════════════════════════
  // CALLED FROM SCREEN — jab OnlineGameProvider state change ho
  // ════════════════════════════════════════════════════════════════

  // Screen mein gameProvider.state listen karo:
  //
  // ref.listen<OnlineGameProvider>(gameProviderRef, (_, game) {
  //   if (game.state == OnlineProviderState.inLobby) {
  //     lobbyProvider.onSocketSuccess();   // loading band karo
  //     Navigator.push(...LobbyScreen);
  //   } else if (game.errorMsg != null) {
  //     lobbyProvider.onSocketError(game.errorMsg!);
  //   }
  // });

  void onSocketSuccess() {
    _setLoading(false);
    notifyListeners();
  }

  void onSocketError(String msg) {
    _setError(msg);
    _setLoading(false);
  }

  // ════════════════════════════════════════════════════════════════
  // RESET
  // ════════════════════════════════════════════════════════════════
  void reset() {
    _enteredRoomCode = '';
    _apiRoomCode     = null;
    _errorMsg        = null;
    _isLoading       = false;
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ════════════════════════════════════════════════════════════════

  Future<bool> _waitForConnection({required int timeout}) async {
    int elapsed = 0;
    while (!_socket.isConnected && elapsed < timeout * 10) {
      await Future.delayed(const Duration(milliseconds: 100));
      elapsed++;
    }
    return _socket.isConnected;
  }

  void _setLoading(bool val) {
    _isLoading = val;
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