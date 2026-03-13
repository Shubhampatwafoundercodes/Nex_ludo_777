import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/online/model/online_player_model.dart';
import 'package:ludo_game/ludo_game/online/model/online_room.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';
import 'package:ludo_game/ludo_game/online/service/socket_service.dart';
import 'package:ludo_game/ludo_game/service/audio/audio_service.dart';

// ================================================================
// OnlineGameProvider — Full Socket.IO Flow
//
// COMPLETE GAME FLOW:
//
//  LOBBY FLOW:
//    createRoom() → emit(create_room)
//      ← on(room_created) → room set, wait for players
//
//    joinRoom(code) → emit(join_room)
//      ← on(room_joined) → room set
//      ← on(room_updated) → players list update (broadcast)
//
//    setReady() → emit(set_ready)
//      ← on(room_updated) → isReady flags update
//
//    startGame() [host only] → emit(start_game)
//      ← on(game_started) → full game state, navigate to board
//
//  GAME FLOW:
//    MY TURN:
//      rollDice() → emit(roll_dice)
//        ← on(dice_rolled) → diceValue set, animation start
//        ← on(no_valid_moves) → skip turn auto
//        ← on(turn_changed) → phase = selectingPiece or waitingForDice
//
//      movePiece(piece) → emit(move_piece)
//        ← on(piece_moved) → position update
//        ← on(piece_killed) → kill animation
//        ← on(turn_changed) → next player OR same player (extra turn)
//        ← on(player_won) → rank added
//        ← on(game_over) → game end
//
//  DISCONNECT:
//    ← on(player_disconnected) → show warning
//    ← on(player_reconnected) → resume
//    ← on(player_left) → playerLeave() logic
// ================================================================

class OnlineGameProvider extends ChangeNotifier {
  final _socket = SocketService.instance;
  final _audio  = AudioService.instance;

  // ── Room ──
  OnlineRoom? _room;
  OnlineRoom? get room => _room;

  String? get roomCode => _room?.roomCode;
  List<OnlinePlayer> get players => _room?.players ?? [];
  // ── My player ──
  OnlinePlayer? get myPlayer {
    if (_room == null || _socket.mySocketId == null) return null;

    try {
      return _room!.players
          .firstWhere((p) => p.socketId == _socket.mySocketId);
    } catch (e) {
      return null;
    }
  }

  OnlinePlayer? get currentPlayer {

    if (_room == null) return null;

    if (_room!.players.isEmpty) return null;

    if (_room!.currentPlayerIndex >= _room!.players.length) return null;

    return _room!.players[_room!.currentPlayerIndex];
  }


  bool get isMyTurn {
    if (_room == null) return false;

    final current = _room!.currentPlayer;
    if (current == null) return false;

    return current.socketId == _socket.mySocketId;
  }

  // ── Game State ──
  int _diceValue = 1;
  int get diceValue => _diceValue;

  GamePhase _phase = GamePhase.waitingForDice;
  GamePhase get phase => _phase;

  // ── Winner / Rankings ──
  OnlinePlayer? _winner;
  OnlinePlayer? get winner => _winner;
  final List<OnlinePlayer> _rankings = [];
  List<OnlinePlayer> get rankings => _rankings;

  // ── Moving piece (for animation) ──
  String? movingPieceId;

  // ── UI state ──
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isConnected = false;
  bool get isConnected => _isConnected;
  bool get isGameStarted {
    if (_room == null) return false;
    return _room!.isGameStarted; // OnlineRoom mein ye field honi chahiye
    // Agar OnlineRoom mein nahi hai to:
    // return _phase != GamePhase.waitingForDice || players.isNotEmpty;
  }
  // ── Disconnected players ──
  final Set<String> _disconnectedSocketIds = {};
  bool isPlayerDisconnected(String socketId) =>
      _disconnectedSocketIds.contains(socketId);

  // ================================================================
  // init() — Socket connect + connection listen
  // ================================================================
  void init() {
    _socket.connect();

    _socket.connectionStream.listen((connected) {
      _isConnected = connected;
      notifyListeners();
    });

    _isConnected = _socket.isConnected;
  }

  // ================================================================
  // ── LOBBY ACTIONS ──
  // ================================================================

  // ── Create Room ──
  void createRoom({required String playerName}) {
    _setLoading(true);
    _socket.off(SocketEvents.roomCreated);
    _socket.off(SocketEvents.roomError);

    _socket.on(SocketEvents.roomCreated, (data) {
      _setLoading(false);
      _room = OnlineRoom.fromMap(
          Map<String, dynamic>.from(data), _socket.mySocketId!);
      _setupRoomListeners();
      debugPrint('🏠 Room created: ${_room?.roomCode}');
      notifyListeners();
    });

    _socket.on(SocketEvents.roomError, (data) {
      _setLoading(false);
      _setError(data['message'] ?? 'Room error');
    });

    _socket.emit(SocketEvents.createRoom, {'playerName': playerName});
  }

