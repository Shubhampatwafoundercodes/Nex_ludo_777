import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/service/socket_service.dart';
import 'package:nex_ludo_777/ludo_game/repo/create_join_repo.dart';
import 'package:nex_ludo_777/ludo_game/res/utils.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';

import '../../constant/enum/enum.dart';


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
    required VoidCallback onSuccess,
    String? amount,
    String? roomCode,
    String? userId,
  }) async {
    _setLoading(true);

    try {
      String finalRoomCode = '';
      // String userId = '';
          if(userId==null){
            print("userId is comes to null");
            return;
          }
      if (type == 'create') {
        final apiResult = await _createJoinRepo.createRoomApi({
          "bet_amount": amount ?? "0",
        });
        if (!apiResult.isSuccess) {
          _setError(apiResult.message);
           toastMsg(apiResult.message);
          _setLoading(false);
          return;
        }
        print("Join API Data: ${apiResult.data}");
        print("Room Code: ${apiResult.data?['room_code']}");
        finalRoomCode = apiResult.data?['room_code'];

      } else {
        // ── JOIN ──
        final apiResult = await _createJoinRepo.joinRoomApi({
          'room_code': roomCode!.trim(),
        });
        if (!apiResult.isSuccess) {
          _setError(apiResult.message);
          toastMsg(apiResult.message);
          _setLoading(false);
          return;
        }
        print("Join API Data: ${apiResult.data}");
        print("Room Code: ${apiResult.data?['data']?['room_code']}");
        print("Room Code: ${apiResult.data?['room_code']}");
        // finalRoomCode = apiResult.data?['data']?['room_code'] ?? '';
        finalRoomCode = apiResult.data?['room_code'] ?? '';
        // userId = apiResult.data?['userId'].toString() ?? '';
      }


      if (finalRoomCode.isEmpty) {
        print("Invalid room code from server");
        _setError('Invalid room code from server');
        toastMsg("Invalid room code from server");
        _setLoading(false);
        return;
      }

      _apiRoomCode = finalRoomCode;

      if (!_socket.isConnected) {
        _socket.connect();
        final connected = await _waitForConnection(timeout: 5);
        if (!connected) {
          print("Invalid room code from server2");
          toastMsg("Could not connect to server.");
          _setError('Could not connect to server.');
          _setLoading(false);
          return;
        }
      }

      gameProvider.init();

      if (type == 'create') {
        gameProvider.createRoom(roomCode: finalRoomCode, playerId: userId.toString());

      } else {
        gameProvider.joinRoom(roomCode: finalRoomCode, playerId: userId.toString());
        // gameProvider.setState(OnlineProviderState.inLobby);
      }
      gameProvider.setState(OnlineProviderState.inLobby);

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

  // ── Matchmaking Join Process (Provider Architecture) ───────────────
  Future<String?> joinMatchmakingProcess({
    required BuildContext context,
    required int tournamentId,
    required String playerId,
    required OnlineGameProvider gameProvider,
  }) async {
    _setLoading(true);

    try {
      final apiResult = await _createJoinRepo.joinMatchmakingApi({
        'tournament_id': tournamentId,
      });

      debugPrint('📥 Matchmaking API isSuccess: ${apiResult.isSuccess} | data: ${apiResult.data}');

      if (!apiResult.isSuccess || apiResult.data == null) {
        final error = apiResult.message.isNotEmpty ? apiResult.message : 'Failed to join matchmaking';
        if (context.mounted) AppToast.showError(context, error);
        _setLoading(false);
        return null;
      }

      final dataMap = apiResult.data is Map ? apiResult.data as Map : {};
      final innerData = dataMap['data'] is Map ? dataMap['data'] as Map : dataMap;
      final roomCode = (innerData['room_code'] ?? dataMap['room_code'])?.toString();

      if (roomCode == null || roomCode.isEmpty) {
        final error = apiResult.message.isNotEmpty ? apiResult.message : 'Invalid room code from server';
        if (context.mounted) AppToast.showError(context, error);
        _setLoading(false);
        return null;
      }

      debugPrint('🔑 Matchmaking roomCode extracted: $roomCode | Connecting socket...');

      // Connect socket & emit join_room
      if (!_socket.isConnected) {
        _socket.connect();
        await _waitForConnection(timeout: 5);
      }

      gameProvider.init();
      gameProvider.joinRoom(roomCode: roomCode, playerId: playerId);

      _setLoading(false);
      return roomCode;
    } catch (e) {
      debugPrint('❌ joinMatchmakingProcess error: $e');
      _setLoading(false);
      if (context.mounted) AppToast.showError(context, 'Failed to join matchmaking: $e');
      return null;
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