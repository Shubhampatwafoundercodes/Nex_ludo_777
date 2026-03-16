
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/constant/board/board_structure.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/online/model/online_room.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';
import 'package:ludo_game/ludo_game/online/service/socket_service.dart';
import 'dart:math';


// ================================================================
// OnlineGameProvider — CLIENT AUTHORITATIVE
//
// RULE: Offline ka exact flow — sirf socket emit add kiya
//
// MY TURN (local player):
//   rollDice()                → local random (offline jaisa) → emit diceRolled
//   onDiceAnimationComplete() → validPieces check → auto/manual
//   movePiece()               → step-by-step locally → emit pieceMoved
//   _handleKillAndEmit()      → KillHelper locally → emit pieceKilled
//   _checkWinnerAndEmit()     → locally check → emit playerWon/gameOver
//   _endTurn()                → locally calculate next → emit turnChanged
//
// OTHER'S TURN (remote players):
//   on(diceRolled)   → diceValue set → animate
//   on(pieceMoved)   → positions apply → animate
//   on(pieceKilled)  → animate kill
//   on(turnChanged)  → currentPlayerIndex update
//   on(playerWon)    → rankings update
//   on(gameOver)     → game end
//
// SERVER = DUMB RELAY only
// ================================================================

// ════════════════════════════════════════════════════════════════
// OnlineProviderState
// ════════════════════════════════════════════════════════════════
enum OnlineProviderState {
  idle,      // kuch nahi ho raha
  loading,   // create/join request gai
  inLobby,   // room mein hain
  playing,   // game chal raha hai
  gameOver,  // game khatam
}
class OnlineGameProvider extends ChangeNotifier {
  final _socket = SocketService.instance;
  final _audio  = AudioService.instance;
  final _random = Random();

  // ════════════════════════════════════════════════════════════════
  // ROOM STATE
  // ════════════════════════════════════════════════════════════════

  OnlineRoom? _room;
  OnlineRoom? get room  => _room;
  String get roomCode   => _room?.roomCode ?? '';

  List<Player> get players    => _room?.players ?? [];
  bool get isGameStarted      => _room?.isGameStarted ?? false;

  Player? get localPlayer =>
      players.where((p) => p.isLocalPlayer).cast<Player?>().firstOrNull;
  bool get isLocalPlayerHost  => localPlayer?.isHost ?? false;

  // ════════════════════════════════════════════════════════════════
  // GAME STATE — offline ke saath 1:1 match
  // ════════════════════════════════════════════════════════════════

  // Offline: _currentPlayerIndex
  int _currentPlayerIndex = 0;

  // Offline: currentPlayer = _players![_currentPlayerIndex]
  Player? get currentPlayer =>
      players.isNotEmpty && _currentPlayerIndex < players.length
          ? players[_currentPlayerIndex]
          : null;

  // Offline: single device tha — online: localPlayer == currentPlayer
  bool get isMyTurn => currentPlayer?.isLocalPlayer ?? false;

  int _diceValue = 1;
  int get diceValue => _diceValue;

  // Offline jaisa: 3 consecutive sixes pe 6 block
  int _consecutiveSixes = 0;
  bool _killThisTurn    = false;

  GamePhase _phase = GamePhase.waitingForDice;
  GamePhase get phase => _phase;

  Player? _winner;
  Player? get winner => _winner;

  final List<Player> _rankings = [];
  List<Player> get rankings => _rankings;

  Player? get loser {
    if (_phase != GamePhase.gameOver) return null;
    return players.cast<Player?>().firstWhere(
          (p) => !_rankings.any((r) => r.id == p!.id),
      orElse: () => players.isNotEmpty ? players.last : null,
    );
  }

  String? movingPieceId;

  static const List<PlayerColor> _boardTurnOrder = [
    PlayerColor.blue,
    PlayerColor.red,
    PlayerColor.green,
    PlayerColor.yellow,
  ];

  // ════════════════════════════════════════════════════════════════
  // PROVIDER / UI STATE
  // ════════════════════════════════════════════════════════════════

  OnlineProviderState _state = OnlineProviderState.idle;
  OnlineProviderState get state => _state;

  bool get isConnected => _socket.isConnected;

  String? _errorMsg;
  String? get errorMsg => _errorMsg;

  final Set<String> _disconnectedSocketIds = {};
  bool isPlayerDisconnected(String socketId) =>
      _disconnectedSocketIds.contains(socketId);