  // ── Join Room ──
  void joinRoom({required String roomCode, required String playerName}) {
    _setLoading(true);
    _socket.off(SocketEvents.roomJoined);
    _socket.off(SocketEvents.roomError);

    _socket.on(SocketEvents.roomJoined, (data) {
      _setLoading(false);
      _room = OnlineRoom.fromMap(
          Map<String, dynamic>.from(data), _socket.mySocketId!);
      _setupRoomListeners();
      debugPrint('🚪 Room joined: ${_room?.roomCode}');
      notifyListeners();
    });

    _socket.on(SocketEvents.roomError, (data) {
      _setLoading(false);
      _setError(data['message'] ?? 'Join error');
    });

    _socket.emit(SocketEvents.joinRoom, {
      'roomCode': roomCode.toUpperCase(),
      'playerName': playerName,
    });
  }

  // ── Set Ready ──
  void setReady() {
    if (_room == null) return;
    _socket.emit(SocketEvents.setReady, {'roomCode': _room!.roomCode});
  }

  // ── Start Game (host only) ──
  void startGame() {
    if (_room == null) return;
    if (myPlayer?.isHost != true) return;
    if (!_room!.canStart) return;
    _socket.emit(SocketEvents.startGame, {'roomCode': _room!.roomCode});
  }

  // ── Leave Room ──
  void leaveRoom() {
    if (_room == null) return;
    _socket.emit(SocketEvents.leaveRoom, {'roomCode': _room!.roomCode});
    _socket.offGameListeners();
    _room = null;
    _rankings.clear();
    _winner = null;
    _phase  = GamePhase.waitingForDice;
    notifyListeners();
  }

  // ================================================================
  // ── ROOM LISTENERS ──
  // ================================================================
  void _setupRoomListeners() {
    // ── Room updated (player join/leave/ready) ──
    _socket.on(SocketEvents.roomUpdated, (data) {
      _room = OnlineRoom.fromMap(
          Map<String, dynamic>.from(data), _socket.mySocketId!);
      debugPrint('🔄 Room updated: ${_room?.players.length} players');
      notifyListeners();
    });

    // ── Player left ──
    _socket.on(SocketEvents.playerLeft, (data) {
      final socketId = data['socketId'] as String?;
      debugPrint('🚪 Player left: $socketId');
      if (_room != null && socketId != null) {
        _room = _room!.copyWith(
          players: _room!.players
              .where((p) => p.socketId != socketId)
              .toList(),
        );
      }
      notifyListeners();
    });

    // ── Player disconnected (mid-game) ──
    _socket.on(SocketEvents.playerDisconnected, (data) {
      final socketId = data['socketId'] as String?;
      if (socketId != null) _disconnectedSocketIds.add(socketId);
      debugPrint('📴 Disconnected: $socketId');
      notifyListeners();
    });

    // ── Player reconnected ──
    _socket.on(SocketEvents.playerReconnected, (data) {
      final socketId = data['socketId'] as String?;
      if (socketId != null) _disconnectedSocketIds.remove(socketId);
      debugPrint('🔄 Reconnected: $socketId');
      notifyListeners();
    });

    // ── Game started ──
    _socket.on(SocketEvents.gameStarted, (data) {
      _room = OnlineRoom.fromMap(
          Map<String, dynamic>.from(data), _socket.mySocketId!);
      _phase = GamePhase.waitingForDice;
      _rankings.clear();
      _winner = null;
      _audio.playBgMusic();
      debugPrint('🎮 Game started!');
      notifyListeners();
      // Navigation: GameStarted event pe navigate to board
    });

    _setupGameListeners();
  }

