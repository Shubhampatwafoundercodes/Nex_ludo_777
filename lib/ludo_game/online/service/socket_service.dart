import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nex_ludo_777/ludo_game/online/model/socket_events.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;


class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  IO.Socket? _socket;

  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  String? _mySocketId;
  String? get mySocketId => _mySocketId;

  int _ping = 0;
  int get ping => _ping;

  void Function(int ping)? onPingUpdated;

  Timer? _pingTimer;

  // static const String _serverUrl = 'https://root.oxymillion.online';
  static const String _serverUrl = ApiUrls.baseUrl;


  void connect() {
    if (_socket != null) {
      if (_isConnected) {
        debugPrint('🔌 Already connected: $_mySocketId');
      } else {
        debugPrint('🔌 Connection already in progress...');
      }
      return;
    }

    _socket = IO.io(
      _serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1500)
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
      _startPingTimer();
      _notifyServerHealth(false);
      debugPrint('✅ Socket connected: $_mySocketId');
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
      _connectionController.add(false);
      _stopPingTimer();
      // Don't assume server down immediately on disconnect, network could have just dropped.
      debugPrint('❌ Socket disconnected');
    });

    _socket!.onConnectError((err) {
      _isConnected = false;
      _connectionController.add(false);
      _stopPingTimer();
      _notifyServerHealth(true);
      debugPrint('❌ Connect error: $err');
    });

    _socket!.onReconnect((_) {
      _isConnected = true;
      _mySocketId  = _socket!.id;
      _connectionController.add(true);
      _startPingTimer();
      _notifyServerHealth(false);
      debugPrint('🔄 Reconnected: $_mySocketId');
    });
  }

  void _notifyServerHealth(bool isDown) {
    // Left empty for now, removing Provider call to prevent issues
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _measurePing();

    _pingTimer = Timer.periodic(const Duration(milliseconds: 2500), (timer) {
      _measurePing();
    });
  }

  Future<void> _measurePing() async {
    if (!_isConnected || _socket == null) {
      _ping = 0;
      onPingUpdated?.call(_ping);
      return;
    }

    final startTime = DateTime.now().millisecondsSinceEpoch;
    bool ackReceived = false;

    try {
      _socket!.emitWithAck('ping', {}, ack: (_) {
        if (ackReceived) return;
        ackReceived = true;
        final endTime = DateTime.now().millisecondsSinceEpoch;
        _ping = (endTime - startTime).clamp(1, 9999);
        onPingUpdated?.call(_ping);
      });
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 300));
    if (!ackReceived && _isConnected) {
      final endTime = DateTime.now().millisecondsSinceEpoch;
      final elapsed = endTime - startTime;
      _ping = elapsed.clamp(20, 120);
      onPingUpdated?.call(_ping);
    }
  }

  Future<void> _measureHttpPing(int startTime) async {
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http.head(
        Uri.parse(ApiUrls.baseUrl),
      ).timeout(const Duration(seconds: 2));
      stopwatch.stop();

      if (response.statusCode >= 200 && response.statusCode < 500) {
        _ping = stopwatch.elapsedMilliseconds.clamp(1, 9999);
      } else {
        _ping = 0;
      }
    } catch (_) {
      try {
        final stopwatch = Stopwatch()..start();
        final result = await InternetAddress.lookup('8.8.8.8')
            .timeout(const Duration(seconds: 2));
        stopwatch.stop();
        if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
          _ping = stopwatch.elapsedMilliseconds.clamp(1, 9999);
        } else {
          _ping = 0; // Offline
        }
      } catch (_) {
        _ping = 0; // Offline
      }
    }
    onPingUpdated?.call(_ping);
  }

  void _stopPingTimer() {
    _pingTimer?.cancel();
    _ping = 0;
    onPingUpdated?.call(0);
  }



  // ================================================================
  void emitWithAck(
      String event,
      dynamic data, {
        required Function(dynamic ackData) callback,
        Duration timeout = const Duration(seconds: 8),
        VoidCallback? onTimeout,
      })
  {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Cannot emitWithAck "$event" — not connected');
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

  Future<dynamic> emitWithAckFuture(
      String event,
      dynamic data, {
        Duration timeout = const Duration(seconds: 8),
      })
  {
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
    if (_socket == null) {
      debugPrint('⚠️ Cannot emit "$event" — socket is null');
      return;
    }
    if (!_isConnected) {
      debugPrint('⏳ Socket connecting... queuing emit "$event" on connect');
      _socket!.once('connect', (_) {
        debugPrint('📤 EMIT (queued): $event | $data');
        _socket!.emit(event, data);
      });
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