  bool _disposed = false;

  // ════════════════════════════════════════════════════════════════
  // INIT
  // ════════════════════════════════════════════════════════════════

  void init() {
    if (!_socket.isConnected) _socket.connect();
    _socket.connectionStream.listen((_) => notifyListeners());
    _registerListeners();
    debugPrint('🌐 OnlineGameProvider initialized');
  }

  void _registerListeners() {
    // Lobby
    _socket.on(SocketEvents.roomCreated,        _onRoomCreated);
    _socket.on(SocketEvents.roomJoined,         _onRoomJoined);
    _socket.on(SocketEvents.roomUpdated,        _onRoomUpdated);
    _socket.on(SocketEvents.roomError,          _onRoomError);
    _socket.on(SocketEvents.playerLeft,         _onPlayerLeft);
    _socket.on(SocketEvents.playerDisconnected, _onPlayerDisconnected);
    _socket.on(SocketEvents.playerReconnected,  _onPlayerReconnected);
    _socket.on(SocketEvents.gameStarted,        _onGameStarted);

    // Game — remote players ke events
    _socket.on(SocketEvents.diceRolled,   _onRemoteDiceRolled);
    _socket.on(SocketEvents.pieceMoved,   _onRemotePieceMoved);
    _socket.on(SocketEvents.pieceKilled,  _onRemotePieceKilled);
    _socket.on(SocketEvents.turnChanged,  _onRemoteTurnChanged);
    _socket.on(SocketEvents.noValidMoves, _onRemoteNoValidMoves);
    _socket.on(SocketEvents.playerWon,    _onRemotePlayerWon);
    _socket.on(SocketEvents.gameOver,     _onRemoteGameOver);
  }

  // ════════════════════════════════════════════════════════════════
  // LOBBY ACTIONS
  // ════════════════════════════════════════════════════════════════

  void createRoom({required String playerName}) {
    if (playerName.trim().isEmpty) { _setError('Please enter your name'); return; }
    _setState(OnlineProviderState.loading);
    _socket.emit(SocketEvents.createRoom, {SocketPayloadKeys.playerName: playerName.trim()});
  }

  void joinRoom({required String roomCode, required String playerName}) {
    if (playerName.trim().isEmpty) { _setError('Please enter your name'); return; }
    if (roomCode.trim().length != 6) { _setError('Enter valid 6-digit room code'); return; }
    _setState(OnlineProviderState.loading);
    _socket.emit(SocketEvents.joinRoom, {
      SocketPayloadKeys.roomCode:   roomCode.trim().toUpperCase(),
      SocketPayloadKeys.playerName: playerName.trim(),
    });
  }

  void setReady() {
    if (_room == null) return;
    _socket.emit(SocketEvents.setReady, {'roomCode': roomCode});
  }

  void startGame() {
    if (_room == null) return;
    if (!isLocalPlayerHost) { _setError('Only host can start'); return; }
    if (!(_room!.canStart))  { _setError('All players must be ready'); return; }
    _socket.emit(SocketEvents.startGame, {'roomCode': roomCode});
  }

  void leaveRoom() {
    if (_room == null) return;
    _socket.emit(SocketEvents.leaveRoom, {'roomCode': roomCode});
    _clearState();
  }

  // ════════════════════════════════════════════════════════════════
  // GAME ACTIONS — MY TURN ONLY
  // Offline ka EXACT code + socket emit
  // ════════════════════════════════════════════════════════════════

  // ── ROLL DICE — offline exact copy ──
  void rollDice() {
    if (!isGameStarted) return;
    if (_phase != GamePhase.waitingForDice) return;
    if (!isMyTurn) return;

    // Offline jaisa: consecutive sixes logic
    if (_consecutiveSixes >= 2) {
      _diceValue = _random.nextInt(5) + 1; // 1-5 (6 blocked)
      debugPrint('🎲 6 blocked: $_diceValue');
    } else {
      _diceValue = _random.nextInt(6) + 1; // 1-6
    }

    if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
      _consecutiveSixes++;
    } else {
      _consecutiveSixes = 0;
    }

    _audio.playDiceStart();
    _phase = GamePhase.diceRolling;
    debugPrint('🎲 [MY TURN] Rolled: $_diceValue');

