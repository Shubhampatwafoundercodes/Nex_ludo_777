import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;


// ================================================================
// SocketService — Singleton socket connection manager
//
// USAGE:
//   final socket = SocketService.instance;
//   socket.connect();
//   socket.on(SocketEvents.roomUpdated, (data) { ... });
//   socket.emit(SocketEvents.rollDice, {'roomCode': 'AB12CD'});
// ================================================================
class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  IO.Socket? _socket;

  // ✅ Connection state stream — UI subscribe kar sakti hai
  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  String? _mySocketId;
  String? get mySocketId => _mySocketId;

  // ── Server URL — apna URL yahan daalo ──
  // Development: 'http://192.168.x.x:3000'
  // Production:  'https://your-server.com'


  static const String _serverUrl = 'https://root.oxymillion.online';

  // ================================================================
  // connect()
  // ================================================================
  void connect() {
    if (_socket != null && _isConnected) {
      debugPrint('🔌 Already connected: $_mySocketId');
      return;
    }

    _socket = IO.io(
      _serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(5)
          .setReconnectionDelay(2000)
          .build(),
    );

    _setupConnectionListeners();
    _socket!.connect();
    debugPrint('🔌 Connecting to $_serverUrl...');
  }

  void _setupConnectionListeners() {
    _socket!.onConnect((_) {
      _isConnected = true;
      _mySocketId  = _socket!.id;
      _connectionController.add(true);
      debugPrint('✅ Socket connected: $_mySocketId');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _connectionController.add(false);
      debugPrint('❌ Socket disconnected');
    });

    _socket!.onConnectError((err) {
      _isConnected = false;
      _connectionController.add(false);
      debugPrint('❌ Connect error: $err');
    });

    _socket!.onReconnect((_) {
      _isConnected = true;
      _mySocketId  = _socket!.id;
      _connectionController.add(true);
      debugPrint('🔄 Reconnected: $_mySocketId');
    });
  }

  // ================================================================
  // emit() — Server ko event bhejo
  // ================================================================



  // ================================================================
  void emitWithAck(
      String event,
      dynamic data, {
        required Function(dynamic ackData) callback,
        Duration timeout = const Duration(seconds: 8),
        VoidCallback? onTimeout,
      }) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Cannot emitWithAck "$event" — not connected');
      // Not connected pe bhi callback call karo taaki UI stuck na rahe
      callback(null);
      return;
    }

    debugPrint('📤 EMIT_ACK: $event | $data');

    bool ackReceived = false;

    final timer = Timer(timeout, () {
      if (!ackReceived) {
        ackReceived = true;
        debugPrint('⏰ ACK timeout for "$event" — proceeding without ACK');
        onTimeout?.call();
        callback(null);
      }
    });

    _socket!.emitWithAck(event, data, ack: (dynamic ackData) {
      if (ackReceived) return;
      ackReceived = true;
      timer.cancel();
      debugPrint('✅ ACK received for "$event" | $ackData');
      callback(ackData);
    });
  }
  // ================================================================
  // emitWithAckFuture() — Future-based version (async/await ke liye)
  //
  // USAGE:
  //   final ack = await socket.emitWithAckFuture(
  //     SocketEvents.diceRolled,
  //     {'roomCode': 'AB12CD', 'diceValue': 4},
  //   );
  //   if (ack != null) { ... }
  // ================================================================
  Future<dynamic> emitWithAckFuture(
      String event,
      dynamic data, {
        Duration timeout = const Duration(seconds: 8),
      }) {
    final completer = Completer<dynamic>();

    emitWithAck(
      event,
      data,
      callback: (ackData) {
        if (!completer.isCompleted) completer.complete(ackData);
      },
      timeout: timeout,
      onTimeout: () {
        if (!completer.isCompleted) completer.complete(null);
      },
    );

    return completer.future;
  }



  void emit(String event, [dynamic data]) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Cannot emit "$event" — not connected');
      return;
    }
    debugPrint('📤 EMIT: $event | $data');
    _socket!.emit(event, data);
  }

  // ================================================================
  // on() — Server se event suno
  // ================================================================
  void on(String event, Function(dynamic) handler) {
    _socket?.on(event, (data) {
      debugPrint('📥 ON: $event | $data');
      handler(data);
    });
  }

  // ================================================================
  // off() — Event listener
  // ================================================================
  void off(String event) {
    _socket?.off(event);
  }

  // ================================================================
  // offAll() — Sab game listeners
  // ================================================================
  void offGameListeners() {
    final gameEvents = [
      SocketEvents.gameStarted,
      SocketEvents.diceRolled,
      SocketEvents.pieceMoved,
      SocketEvents.pieceKilled,
      SocketEvents.turnChanged,
      SocketEvents.gameOver,
      SocketEvents.playerWon,
      SocketEvents.noValidMoves,
      SocketEvents.roomUpdated,
      SocketEvents.playerLeft,
      SocketEvents.playerDisconnected,
      SocketEvents.playerReconnected,
    ];
    for (final e in gameEvents) {
      _socket?.off(e);
    }
    debugPrint('🧹 Game listeners cleared');
  }

  // ================================================================
  // disconnect()
  // ================================================================
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket      = null;
    _isConnected = false;
    _mySocketId  = null;
    debugPrint('🔌 Socket disposed');
  }

  void dispose() {
    _connectionController.close();
    disconnect();
  }
}