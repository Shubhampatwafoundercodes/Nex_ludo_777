import 'dart:math';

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

  Future<void> proceed({
    required String type,
    required OnlineGameProvider gameProvider,
    required VoidCallback       onSuccess,
    String? amount,
    String? roomCode,
  }) async
  {

    _setLoading(true);

    try {
      String finalRoomCode = '';
      String userId = '';

      if (type == 'create') {
        // ── CREATE ──
        final apiResult = await _createJoinRepo.createRoomApi({
          "bet_amount": amount ?? "0",
        });
        if (!apiResult.isSuccess) { _setError(apiResult.message); return; }
        finalRoomCode = apiResult.data?['room_code'] ?? '';
        userId = apiResult.data?['userId'].toString() ?? '';

      } else {
        // ── JOIN ──
        final apiResult = await _createJoinRepo.joinRoomApi({
          'room_code': roomCode!.trim().toUpperCase(),
        });
        if (!apiResult.isSuccess) { _setError(apiResult.message); return; }
        finalRoomCode = apiResult.data?['room_code'] ?? '';
        userId = apiResult.data?['userId'].toString()?? '';

      }

      if (finalRoomCode.isEmpty) { _setError('Invalid room code from server'); return; }

      _apiRoomCode = finalRoomCode;

      // ── Socket connect ──
      if (!_socket.isConnected) {
        _socket.connect();
        final connected = await _waitForConnection(timeout: 5);
        if (!connected) { _setError('Could not connect to server.'); return; }
      }

      // ── GameProvider init + emit ──
      gameProvider.init();

      if (type == 'create') {
      gameProvider.createRoom(roomCode: finalRoomCode,playerId: userId);
      } else {
        gameProvider.joinRoom(roomCode: finalRoomCode,playerId: userId);
      }
      onSuccess();
      _setLoading(false);


    } catch (e) {
      debugPrint('❌ proceed error: $e');
      _setLoading(false);
      _setError('Something went wrong. Please try again.');
    }
  }

  bool _isCancelLoading = false;
  bool get isCancelLoading => _isCancelLoading;
  Future<void> cancelRoomAPi(dynamic data)async{
      _isCancelLoading=true;
      notifyListeners();
      try{
       _createJoinRepo.cancelRoomApi({}).then((v){
         if(v.isSuccess){




         }else{


           debugPrint(v.message);
         }
         _isCancelLoading=false;
         notifyListeners();

       });



      }catch(e){

        debugPrint("Error During cancelRoomAPi $e");
        _isCancelLoading=false;
        notifyListeners();
      }


  }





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