  // ================================================================
  // ── GAME LISTENERS ──
  // ================================================================
  void _setupGameListeners() {

    // ── Dice Rolled (server confirm) ──
    _socket.on(SocketEvents.diceRolled, (data) {
      // data: { playerId, diceValue, roomCode }
      _diceValue = data['diceValue'] as int;
      _phase     = GamePhase.diceRolling; // animation start
      debugPrint('🎲 Dice rolled: $_diceValue by ${data['playerId']}');
      _audio.playDiceStart();
      notifyListeners();
    });

    // ── No valid moves (server se auto skip) ──
    _socket.on(SocketEvents.noValidMoves, (data) async {
      debugPrint('📵 No valid moves — server skip');
      await _audio.stopDiceSound();
      _phase = GamePhase.waitingForDice;
      notifyListeners();
    });

    // ── Piece Moved ──
    _socket.on(SocketEvents.pieceMoved, (data) async {
      // data: { pieceId, positions: [int, ...], playerId }
      // Server step-by-step positions bhejta hai
      final pieceId   = data['pieceId'] as String;
      final positions = List<int>.from(data['positions'] as List);

      movingPieceId = pieceId;
      _phase        = GamePhase.movingPiece;
      notifyListeners();

      // _audio.startMovingSound();

      for (final pos in positions) {
        _updatePiecePosition(pieceId, pos);
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 220));
      }

      await _audio.stopMoveSound();
      movingPieceId = null;
      notifyListeners();
    });

    // ── Piece Killed ──
    _socket.on(SocketEvents.pieceKilled, (data) async {
      // data: { pieceId, playerId }
      final pieceId = data['pieceId'] as String;
      debugPrint('💀 Piece killed: $pieceId');
      _audio.play(AudioEvent.pawnKill);

      // Animate piece back home
      await _animateKilledPiece(pieceId);
      notifyListeners();
    });

    // ── Turn Changed ──
    _socket.on(SocketEvents.turnChanged, (data) {
      // data: { currentPlayerIndex, isExtraTurn, roomCode }
      final newIndex   = data['currentPlayerIndex'] as int;
      final isExtraTurn = data['isExtraTurn'] as bool? ?? false;

      if (_room != null) {
        _room = _room!.copyWith(currentPlayerIndex: newIndex);
      }

      _phase = GamePhase.waitingForDice;
      debugPrint('🔄 Turn → index:$newIndex extra:$isExtraTurn');

      if (isExtraTurn) _audio.play(AudioEvent.extraTurn);
      notifyListeners();
    });

    // ── Player Won (intermediate) ──
    _socket.on(SocketEvents.playerWon, (data) {
      // data: { playerId, rank }
      final playerId = data['playerId'] as String;
      final player = _room?.players
          .where((p) => p.id == playerId)
          .cast<OnlinePlayer?>()
          .firstOrNull;

      if (player != null && !_rankings.any((r) => r.id == playerId)) {
        _rankings.add(player);
        _audio.play(AudioEvent.pawnFinished);
        debugPrint('🏆 Rank ${_rankings.length}: ${player.name}');
      }
      notifyListeners();
    });

    // ── Game Over ──
    _socket.on(SocketEvents.gameOver, (data) {
      // data: { rankings: [{playerId, rank}, ...], winnerId }
      final rankingIds = List<Map>.from(data['rankings'] as List);
      _rankings.clear();

      for (final r in rankingIds) {
        final p = _room?.players
            .where((pl) => pl.id == r['playerId'])
            .cast<OnlinePlayer?>()
            .firstOrNull;
        if (p != null && !_rankings.any((rk) => rk.id == p.id)) {
          _rankings.add(p);
        }
      }

      _winner = _rankings.isNotEmpty ? _rankings.first : null;
      _phase  = GamePhase.gameOver;
      _audio.stopBgMusic();
      debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
      notifyListeners();
    });
  }

  // ================================================================
  // ── GAME ACTIONS (My turn only) ──
  // ================================================================

  // ── Roll Dice ──
  void rollDice() {
    if (!isMyTurn) return;
    if (_phase != GamePhase.waitingForDice) return;
    if (_room == null) return;

    _socket.emit(SocketEvents.rollDice, {
      'roomCode': _room!.roomCode,
    });
    debugPrint('📤 Roll dice emitted');
  }

  // ── Move Piece ──
  void movePiece(Piece piece) {
    if (!isMyTurn) return;
    if (_phase != GamePhase.selectingPiece) return;
    if (_room == null) return;

    _socket.emit(SocketEvents.movePiece, {
      'roomCode': _room!.roomCode,
      'pieceId': piece.id,
    });
    debugPrint('📤 Move piece: ${piece.id}');
  }

  // ── onDiceAnimationComplete (local — after dice widget animation) ──
  Future<void> onDiceAnimationComplete() async {
    if (_phase != GamePhase.diceRolling) return;
    await _audio.stopDiceSound();
    // Server ne already turn_changed ya selecting_piece emit kar diya hoga
    // Bas phase update karo
    _phase = GamePhase.selectingPiece;
    notifyListeners();
  }

  // ================================================================
  // ── PIECE POSITION UPDATE (from server data) ──
  // ================================================================
  void _updatePiecePosition(String pieceId, int newPosition) {
    if (_room == null) return;
    final updatedPlayers = _room!.players.map((player) {
      final pieceIdx = player.pieces.indexWhere((p) => p.id == pieceId);
      if (pieceIdx == -1) return player;
      final updatedPieces = [...player.pieces];
      updatedPieces[pieceIdx] = updatedPieces[pieceIdx].copyWith(
        position: newPosition,
        isCompleted: GameHelper.isFinishedPosition(newPosition),
      );
      return player.copyWithOnline(pieces: updatedPieces);
    }).toList();

    _room = _room!.copyWith(players: updatedPlayers);
  }

  // ── Animate killed piece back to home ──
  Future<void> _animateKilledPiece(String pieceId) async {
    if (_room == null) return;

    // Find piece
    Piece? targetPiece;
    int targetPlayerIdx = -1;
    int targetPieceIdx  = -1;

    for (int pi = 0; pi < _room!.players.length; pi++) {
      for (int pci = 0; pci < _room!.players[pi].pieces.length; pci++) {
        if (_room!.players[pi].pieces[pci].id == pieceId) {
          targetPiece      = _room!.players[pi].pieces[pci];
          targetPlayerIdx  = pi;
          targetPieceIdx   = pci;
          break;
        }
      }
      if (targetPiece != null) break;
    }

    if (targetPiece == null) return;

    final area  = GameHelper.homeAreaFromColor(targetPiece.color);
    final reversePath = MovementHelper.getReversePathToStart(
      area: area, currentPos: targetPiece.position,
    );

    movingPieceId = pieceId;
    _updatePieceStateOnline(targetPlayerIdx, targetPieceIdx,
        targetPiece.copyWith(isBeingKilled: true));
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 30));

    for (final pos in reversePath) {
      _updatePieceStateOnline(targetPlayerIdx, targetPieceIdx,
          _room!.players[targetPlayerIdx].pieces[targetPieceIdx].copyWith(
            position: pos, isBeingKilled: true,
          ));
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 55));
    }

    // Send to home
    _updatePieceStateOnline(targetPlayerIdx, targetPieceIdx,
        _room!.players[targetPlayerIdx].pieces[targetPieceIdx].copyWith(
          position: GameHelper.POSITION_HOME, isBeingKilled: false,
        ));
    movingPieceId = null;
    notifyListeners();
  }

  void _updatePieceStateOnline(int pIdx, int pieceIdx, Piece updated) {
    if (_room == null) return;
    final players = [..._room!.players];
    final pieces  = [...players[pIdx].pieces]..[pieceIdx] = updated;
    players[pIdx] = players[pIdx].copyWithOnline(pieces: pieces);
    _room = _room!.copyWith(players: players);
  }

  // ================================================================
  // Helpers
  // ================================================================
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      _errorMessage = null;
      notifyListeners();
    });
  }

  bool canSelectPiece(Piece piece) {
    if (!isMyTurn) return false;
    if (_phase != GamePhase.selectingPiece) return false;
    if (piece.color != currentPlayer?.color) return false;
    return GameHelper.canPieceMove(
      piece: piece,
      diceValue: _diceValue,
      playerColor: piece.color,
    );
  }

  bool canPieceMove(Piece piece) {
    return GameHelper.canPieceMove(
      piece: piece,
      diceValue: _diceValue,
      playerColor: piece.color,
    );
  }

  int? getRankOf(String playerId) {
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].id == playerId) return i + 1;
    }
    return null;
  }
  bool hasPlayerWon(String playerId) {
    return _rankings.any((r) => r.id == playerId);
  }
  bool isPieceAtRisk(Piece piece) {

    if (_room == null) return false;

    for (final player in _room!.players) {

      if (player.id == piece.playerId) continue;

      for (final enemyPiece in player.pieces) {

        if (enemyPiece.position == piece.position) {
          return true;
        }
      }
    }

    return false;
  }OnlinePlayer? getLeadingPlayer() {

    if (_room == null) return null;

    OnlinePlayer? leader;
    int bestScore = -1;

    for (final player in _room!.players) {

      int score = player.pieces
          .where((p) => p.isCompleted)
          .length;

      if (score > bestScore) {
        bestScore = score;
        leader = player;
      }
    }

    return leader;
  }double getGameProgress() {
    if (_room == null) return 0;

    final players = _room!.players;

    int totalPieces = 0;
    int finishedPieces = 0;

    for (final player in players) {
      totalPieces += player.pieces.length;

      finishedPieces += player.pieces
          .where((p) => p.isCompleted)
          .length;
    }

    if (totalPieces == 0) return 0;

    return finishedPieces / totalPieces;
  }List<Piece> getPiecesAtPosition(int position) {

    if (_room == null) return [];

    final pieces = <Piece>[];

    for (final player in _room!.players) {
      for (final piece in player.pieces) {
        if (piece.position == position) {
          pieces.add(piece);
        }
      }
    }

    return pieces;
  }
  @override
  void dispose() {
    _socket.offGameListeners();
    _audio.stopBgMusic();
    super.dispose();
  }
}