    // Doosre players ko result bhejo
    _socket.emit(SocketEvents.diceRolled, {
      SocketPayloadKeys.roomCode:  roomCode,
      SocketPayloadKeys.playerId:  localPlayer?.id,
      SocketPayloadKeys.diceValue: _diceValue,
    });

    notifyListeners();
  }

  // ── DICE ANIMATION COMPLETE — offline exact copy ──
  Future<void> onDiceAnimationComplete() async {
    if (_phase != GamePhase.diceRolling) return;
    await _audio.stopDiceSound();

    if (!isMyTurn) {
      // Remote player ki animation complete — waitingForDice nahi karo
      // turnChanged aayega wahan se handle hoga
      _phase = GamePhase.selectingPiece;
      notifyListeners();
      return;
    }

    // MY TURN — offline jaisa
    final validPieces = _getValidPieces();

    if (!_hasAnyValidMove()) {
      await Future.delayed(const Duration(milliseconds: 600));
      debugPrint('📵 No valid moves → skip');

      _socket.emit(SocketEvents.noValidMoves, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId : localPlayer?.id,
      });
      _endTurn();
      return;
    }

    if (validPieces.length == 1) {
      debugPrint('🤖 Auto move: ${validPieces.first.id}');
      _phase = GamePhase.selectingPiece;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
      await movePiece(validPieces.first);
      return;
    }

    _phase = GamePhase.selectingPiece;
    notifyListeners();
  }

  // ── MOVE PIECE — offline exact copy + emit ──
  Future<void> movePiece(Piece piece) async {
    if (_phase != GamePhase.selectingPiece) return;
    if (currentPlayer == null) return;
    if (!_canPieceMove(piece)) return;
    if (!isMyTurn) return;

    _killThisTurn = false;
    movingPieceId = piece.id;
    _phase        = GamePhase.movingPiece;
    notifyListeners();

    final area   = GameHelper.homeAreaFromColor(piece.color);
    final fromPos = piece.position;

    debugPrint('🎲 Dice: $_diceValue | 🚀 Move: ${piece.id} from $fromPos');

    // ── CASE 1: HOME → START (offline exact copy) ──
    if (piece.isHome) {
      final startPos = BoardStructure.getStartingPosition(area)!;
      debugPrint('🏠 Home → Start: $startPos');

      await _animateHomeToStart(piece, startPos, _currentPlayerIndex);
      await _audio.play(AudioEvent.pawnSafe);
      await Future.delayed(const Duration(milliseconds: 200));
      movingPieceId = null;

      _socket.emit(SocketEvents.pieceMoved, {
        SocketPayloadKeys.roomCode:      roomCode,
        SocketPayloadKeys.pieceId:       piece.id,
        SocketPayloadKeys.positions:     [startPos],
        SocketPayloadKeys.isHomeToStart: true,
        SocketPayloadKeys.playerId:      localPlayer?.id,
        SocketPayloadKeys.isExtraTurn:   true
      });

      _phase = GamePhase.waitingForDice;
      notifyListeners();
      _emitTurnChanged(isExtraTurn: true);
      return;
    }

    // ── CASE 2: NORMAL MOVE — step by step (offline exact copy) ──
    const int stepDelay = 260;
    int currentPos = piece.position;
    final List<int> collectedPositions = [];

    for (int i = 0; i < _diceValue; i++) {
      final nextPos = MovementHelper.calculateNextPosition(
        area:       area,
        currentPos: currentPos,
        dice:       1,
      );
      if (nextPos == currentPos) {
        debugPrint('⛔ Overshoot at step ${i + 1}');
        break;
      }
      currentPos = nextPos;
      collectedPositions.add(currentPos);

      _audio.playMoveStep();
      _updatePiece(piece, currentPos, _currentPlayerIndex);
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: stepDelay));
    }

    debugPrint('🏁 Final: $currentPos');

    if (BoardStructure.isSafeCell(currentPos)) {
      _audio.play(AudioEvent.pawnSafe);
    }

    // Emit movement to others
    _socket.emit(SocketEvents.pieceMoved, {
      SocketPayloadKeys.roomCode:      roomCode,
      SocketPayloadKeys.pieceId:       piece.id,
      SocketPayloadKeys.positions:   collectedPositions,
      SocketPayloadKeys.isHomeToStart: true,
      SocketPayloadKeys.playerId:      localPlayer?.id,
    });

    // ── FINISH CHECK (offline exact copy) ──
    if (GameHelper.isFinishedPosition(currentPos)) {
      debugPrint('🎉 Piece finished!');
      _audio.play(AudioEvent.pawnFinished);
      _completePiece(piece, _currentPlayerIndex);
      movingPieceId = null;
      notifyListeners();

      _checkWinnerAndEmit();
      if (_phase == GamePhase.gameOver) return;

      if (currentPlayer != null && currentPlayer!.hasWon) {
        _endTurn();
        return;
      }

      // Piece finish → extra turn (offline jaisa)
      _phase = GamePhase.waitingForDice;
      notifyListeners();
      _emitTurnChanged(isExtraTurn: true);
      return;
    }

    // ── KILL CHECK (offline exact copy + emit) ──
    _killThisTurn = await _handleKillAndEmit(currentPos);
    movingPieceId = null;

    // ── TURN DECISION (offline exact copy) ──
    if (_diceValue == GameHelper.DICE_VALUE_TO_START || _killThisTurn) {
      debugPrint('🔁 Extra turn!');
      _phase = GamePhase.waitingForDice;
      notifyListeners();
      _emitTurnChanged(isExtraTurn: true);
    } else {
      debugPrint('🔄 End turn');
      _endTurn();
    }

    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PRIVATE GAME LOGIC — offline ka EXACT copy
  // ════════════════════════════════════════════════════════════════

  List<Piece> _getValidPieces() {
    if (currentPlayer == null) return [];
    return currentPlayer!.pieces.where(_canPieceMove).toList();
  }

  bool _hasAnyValidMove() =>
      currentPlayer?.pieces.any(_canPieceMove) ?? false;

  // Offline: _canPieceMove exact copy
  bool _canPieceMove(Piece piece) {
    if (!piece.canMove) return false;
    if (piece.isHome) return _diceValue == GameHelper.DICE_VALUE_TO_START;
    final area    = GameHelper.homeAreaFromColor(piece.color);
    final nextPos = MovementHelper.calculateNextPosition(
      area:       area,
      currentPos: piece.position,
      dice:       _diceValue,
    );
    return nextPos != piece.position;
  }

  // Offline: _handleKill exact copy + emit
  Future<bool> _handleKillAndEmit(int position) async {
    if (currentPlayer == null) return false;

    final pieceToKill = KillHelper.getPieceToKill(
      position:      position,
      currentPlayer: currentPlayer!,
      allPlayers:    players,
    );
    if (pieceToKill == null) return false;

    final playerIndex = GameHelper.findPlayerIndexByPiece(
      piece:   pieceToKill,
      players: players,
    );
    if (playerIndex == null) return false;

    _audio.play(AudioEvent.pawnKill);

    _socket.emit(SocketEvents.pieceKilled, {
      SocketPayloadKeys.roomCode: roomCode,
      SocketPayloadKeys.pieceId:  pieceToKill.id,
      SocketPayloadKeys.playerId: localPlayer?.id,
    });

    await _animateKillAndSendHome(pieceToKill, playerIndex);
    debugPrint('💀 Kill → extra turn');
    return true;
  }

  // Offline: _animateKillAndSendHome exact copy
  Future<void> _animateKillAndSendHome(Piece piece, int playerIndex) async {
    final player     = players[playerIndex];
    final pieceIndex = GameHelper.findPieceIndex(piece: piece, player: player);
    if (pieceIndex == null) return;

    final area      = GameHelper.homeAreaFromColor(piece.color);
    final reversePath = MovementHelper.getReversePathToStart(
      area:   area,
      currentPos: piece.position,
    );

    if (reversePath.isEmpty) {
      _sendPieceHome(playerIndex, pieceIndex);
      return;
    }

    movingPieceId = piece.id;
    _updatePieceState(playerIndex, pieceIndex,
        piece.copyWith(isBeingKilled: true));
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 30));

    for (final pos in reversePath) {
      _updatePieceState(
        playerIndex,
        pieceIndex,
        players[playerIndex].pieces[pieceIndex].copyWith(
          position:      pos,
          isBeingKilled: true,
        ),
      );
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 60));
    }

    _sendPieceHome(playerIndex, pieceIndex);
    movingPieceId = null;
  }

  void _sendPieceHome(int playerIndex, int pieceIndex) {
    _updatePieceState(
      playerIndex,
      pieceIndex,
      players[playerIndex].pieces[pieceIndex].copyWith(
        position:      GameHelper.POSITION_HOME,
        isBeingKilled: false,
      ),
    );
    notifyListeners();
  }

  // Offline: _completePiece exact copy
  void _completePiece(Piece piece, int playerIdx) {
    final pieceIndex =
    GameHelper.findPieceIndex(piece: piece, player: players[playerIdx]);
    if (pieceIndex == null) return;
    final pieces     = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(
      position:    GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
    _checkWinnerAndEmit();
  }

  // Offline: _endTurn exact copy + emit
  void _endTurn() {
    _diceValue        = 0;
    _consecutiveSixes = 0;
    _killThisTurn     = false;

    if (players.isEmpty) return;

    final currentColor  = currentPlayer!.color;
    int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);
    int safety           = 0;

    while (true) {
      nextIndexInBoard = (nextIndexInBoard + 1) % _boardTurnOrder.length;
      final nextColor  = _boardTurnOrder[nextIndexInBoard];

      final nextPlayer = players.cast<Player?>()
          .firstWhere((p) => p?.color == nextColor, orElse: () => null);

      if (nextPlayer != null) {
        // Offline jaisa: won ya left skip karo
        if (!nextPlayer.hasWon && !nextPlayer.hasLeft) {
          _currentPlayerIndex = players.indexOf(nextPlayer);
          break;
        }
      }
      safety++;
      if (safety > 4) break;
    }

    _phase = GamePhase.waitingForDice;
    debugPrint('🔄 Turn → ${currentPlayer?.name} | My turn: $isMyTurn');
    notifyListeners();

    _emitTurnChanged(isExtraTurn: false);
  }

  // Offline: _checkWinner exact copy + emit
  void _checkWinnerAndEmit() {
    if (_room == null) return;

    final activePlayers =
    players.where((p) => !p.hasWon && !p.hasLeft).toList();

    // Current player ne saari pieces finish ki
    if (currentPlayer != null &&
        currentPlayer!.hasWon &&
        !_rankings.any((r) => r.id == currentPlayer!.id)) {
      _rankings.add(currentPlayer!);
      debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');

      _socket.emit(SocketEvents.playerWon, {
        'roomCode': roomCode,
        'playerId': currentPlayer!.id,
        'rank':     _rankings.length,
      });
    }

    // Sirf 1 active player bacha → auto rank (offline jaisa)
    if (activePlayers.length == 1) {
      final lastRemaining = activePlayers.first;
      if (!_rankings.any((r) => r.id == lastRemaining.id)) {
        _rankings.add(lastRemaining);
        debugPrint('🏆 Auto rank: ${lastRemaining.name}');
      }
      _winner = _rankings.first;
      _phase  = GamePhase.gameOver;
      _audio.stopBgMusic();

      _socket.emit(SocketEvents.gameOver, {
        'roomCode': roomCode,
        'rankings': _rankings
            .asMap()
            .entries
            .map((e) => {'playerId': e.value.id, 'rank': e.key + 1})
            .toList(),
        'winnerId': _winner?.id,
      });

      debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
      _setState(OnlineProviderState.gameOver);
      return;
    }

    // 0 active players (offline jaisa)
    if (activePlayers.isEmpty) {
      if (_winner == null && _rankings.isNotEmpty) _winner = _rankings.first;
      _phase = GamePhase.gameOver;
      _audio.stopBgMusic();

      _socket.emit(SocketEvents.gameOver, {
        'roomCode': roomCode,
        'rankings': _rankings
            .asMap()
            .entries
            .map((e) => {'playerId': e.value.id, 'rank': e.key + 1})
            .toList(),
        'winnerId': _winner?.id,
      });

      _setState(OnlineProviderState.gameOver);
    }
  }

  void _emitTurnChanged({required bool isExtraTurn}) {
    _socket.emit(SocketEvents.turnChanged, {
      'roomCode':           roomCode,
      'currentPlayerIndex': _currentPlayerIndex,
      'isExtraTurn':        isExtraTurn,
      'playerId':           localPlayer?.id,
    });
  }

  // ════════════════════════════════════════════════════════════════
  // SOCKET EVENT HANDLERS — Remote players ke events
  // ════════════════════════════════════════════════════════════════

  void _onRoomCreated(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    _room = OnlineRoom.fromMap(map, _socket.mySocketId ?? '');
    _setState(OnlineProviderState.inLobby);
  }

  void _onRoomJoined(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    _room = OnlineRoom.fromMap(map, _socket.mySocketId ?? '');
    _setState(OnlineProviderState.inLobby);
  }

  void _onRoomUpdated(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    _room = OnlineRoom.fromMap(map, _socket.mySocketId ?? '');
    notifyListeners();
  }

  void _onRoomError(dynamic data) {
    final map = _toMap(data);
    _setError(map?['message'] as String? ?? 'Room error');
    _setState(OnlineProviderState.idle);
  }

  void _onGameStarted(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    _room               = OnlineRoom.fromMap(map, _socket.mySocketId ?? '');
    _currentPlayerIndex = map['currentPlayerIndex'] as int? ?? 0;
    _diceValue          = 1;
    _consecutiveSixes   = 0;
    _killThisTurn       = false;
    _rankings.clear();
    _winner             = null;
    _phase              = GamePhase.waitingForDice;
    _disconnectedSocketIds.clear();
    _audio.playBgMusic();
    _setState(OnlineProviderState.playing);
    debugPrint('🎮 Game started! My turn: $isMyTurn | ${currentPlayer?.name}');
    // TODO: Navigate to GameBoard screen
  }

  // ── Remote dice rolled — sirf doosre players ka ──
  void _onRemoteDiceRolled(dynamic data) {
    if (isMyTurn) return; // mera apna rollDice() mein set hai
    final map = _toMap(data); if (map == null) return;
    _diceValue = map['diceValue'] as int? ?? 1;
    _phase     = GamePhase.diceRolling;
    _audio.playDiceStart();
    debugPrint('🎲 [REMOTE] Dice: $_diceValue');
    notifyListeners();
  }

  // ── Remote piece moved ──
  Future<void> _onRemotePieceMoved(dynamic data) async {
    if (isMyTurn) return; // mera apna already animate hua
    final map = _toMap(data); if (map == null) return;

    final pieceId       = map['pieceId']       as String? ?? '';
    final positions     = List<int>.from(map['positions'] as List? ?? []);
    final isHomeToStart = map['isHomeToStart'] as bool? ?? false;

    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    movingPieceId = pieceId;
    _phase        = GamePhase.movingPiece;
    notifyListeners();

    if (isHomeToStart) {
      if (positions.isNotEmpty) {
        _updatePiece(piece, positions.first, playerIdx);
        notifyListeners();
      }
      await _audio.play(AudioEvent.pawnSafe);
      await Future.delayed(const Duration(milliseconds: 200));
    } else {
      // Step by step — offline jaisa 260ms
      for (final pos in positions) {
        _updatePiece(piece, pos, playerIdx);
        _audio.playMoveStep();
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 260));
      }
      if (positions.isNotEmpty) {
        final last = positions.last;
        if (BoardStructure.isSafeCell(last)) _audio.play(AudioEvent.pawnSafe);
        if (GameHelper.isFinishedPosition(last)) {
          _markPieceCompleted(pieceId, playerIdx);
          _audio.play(AudioEvent.pawnFinished);
        }
      }
    }

    movingPieceId = null;
    notifyListeners();
  }

  // ── Remote piece killed ──
  Future<void> _onRemotePieceKilled(dynamic data) async {
    if (isMyTurn) return; // mera kill already locally animate hua
    final map = _toMap(data); if (map == null) return;

    final pieceId   = map['pieceId'] as String? ?? '';
    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    _audio.play(AudioEvent.pawnKill);
    await _animateKillAndSendHome(piece, playerIdx);
    notifyListeners();
  }

  // ── Turn changed — HAMESHA SUNO (mera bhi, doosre ka bhi) ──
  void _onRemoteTurnChanged(dynamic data) {
    final map        = _toMap(data); if (map == null) return;
    final newIndex   = map['currentPlayerIndex'] as int?  ?? 0;
    final isExtraTurn = map['isExtraTurn']        as bool? ?? false;

    _currentPlayerIndex = newIndex;
    _phase              = GamePhase.waitingForDice;
    if (isExtraTurn) _audio.play(AudioEvent.extraTurn);

    debugPrint('🔄 Turn → ${currentPlayer?.name} | My turn: $isMyTurn');
    notifyListeners();
  }

  // ── Remote no valid moves ──
  void _onRemoteNoValidMoves(dynamic data) {
    if (isMyTurn) return;
    debugPrint('📵 [REMOTE] No valid moves');
    notifyListeners();
    // turnChanged aayega → wahan phase reset hoga
  }

  // ── Remote player won ──
  void _onRemotePlayerWon(dynamic data) {
    final map      = _toMap(data); if (map == null) return;
    final playerId = map['playerId'] as String? ?? '';
    final player   = players.cast<Player?>()
        .firstWhere((p) => p?.id == playerId, orElse: () => null);
    if (player != null && !_rankings.any((r) => r.id == playerId)) {
      _rankings.add(player);
      _audio.play(AudioEvent.pawnFinished);
      debugPrint('🏆 [REMOTE] Rank ${_rankings.length}: ${player.name}');
    }
    notifyListeners();
  }

  // ── Remote game over ──
  void _onRemoteGameOver(dynamic data) {
    final map         = _toMap(data); if (map == null) return;
    final rankingData = List<Map>.from(map['rankings'] as List? ?? []);

    _rankings.clear();
    for (final r in rankingData) {
      final p = players.cast<Player?>()
          .firstWhere((pl) => pl?.id == r['playerId'], orElse: () => null);
      if (p != null && !_rankings.any((rk) => rk.id == p.id)) {
        _rankings.add(p);
      }
    }

    _winner = _rankings.isNotEmpty ? _rankings.first : null;
    _phase  = GamePhase.gameOver;
    _audio.stopBgMusic();
    _setState(OnlineProviderState.gameOver);
    debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
  }

  void _onPlayerLeft(dynamic data) {
    final map      = _toMap(data); if (map == null) return;
    final socketId = map['socketId'] as String? ?? '';

    if (isGameStarted) {
      _markPlayerEliminated(socketId);
    } else {
      _onRoomUpdated(data);
    }
  }

  void _onPlayerDisconnected(dynamic data) {
    final map      = _toMap(data); if (map == null) return;
    final socketId = map['socketId'] as String? ?? '';
    _disconnectedSocketIds.add(socketId);
    _updatePlayerConnection(socketId, false);
  }

  void _onPlayerReconnected(dynamic data) {
    final map      = _toMap(data); if (map == null) return;
    final socketId = map['socketId'] as String? ?? '';
    _disconnectedSocketIds.remove(socketId);
    _updatePlayerConnection(socketId, true);
  }

  // ════════════════════════════════════════════════════════════════
  // PLAYER LEAVE — offline playerLeave() ka online version
  // ════════════════════════════════════════════════════════════════

  void playerLeave() {
    if (_room == null) return;
    _socket.emit(SocketEvents.leaveRoom, {'roomCode': roomCode});
    _markPlayerEliminated(_socket.mySocketId ?? '');
  }

  void _markPlayerEliminated(String socketId) {
    if (_room == null) return;
    final updatedPlayers = players.map((p) {
      if (p.socketId != socketId) return p;
      return p.copyWith(eliminated: true);
    }).toList();
    _room = _room!.copyWith(players: updatedPlayers);

    // Agar eliminated player current player tha → end turn (offline jaisa)
    if (currentPlayer?.socketId == socketId &&
        isMyTurn &&
        _phase != GamePhase.gameOver) {
      _endTurn();
    }
    _checkWinnerAndEmit();
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // PUBLIC UI HELPERS — offline jaisi same API
  // ════════════════════════════════════════════════════════════════

  bool canSelectPiece(Piece piece) {
    if (!isMyTurn) return false;
    if (_phase != GamePhase.selectingPiece) return false;
    if (piece.color != currentPlayer?.color) return false;
    return _canPieceMove(piece);
  }

  bool canPieceMove(Piece piece) => _canPieceMove(piece);

  // Offline: getRankOf(color) — online: ID se
  int? getRankOf(String playerId) {
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].id == playerId) return i + 1;
    }
    return null;
  }

  int? getRankOfColor(PlayerColor color) {
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].color == color) return i + 1;
    }
    return null;
  }

  bool hasPlayerWon(String playerId) =>
      _rankings.any((r) => r.id == playerId);

  double getGameProgress() =>
      GameHelper.calculateGameProgress(players);

  List<Player> getPlayerRankings() =>
      GameHelper.getPlayerRankings(players);

  Player? getLeadingPlayer() =>
      ScoreHelper.getLeadingPlayer(players);

  List<Piece> getPiecesAtPosition(int position) =>
      GameHelper.getPiecesAtPosition(position: position, players: players);

  bool isPieceAtRisk(Piece piece) {
    if (currentPlayer == null) return false;
    return KillHelper.isPieceAtRisk(
      piece:         piece,
      currentPlayer: currentPlayer!,
      allPlayers:    players,
    );
  }

  void clearError() {
    _errorMsg = null;
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // STATE HELPERS — offline _players[idx] → online players[idx]
  // ════════════════════════════════════════════════════════════════

  // Offline: _updatePiece(piece, newPos)
  void _updatePiece(Piece piece, int newPos, int playerIdx) {
    final pieceIndex =
    GameHelper.findPieceIndex(piece: piece, player: players[playerIdx]);
    if (pieceIndex == null) return;
    final pieces     = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(position: newPos, isCompleted: false);
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
  }

  // Offline: _animateHomeToStart(piece, startPos)
  Future<void> _animateHomeToStart(
      Piece piece, int startPos, int playerIdx) async {
    final pieceIndex =
    GameHelper.findPieceIndex(piece: piece, player: players[playerIdx]);
    if (pieceIndex == null) return;
    _updatePieceState(
      playerIdx,
      pieceIndex,
      piece.copyWith(position: startPos, isBeingKilled: false),
    );
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 200));
  }

  // Offline: _updatePieceState(pIdx, pieceIdx, updated)
  void _updatePieceState(int pIdx, int pieceIdx, Piece updated) {
    final pieces         = [...players[pIdx].pieces];
    pieces[pieceIdx]     = updated;
    _setPlayer(pIdx, players[pIdx].copyWith(pieces: pieces));
  }

  void _markPieceCompleted(String pieceId, int playerIdx) {
    final pieces = [...players[playerIdx].pieces];
    final idx    = pieces.indexWhere((p) => p.id == pieceId);
    if (idx == -1) return;
    pieces[idx] = pieces[idx].copyWith(
      position:    GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
  }

  // Sab player updates yahan se jaate hain
  void _setPlayer(int playerIdx, Player updated) {
    if (_room == null) return;
    final list       = [...players];
    list[playerIdx]  = updated;
    _room            = _room!.copyWith(players: list);
  }

  void _updatePlayerConnection(String socketId, bool connected) {
    if (_room == null) return;
    final updated = players.map((p) {
      if (p.socketId != socketId) return p;
      return p.copyWith(isConnected: connected);
    }).toList();
    _room = _room!.copyWith(players: updated);
    notifyListeners();
  }

  // ════════════════════════════════════════════════════════════════
  // INDEX HELPERS
  // ════════════════════════════════════════════════════════════════

  int? _findPlayerIdxByPieceId(String pieceId) {
    for (int i = 0; i < players.length; i++) {
      if (players[i].pieces.any((p) => p.id == pieceId)) return i;
    }
    return null;
  }

  Piece? _findPieceById(String pieceId, int playerIdx) =>
      players[playerIdx]
          .pieces
          .cast<Piece?>()
          .firstWhere((p) => p?.id == pieceId, orElse: () => null);

  // ════════════════════════════════════════════════════════════════
  // STATE HELPERS
  // ════════════════════════════════════════════════════════════════

  void _setState(OnlineProviderState s) {
    _state = s;
    notifyListeners();
  }

  void _setError(String msg) {
    _errorMsg = msg;
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      if (!_disposed) {
        _errorMsg = null;
        notifyListeners();
      }
    });
  }

  void _clearState() {
    _room               = null;
    _currentPlayerIndex = 0;
    _diceValue          = 1;
    _consecutiveSixes   = 0;
    _killThisTurn       = false;
    _phase              = GamePhase.waitingForDice;
    _rankings.clear();
    _winner             = null;
    movingPieceId       = null;
    _disconnectedSocketIds.clear();
    _setState(OnlineProviderState.idle);
  }

  Map<String, dynamic>? _toMap(dynamic data) {
    if (data == null) return null;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  // ════════════════════════════════════════════════════════════════
  // DISPOSE
  // ════════════════════════════════════════════════════════════════

  @override
  void dispose() {
    _disposed = true;
    _audio.stopBgMusic();
    _socket.offGameListeners();
    super.dispose();
  }
}
