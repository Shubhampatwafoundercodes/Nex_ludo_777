
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/constant/board/board_structure.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/bot_ai_service/bot_ai.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/piece.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';
import 'package:nex_ludo_777/ludo_game/online/model/online_room.dart';
import 'package:nex_ludo_777/ludo_game/online/model/socket_events.dart';
import 'package:nex_ludo_777/ludo_game/online/model/socket_models.dart';
import 'package:nex_ludo_777/ludo_game/online/service/socket_service.dart';
import 'dart:math';
import 'package:nex_ludo_777/main.dart';

  class OnlineGameProvider extends ChangeNotifier {
    final _socket = SocketService.instance;
    final _audio  = AudioService.instance;
    final _random = Random();


    OnlineRoom? _room;
    OnlineRoom? get room => _room;
    String get roomCode  => _room?.roomCode ?? '';

    List<Player> get players => _room?.players ?? [];
    bool get isGameStarted   => _room?.isGameStarted ?? false;

    Player? get localPlayer => players.where((p) => p.isLocalPlayer).cast<Player?>().firstOrNull;


    bool get isLocalPlayerHost => localPlayer?.isHost ?? false;



    int _currentPlayerIndex = 0;

    Player? get currentPlayer =>
        players.isNotEmpty &&
            _currentPlayerIndex >= 0 &&
            _currentPlayerIndex < players.length
            ? players[_currentPlayerIndex]
            : null;

    bool get isMyTurn => currentPlayer?.isLocalPlayer ?? false;

    int _diceValue = 1;
    int get diceValue => _diceValue;

    int  _consecutiveSixes = 0;
    int get consecutiveSixes => _consecutiveSixes;

    int _rollsSinceLastSix = 0;
    int get rollsSinceLastSix => _rollsSinceLastSix;

    bool _pityTriggered = false;
    bool get pityTriggered => _pityTriggered;

    bool _killThisTurn     = false;

    // ── DYNAMIC TIMERS FROM BACKEND ──
    int _turnTimeLimit = 30; // Dynamic from server payload
    int get turnTimeLimit => _turnTimeLimit;

    int _remainingTime = 30;
    int get remainingTime => _remainingTime;
    int _turnEndsAtTimestamp = 0;
    double _winningAmount = 0.0;
    double get winningAmount => _winningAmount;
    bool _isLocalDisqualified = false;
    bool get isLocalDisqualified => _isLocalDisqualified;
    int _maxMissedChances = 3;
    int get maxMissedChances => _maxMissedChances;

    double get turnTimerProgress {
      if (_turnEndsAtTimestamp <= 0) return (_remainingTime / turnTimeLimit).clamp(0.0, 1.0);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final remainingMs = _turnEndsAtTimestamp - nowMs;
      final totalMs = turnTimeLimit * 1000;
      return (remainingMs / totalMs).clamp(0.0, 1.0);
    }

    // ── 5-MINUTE TOTAL MATCH TIMER (RECONNECTION PROOF) ──
    int _matchTotalSeconds = 300; // Default 300s = 5m
    int _matchStartTimestamp = 0; // Server Unix timestamp in ms
    Timer? _matchTimerCountdown;

    int get matchRemainingSeconds {
      if (_matchStartTimestamp <= 0) return _matchTotalSeconds;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final elapsedSec = ((nowMs - _matchStartTimestamp) / 1000).round();
      return (_matchTotalSeconds - elapsedSec).clamp(0, _matchTotalSeconds);
    }
    
    Timer? _turnCountdown;
    final Map<String, int> _missedChancesMap = {}; // playerId -> count
    int getMissedChances(String pid) {
      final p = players.cast<Player?>().firstWhere((pl) => pl?.id == pid || pl?.userId == pid, orElse: () => null);
      if (p != null) return p.missedTurns;
      return _missedChancesMap[pid] ?? 0;
    }

    bool _isWaitingForAck = false;
    bool get isWaitingForAck => _isWaitingForAck;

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


    bool canRoll(player) {
      /* OLD CODE:
      return currentPlayer?.id == player.id &&
          isMyTurn &&
          !isWaitingForAck &&
          phase == GamePhase.waitingForDice;
      */
      
      // 🔥 FIX: Strict check to avoid multiple rolls or rolling during turn change
      return currentPlayer?.id == player.id &&
          isMyTurn &&
          !isWaitingForAck &&
          !_isAnimating && // Lock during any pawn movement
          phase == GamePhase.waitingForDice;
    }

    bool shouldRoll(player) {
      return currentPlayer?.id == player.id &&
          phase == GamePhase.diceRolling;
    }

    bool shouldHide(player) {
      return player.hasLeft ||
          player.hasWon ||
          getRankOf(player.id) != null ||
          phase == GamePhase.gameOver;
    }



    String? movingPieceId;


    static const List<PlayerColor> _boardTurnOrder = [
      PlayerColor.blue,
      PlayerColor.red,
      PlayerColor.green,
      PlayerColor.yellow,
    ];



    OnlineProviderState _state = OnlineProviderState.idle;
    OnlineProviderState get state => _state;


    void setState(OnlineProviderState newState) {
      if (_disposed) return;
      _state = newState;
      notifyListeners();
    }


    bool get isConnected => _socket.isConnected;
    int  get ping        => _socket.ping;

    String? _errorMsg;
    String? get errorMsg => _errorMsg;

    final Set<String> _disconnectedUserIds = {};
    bool isPlayerDisconnected(String userId) =>
        _disconnectedUserIds.contains(userId);

    // ── QUICK CHAT & EMOJI ──
    final Map<String, String?> _activeMessages = {}; // playerId -> msg
    Map<String, String?> get activeMessages => _activeMessages;

    void sendQuickMessage(String msg) {
      if (localPlayer == null) return;
      _showLocalMessage(localPlayer!.id, msg);
      
      _socket.emit(SocketEvents.pieceMoved, { // Using a generic event or add SocketEvents.chatMessage
        'roomCode': roomCode,
        'playerId': localPlayer!.id,
        'message':  msg,
      });
    }

    void _showLocalMessage(String playerId, String msg) {
      _activeMessages[playerId] = msg;
      notifyListeners();
      
      Timer(const Duration(seconds: 3), () {
        if (_activeMessages[playerId] == msg) {
          _activeMessages[playerId] = null;
          notifyListeners();
        }
      });
    }
    
    // Simulate other players chatting (for UI testing as requested)
    Timer? _simulationTimer;
    void startChatSimulation() {
      _simulationTimer?.cancel();
      _simulationTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
        if (players.length < 2) return;
        final otherPlayers = players.where((p) => !p.isLocalPlayer).toList();
        if (otherPlayers.isEmpty) return;
        
        final randomPlayer = otherPlayers[Random().nextInt(otherPlayers.length)];
        final messages = ['👍 Good move!', '😂 Haha!', '😮 Wow!', '🎲 Lucky!', '😤 Not fair!', '🔥 Let\'s go!', '❤️', '😎', '🙏'];
        final randomMsg = messages[Random().nextInt(messages.length)];
        
        _showLocalMessage(randomPlayer.id, randomMsg);
      });
    }

    // ── BOT LOGIC (For mixed/fallback matches) ──
    Timer? _botTimer;
    
    void _triggerBotTurnIfNeeded() {
      if (currentPlayer?.type != PlayerType.bot) return;
      if (_phase == GamePhase.gameOver) return;
      
      debugPrint('🤖 Bot turn detected: ${currentPlayer?.name}');
      _botTimer?.cancel();
      _botTimer = Timer(const Duration(milliseconds: 1500), () {
        if (_disposed || currentPlayer?.type != PlayerType.bot) return;
        _rollDiceForBot();
      });
    }

    void _rollDiceForBot() {
      if (_phase != GamePhase.waitingForDice) return;
      
      final int botDice = _random.nextInt(6) + 1;
      _diceValue = botDice;
      
      if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
        _consecutiveSixes++;
      } else {
        _consecutiveSixes = 0;
      }
      
      _audio.playDiceStart();
      _phase = GamePhase.diceRolling;
      // _stopTurnTimer(); // 🔥 Stop timer on roll
      notifyListeners();
      
      debugPrint('🎲 Bot ${currentPlayer?.name} rolled: $botDice');
    }

    Future<void> _doBotMove() async {
      if (currentPlayer?.type != PlayerType.bot) return;
      
      final validPieces = _getValidPieces();
      if (validPieces.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 600));
        _endTurn();
        return;
      }
      
      await Future.delayed(const Duration(milliseconds: 600));
      if (_disposed || _phase != GamePhase.selectingPiece) return;
      
      final botAI = BotAI(difficulty: BotDifficulty.medium);
      final piece = botAI.selectPieceToMove(
        validPieces: validPieces,
        diceValue: _diceValue,
        allPlayers: players,
        currentPlayer: currentPlayer!,
      );
      
      if (piece != null) {
        await _movePieceInternal(piece);
      }
    }

    // Common move logic for both human and bot
    Future<void> _movePieceInternal(Piece piece) async {
       // Logic similar to movePiece but without socket emit for bots
       // Or better: Bots can still "emit" to local state
       // For now, let's keep it simple: Bots move directly
       
       movingPieceId = piece.id;
       _phase = GamePhase.movingPiece;
       _setAnimating(true);
       notifyListeners();
       
       final area = GameHelper.homeAreaFromColor(piece.color);
       
       if (piece.isHome) {
         final startPos = BoardStructure.getStartingPosition(area)!;
         await _animateHomeToStart(piece, startPos, _currentPlayerIndex);
         await _audio.play(AudioEvent.pawnSafe);
         movingPieceId = null;
         _phase = GamePhase.waitingForDice;
         _endTurn(); // Simplified for bot
         return;
       }
       
       // Normal move animation loop...
       int currentPos = piece.position;
       for (int i = 0; i < _diceValue; i++) {
         final nextPos = MovementHelper.calculateNextPosition(area: area, currentPos: currentPos, dice: 1);
         if (nextPos == currentPos) break;
         currentPos = nextPos;
         _audio.playMoveStep();
         _updatePiece(piece, currentPos, _currentPlayerIndex);
         notifyListeners();
         await Future.delayed(const Duration(milliseconds: 250));
       }
       
       _killThisTurn = await _handleKillAndEmit(currentPos);
       
       if (GameHelper.isFinishedPosition(currentPos)) {
         _completePiece(piece, _currentPlayerIndex);
       }
       
       _setAnimating(false);
       movingPieceId = null;
       
       if (_diceValue == 6 || _killThisTurn) {
         _phase = GamePhase.waitingForDice;
       } else {
         _endTurn();
       }
       notifyListeners();
    }
    bool _isAnimating = false;
    bool get isAnimating => _isAnimating;

    void _setAnimating(bool val) {
      _isAnimating = val;
      notifyListeners();
    }

    bool _disposed = false;

    void init() {
      if (!_socket.isConnected) _socket.connect();
      _socket.connectionStream.listen((_) => notifyListeners());
      _registerListeners();
      debugPrint('🌐 OnlineGameProvider initialized');
    }

    bool _listenersRegistered = false;

    // ── EVENT QUEUE (Industry Standard for Sync) ──
    Future<void> _eventQueue = Future.value();

    void _enqueue(FutureOr<void> Function() task) {
      _eventQueue = _eventQueue.then((_) async {
        if (_disposed) return;
        try {
          await task();
        } catch (e) {
          debugPrint('❌ Error in Event Queue: $e');
        }
      });
    }

    void _registerListeners() {
      // ← guard — ek baar hi register karo
      if (_listenersRegistered) return;
      _listenersRegistered = true;

      _socket.offGameListeners(); // Clear old listeners first

      _socket.onPingUpdated = (newPing) {
        if (_disposed) return;
        notifyListeners();
      };

      // Lobby Events
      _socket.on(SocketEvents.roomJoined,         (data) => _enqueue(() => _onRoomJoined(data)));
      _socket.on(SocketEvents.roomUpdated,        (data) => _enqueue(() => _onRoomUpdated(data)));
      _socket.on(SocketEvents.roomError,          (data) => _enqueue(() => _onRoomError(data)));
      _socket.on(SocketEvents.playerLeft,         (data) => _enqueue(() => _onPlayerLeft(data)));
      _socket.on(SocketEvents.playerDisconnected, (data) => _enqueue(() => _onPlayerDisconnected(data)));
      _socket.on(SocketEvents.playerReconnected,  (data) => _enqueue(() => _onPlayerReconnected(data)));
      _socket.on(SocketEvents.gameStarted,        (data) => _enqueue(() => _onGameStarted(data)));

      // Game Events (Critical for animation sync)
      _socket.on(SocketEvents.diceRolled,   (data) => _enqueue(() => _onDiceRolledBroadcast(data)));
      _socket.on(SocketEvents.pieceMoved,   (data) => _enqueue(() => _onRemotePieceMoved(data)));
      _socket.on(SocketEvents.pieceKilled,  (data) => _enqueue(() => _onRemotePieceKilled(data)));
      _socket.on(SocketEvents.turnChanged,  (data) => _enqueue(() => _onRemoteTurnChanged(data)));
      _socket.on(SocketEvents.noValidMoves, (data) => _enqueue(() => _onRemoteNoValidMoves(data)));
      _socket.on(SocketEvents.playerWon,    (data) => _enqueue(() => _onRemotePlayerWon(data)));
      _socket.on(SocketEvents.gameOver,     (data) => _enqueue(() => _onRemoteGameOver(data)));
      _socket.on('player_eliminated',       (data) => _enqueue(() => _onPlayerEliminated(data)));
      _socket.on('game_state_sync',        (data) => _enqueue(() => _onGameStateSync(data)));
      _socket.on('opponent_reconnected',   (data) => _enqueue(() => _onOpponentReconnected(data)));
    }

    // ════════════════════════════════════════════════════════════════
    // LOBBY ACTIONS
    // ════════════════════════════════════════════════════════════════

    void startRandomMatch(List<Player> matchedPlayers) {
      _room = OnlineRoom(
        roomCode: 'random_${Random().nextInt(1000000)}',
        hostSocketId: 'local',
        players: matchedPlayers,
        status: RoomStatus.playing,
        myUserId: localPlayer?.id,
      );
      
      _currentPlayerIndex = 0;
      _diceValue          = 1;
      _consecutiveSixes   = 0;
      _killThisTurn       = false;
      _isWaitingForAck    = false;
      _rankings.clear();
      _winner             = null;
      _phase              = GamePhase.waitingForDice;
      _disconnectedUserIds.clear();
      _audio.playBgMusic();
      _setState(OnlineProviderState.playing);
      debugPrint('🎮 Random Match started! My turn: $isMyTurn | ${currentPlayer?.name}');
    }

    void createRoom({required String roomCode, required String playerId,}) {
      print(" sjdddd $roomCode");
      _setState(OnlineProviderState.loading);
      _socket.emit(SocketEvents.joinRoom, {
        SocketPayloadKeys.roomCode:roomCode,
        SocketPayloadKeys.playerId:playerId


      });
    }

    void joinRoom({required String roomCode,required String playerId}) {
      if (roomCode.trim().length != 6) { _setError('Enter valid 6-digit room code'); return; }
      _setState(OnlineProviderState.loading);
      _socket.emit(SocketEvents.joinRoom, {
        SocketPayloadKeys.roomCode:   roomCode,
        SocketPayloadKeys.playerId:   playerId,
      });
    }

    // void setReady() {
    //   if (_room == null) return;
    //   _socket.emit(SocketEvents.setReady, {'roomCode': roomCode});
    // }

    void startGame(String userId) {
      if (_room == null) return;
      if (!isLocalPlayerHost) { _setError('Only host can start'); return; }
      if (!(_room!.canStart))  { _setError('All players must be ready'); return; }
      _socket.emit(SocketEvents.startGame, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId:   userId,

      });
    }



    void rollDice() {
      if (!isGameStarted) return;
      if (_phase != GamePhase.waitingForDice) return;
      if (!isMyTurn) return;
      if (_isWaitingForAck) return;

      final rollId = '${localPlayer?.id}_${DateTime.now().millisecondsSinceEpoch}';
      _isWaitingForAck = true;
      _audio.playDiceStart();
      _phase = GamePhase.diceRolling;
      notifyListeners();

      debugPrint('🎲 [MY TURN] Emitting rollDice to server...');
      _socket.emit(SocketEvents.rollDice, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId: localPlayer?.id,
        'rollId': rollId,
      });
    }

  // ── DICE ANIMATION COMPLETE ──

  Future<void> onDiceAnimationComplete() async  {
    if (_phase != GamePhase.diceRolling) return;
    await _audio.stopDiceSound();

    // 🔥 FIX: Reset ACK when animation completes so piece can be tapped
    _isWaitingForAck = false;

    if (!isMyTurn && currentPlayer?.type != PlayerType.bot) {
      _phase = GamePhase.selectingPiece;
      notifyListeners();
      return;
    }
    
    _phase = GamePhase.selectingPiece;
    notifyListeners();

    if (currentPlayer?.type == PlayerType.bot) {
      await _doBotMove();
      return;
    }
    
    // Mera turn — valid moves check
    final validPieces = _getValidPieces();
// ...

    if (!_hasAnyValidMove()) {
      debugPrint('📵 No valid moves — showing toast and notifying server after 1.2s delay');
      _isWaitingForAck = false;
      // toastMsg('No valid moves!');

      await Future.delayed(const Duration(milliseconds: 1200));
      if (_disposed) return;

      _phase = GamePhase.waitingForDice;
      notifyListeners();

      _socket.emit(
        SocketEvents.noValidMoves,
        {
          SocketPayloadKeys.roomCode: roomCode,
          SocketPayloadKeys.playerId: localPlayer?.id,
        },
      );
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

  // ── MOVE PIECE — ACK approach ──

  Future<void> movePiece(Piece piece) async {
    if (!isMyTurn) return;

    if (_phase != GamePhase.selectingPiece) return;
    if (currentPlayer == null) return;
    if (!_canPieceMove(piece)) return;
    
    // 🔥 Protection: Ignore if already waiting or animating
    if (_isWaitingForAck || _isAnimating) {
      debugPrint('⏳ [movePiece] Waiting for ACK or Animating... ignore tap');
      return;
    }

    _stopTurnTimer(); // 🔥 Pause 15s turn timer during pawn movement animation!
    _killThisTurn    = false;
    movingPieceId    = piece.id;
    _phase           = GamePhase.movingPiece;
    _isWaitingForAck = true;
    _setAnimating(true);
    notifyListeners();
    // Future.microtask(() => notifyListeners());
    final area    = GameHelper.homeAreaFromColor(piece.color);
    final fromPos = piece.position;
    debugPrint('🎲 Dice: $_diceValue | 🚀 Move: ${piece.id} from $fromPos');

    // ── CASE 1: HOME → START ──
    if (piece.isHome) {
      final startPos = BoardStructure.getStartingPosition(area)!;
      debugPrint('🏠 Home → Start: $startPos');

      _socket.emitWithAck(
        SocketEvents.movePiece,
        {
          SocketPayloadKeys.roomCode:      roomCode,
          SocketPayloadKeys.pieceId:       piece.id,
          SocketPayloadKeys.positions:     [startPos],
          SocketPayloadKeys.isHomeToStart: piece.isHome,
          SocketPayloadKeys.playerId:      localPlayer?.id,
        },
        callback: (dynamic ackData) async {
          if (_disposed) return;
          _isWaitingForAck = false;
          final ack = _toMap(ackData);
          if (ack == null || ack['success'] != true) {
            debugPrint('❌ move_piece ACK failed — rollback');
            _phase        = GamePhase.selectingPiece;
            movingPieceId = null;
            notifyListeners();
            return;
          }
          _phase = GamePhase.movingPiece;
          notifyListeners();
          debugPrint('✅ Home→Start confirmed by server');
          await _animateHomeToStart(piece, startPos, _currentPlayerIndex);
          await _audio.play(AudioEvent.pawnSafe);
          await Future.delayed(const Duration(milliseconds: 200));
          movingPieceId = null;

          _phase = GamePhase.waitingForDice;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));

          _emitTurnChanged(isExtraTurn: true);
        },
      );
      return;
    }

    // ── CASE 2: NORMAL MOVE ──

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
    }

    debugPrint('📍 Positions to move: $collectedPositions');

    _socket.emitWithAck(
      SocketEvents.movePiece,
      {
        SocketPayloadKeys.roomCode:      roomCode,
        SocketPayloadKeys.pieceId:       piece.id,
        SocketPayloadKeys.positions:     collectedPositions,
        SocketPayloadKeys.isHomeToStart: false,
        SocketPayloadKeys.playerId:      localPlayer?.id,
      },
    callback: (dynamic ackData) async {
      if (_disposed) return;
      _isWaitingForAck = false;

      final ack = _toMap(ackData);
      if (ack == null || ack['success'] != true) {
        debugPrint('❌ move_piece ACK failed — rollback');
        _phase        = GamePhase.selectingPiece;
        movingPieceId = null;
        notifyListeners();
        return;
      }

      _phase = GamePhase.movingPiece;
      _setAnimating(true);
      notifyListeners();
      
      try {
        final confirmedPositions = ack['positions'] != null
            ? List<int>.from(ack['positions'] as List)
            : collectedPositions;

        debugPrint('✅ ACK positions: $confirmedPositions');

        // Step-by-step animate karo aur live score add karo
        for (final pos in confirmedPositions) {
          _audio.playMoveStep();
          _updatePiece(piece, pos, _currentPlayerIndex);
          _addPlayerScore(_currentPlayerIndex, 1);
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 250));
        }

        final finalPos = confirmedPositions.isNotEmpty
            ? confirmedPositions.last
            : piece.position;

        debugPrint('🏁 Final: $finalPos');

        if (BoardStructure.isSafeCell(finalPos)) {
          _audio.play(AudioEvent.pawnSafe);
        }

        // ── FINISH CHECK ──
        if (GameHelper.isFinishedPosition(finalPos)) {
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

          /* OLD CODE:
          _phase = GamePhase.waitingForDice;
          notifyListeners();
          _emitTurnChanged(isExtraTurn: true);
          */

          // 🔥 FIX: Play sound locally and emit turn change
          _audio.play(AudioEvent.extraTurn);
          _phase = GamePhase.waitingForDice;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));
          _emitTurnChanged(isExtraTurn: true);
          return;
        }

        // ── KILL CHECK ──
        _killThisTurn = await _handleKillAndEmit(finalPos);
        movingPieceId = null;

        if (_diceValue == GameHelper.DICE_VALUE_TO_START || _killThisTurn) {
          debugPrint('🔁 Extra turn!');
          
          /* OLD CODE:
          _phase = GamePhase.waitingForDice;
          movingPieceId = null;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));
          _emitTurnChanged(isExtraTurn: true);
          */

          // 🔥 FIX: Play sound locally
          _audio.play(AudioEvent.extraTurn);
          _phase = GamePhase.waitingForDice;
          movingPieceId = null;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 100));
          _emitTurnChanged(isExtraTurn: true);
        } else {
          debugPrint('🔄 End turn');
          _endTurn();
        }
      } catch (e) {
        debugPrint('❌ Error during move animation: $e');
        _phase = GamePhase.waitingForDice; // Reset on error
      } finally {
        _setAnimating(false);
        notifyListeners();
      }
    },
    );
  }

  // ════════════════════════════════════════════════════════════════
  // PRIVATE GAME LOGIC
  // ════════════════════════════════════════════════════════════════

  List<Piece> _getValidPieces() {
    if (currentPlayer == null) return [];
    return currentPlayer!.pieces.where(_canPieceMove).toList();
  }

  bool _hasAnyValidMove() => currentPlayer?.pieces.any(_canPieceMove) ?? false;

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

  void _addPlayerScore(int playerIndex, int points) {
    if (playerIndex < 0 || playerIndex >= players.length) return;
    final p = players[playerIndex];
    final newScore = (p.score + points).clamp(0, 9999);
    _setPlayer(playerIndex, p.copyWith(score: newScore));
  }

  void _deductPlayerScore(int playerIndex, int points) {
    if (playerIndex < 0 || playerIndex >= players.length) return;
    final p = players[playerIndex];
    final newScore = (p.score - points).clamp(0, 9999);
    _setPlayer(playerIndex, p.copyWith(score: newScore));
  }

  Future<void> _animateKillAndSendHome(Piece piece, int playerIndex) async {
    final player     = players[playerIndex];
    final pieceIndex = GameHelper.findPieceIndex(piece: piece, player: player);
    if (pieceIndex == null) return;

    final area        = GameHelper.homeAreaFromColor(piece.color);
    final reversePath = MovementHelper.getReversePathToStart(
      area:       area,
      currentPos: piece.position,
    );

    final stepsTraveled = reversePath.length;
    _deductPlayerScore(playerIndex, stepsTraveled);
    _addPlayerScore(_currentPlayerIndex, stepsTraveled);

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

  void _completePiece(Piece piece, int playerIdx) {
    final pieceIndex =
    GameHelper.findPieceIndex(piece: piece, player: players[playerIdx]);
    if (pieceIndex == null) return;
    final pieces = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(
      position:    GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
    _checkWinnerAndEmit();
  }


  void _endTurn() {
    _diceValue        = 0;
    _consecutiveSixes = 0;
    _killThisTurn     = false;
    _isWaitingForAck  = false;
    movingPieceId     = null;
    _lastProcessedRollId = '';
    
    // 🔥 Lock everything during turn calculation
    _isAnimating = true;

    _phase               = GamePhase.waitingForDice;
// ...

    if (players.isEmpty) return;

    final currentColor   = currentPlayer!.color;
    int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);
    int safety           = 0;

    while (true) {
      nextIndexInBoard = (nextIndexInBoard + 1) % _boardTurnOrder.length;
      final nextColor  = _boardTurnOrder[nextIndexInBoard];

      final nextPlayer = players.cast<Player?>()
          .firstWhere((p) => p?.color == nextColor, orElse: () => null);

      if (nextPlayer != null) {
        if (!nextPlayer.hasWon && !nextPlayer.hasLeft) {
          _currentPlayerIndex = players.indexOf(nextPlayer);
          break;
        }
      }
      safety++;
      if (safety > 4) break;
    }

    _phase = GamePhase.waitingForDice;
    debugPrint('🔄 [_endTurn] END - New phase: $_phase, new currentPlayer: ${currentPlayer?.name}');
    
    // 🔥 Unlock after turn is fully switched
    _isAnimating = false;
    notifyListeners();
    // _emitTurnChanged(isExtraTurn: false);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_disposed) return;
      _emitTurnChanged(isExtraTurn: false);
      _triggerBotTurnIfNeeded();
    });
  }

  void _checkWinnerAndEmit() {
    if (_room == null) return;

    final activePlayers =
    players.where((p) => !p.hasWon && !p.hasLeft).toList();

    if (currentPlayer != null &&
        currentPlayer!.hasWon &&
        !_rankings.any((r) => r.id == currentPlayer!.id)) {
      _rankings.add(currentPlayer!);
      debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');

      _socket.emit(SocketEvents.playerWon, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId: currentPlayer!.id,
        SocketPayloadKeys.rank:     _rankings.length,
      });
    }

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
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.rankings: _rankings
            .asMap()
            .entries
            .map((e) => { SocketPayloadKeys.playerId: e.value.id,  SocketPayloadKeys.rank: e.key + 1})
            .toList(),
        SocketPayloadKeys.winnerId: _winner?.id,
      });

      debugPrint('🏆 GAME OVER | Winner: ${_winner?.name}');
      _setState(OnlineProviderState.gameOver);
      return;
    }

    if (activePlayers.isEmpty) {
      if (_winner == null && _rankings.isNotEmpty) _winner = _rankings.first;
      _phase = GamePhase.gameOver;
      _audio.stopBgMusic();

      _socket.emit(SocketEvents.gameOver, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.rankings: _rankings
            .asMap()
            .entries
            .map((e) => {SocketPayloadKeys.playerId: e.value.id, SocketPayloadKeys.rank: e.key + 1})
            .toList(),
        SocketPayloadKeys.winnerId: _winner?.id,
      });

      _setState(OnlineProviderState.gameOver);
    }
  }

  void _emitTurnChanged({required bool isExtraTurn}) {
    debugPrint('📤 [EMIT turn_changed] isExtraTurn: $isExtraTurn | currentPlayerIndex: $_currentPlayerIndex');

    _socket.emit(SocketEvents.turnChanged, {
      'roomCode': roomCode,
      'currentPlayerIndex': _currentPlayerIndex,
      'isExtraTurn': isExtraTurn,
      'playerId': localPlayer?.id,
    });
  }




  void applyFullStateSync(Map<String, dynamic> map) {
    if (_room == null) return;

    debugPrint('🔄 Applying full state sync...');

    final playersData = map[SocketPayloadKeys.players] as List? ?? [];

    final updatedPlayers = players.map((player) {
      final pData = playersData
          .cast<Map<String, dynamic>?>()
          .firstWhere(
            (p) => p?['id'] == player.id,
        orElse: () => null,
      );

      if (pData == null) return player;

      final piecesData = pData[SocketPayloadKeys.pieces] as List? ?? [];

      final updatedPieces = player.pieces.map((piece) {
        final pcData = piecesData
            .cast<Map<String, dynamic>?>()
            .firstWhere(
              (pc) => pc?['id'] == piece.id,
          orElse: () => null,
        );

        if (pcData == null) return piece;

        return piece.copyWith(
          position:    pcData[SocketPayloadKeys.position]    as int?  ?? piece.position,
          isCompleted: pcData[SocketPayloadKeys.isCompleted] as bool? ?? piece.isCompleted,
        );
      }).toList();

      return player.copyWith(pieces: updatedPieces);
    }).toList();

    _room = _room!.copyWith(players: updatedPlayers);

    _currentPlayerIndex = map[SocketPayloadKeys.currentPlayerIndex] as int? ?? _currentPlayerIndex;
    _diceValue          = map[SocketPayloadKeys.diceValue]          as int? ?? 0;
    _phase              = GamePhase.waitingForDice;
    _isWaitingForAck    = false;
    _diceValue          = 0;
    movingPieceId       = null;

    debugPrint(
      '✅ Full state synced | '
          'currentPlayer: ${currentPlayer?.name} | '
          'myTurn: $isMyTurn',
    );

    notifyListeners();
  }

  void _onRoomJoined(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    final mySavedId = globalUserProvider?.userId??"";
    _room = OnlineRoom.fromMap(map,mySocketId:_socket.mySocketId ?? '', myUserId: mySavedId,);
    _setState(OnlineProviderState.inLobby);
    debugPrint('✅ Room joined');

    print("On  ROom joind edhdhebdedede");
  }

  void _onRoomUpdated(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    final mySavedId = globalUserProvider?.userId??"";
    _room = OnlineRoom.fromMap(map,mySocketId:_socket.mySocketId ?? '', myUserId: mySavedId,);
    if (_state == OnlineProviderState.loading || _state == OnlineProviderState.idle) {
      _setState(OnlineProviderState.inLobby);
    } else {
    }
    notifyListeners();
  }

  void _onRoomError(dynamic data) {
    final map = _toMap(data);
    final errorCode = map?['code']?.toString() ?? '';
    final message   = map?['message'] as String? ?? 'Room error';

    if (errorCode == 'GAME_ALREADY_FINISHED' ||
        message.toLowerCase().contains('finished') ||
        message.toLowerCase().contains('not found')) {
      debugPrint('⚠️ [ROOM ERROR] Room finished or missing: $message');
      _room = null;
      _phase = GamePhase.waitingForDice;
      _setState(OnlineProviderState.idle);
      _setError(message);
      return;
    }

    _setError(message);
    _setState(OnlineProviderState.idle);
  }

  void _initMatchTimer(Map<String, dynamic> map) {
    _matchTotalSeconds = (map['match_timer'] as num?)?.toInt() ??
                         (map['timerSeconds'] as num?)?.toInt() ?? 300;

    _maxMissedChances = (map['max_missed_chances'] as num?)?.toInt() ??
                        (map['maxMissedChances'] as num?)?.toInt() ?? 3;

    final rawTimestamp = (map['game_start_timestamp'] as num?)?.toInt() ??
                         (map['gameStartTimestamp'] as num?)?.toInt() ?? 0;

    _matchStartTimestamp = rawTimestamp > 0 ? rawTimestamp : DateTime.now().millisecondsSinceEpoch;

    _matchTimerCountdown?.cancel();
    _matchTimerCountdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed || _phase == GamePhase.gameOver) {
        timer.cancel();
        return;
      }
      notifyListeners();
    });
  }

  void _onGameStarted(dynamic data) {
    if (_state == OnlineProviderState.starting || _state == OnlineProviderState.playing) {
      debugPrint('⚠️ [GAME STARTED] Already in starting/playing state — ignoring duplicate event');
      return;
    }
    final map = _toMap(data); if (map == null) return;
    final mySavedId = globalUserProvider?.userId??"";
    _room               = OnlineRoom.fromMap(map,mySocketId:_socket.mySocketId ?? '', myUserId: mySavedId,);
    _initMatchTimer(map);
    _startTurnTimer(map);
    debugPrint('🔍 localPlayer: ${localPlayer?.name} | isHost: ${localPlayer?.isHost}');
    debugPrint('🔍 currentPlayerIndex: $_currentPlayerIndex');
    debugPrint('🔍 currentPlayer: ${currentPlayer?.name}');
    debugPrint('🔍 isMyTurn: $isMyTurn');
    _currentPlayerIndex = map['currentPlayerIndex'] as int? ?? 0;
    _diceValue          = 1;
    _consecutiveSixes   = 0;
    _rollsSinceLastSix  = 0;
    _pityTriggered      = false;
    _killThisTurn       = false;
    _isWaitingForAck    = false;
    _rankings.clear();
    _winner             = null;
    _phase              = GamePhase.waitingForDice;
    _disconnectedUserIds.clear();

    // Start countdown before playing
    _setState(OnlineProviderState.starting);
    debugPrint('⏳ Game starting countdown...');
  }

  void finishCountdown() {
    if (_state != OnlineProviderState.starting) return;
    _audio.playBgMusic();
    _setState(OnlineProviderState.playing);
    debugPrint('🎮 Countdown finished! Game started. My turn: $isMyTurn');
    
    _triggerBotTurnIfNeeded();
  }



   String _lastProcessedRollId = '';

    void _onDiceRolledBroadcast(dynamic data) {
      final map = _toMap(data); if (map == null) return;

      final fromPlayerId  = map[SocketPayloadKeys.playerId]?.toString() ?? '';
      final confirmedDice = (map[SocketPayloadKeys.diceValue] as num?)?.toInt() ?? 
                            (map['dice_value'] as num?)?.toInt() ?? 1;
      final consecutiveSixes = (map['consecutiveSixes'] as num?)?.toInt() ?? 
                               (map['consecutiveSixesCount'] as num?)?.toInt() ?? 0;
      final rollsSinceLastSix = (map['rollsSinceLastSix'] as num?)?.toInt() ?? 0;
      final pityTriggered = map['pityTriggered'] as bool? ?? false;
      final rollId        = map['rollId']?.toString() ?? '';

      if (rollId.isNotEmpty && rollId == _lastProcessedRollId) {
        debugPrint('⏭️ [DUPLICATE] Skipping: $rollId');
        return;
      }
      if (fromPlayerId != currentPlayer?.id && fromPlayerId != currentPlayer?.userId) {
        debugPrint('⚠️ Dice broadcast from wrong player — ignore | current: ${currentPlayer?.id}, from: $fromPlayerId');
        return;
      }

      if (rollId.isNotEmpty) {
        _lastProcessedRollId = rollId;
      }

      _isWaitingForAck = false;
      _diceValue = confirmedDice;
      _consecutiveSixes = consecutiveSixes;
      _rollsSinceLastSix = rollsSinceLastSix;
      _pityTriggered = pityTriggered;
      _phase = GamePhase.diceRolling;

      debugPrint('🎲 [SERVER DICE ROLLED] Dice: $_diceValue | Consecutive 6s: $_consecutiveSixes | RollsSinceLastSix: $_rollsSinceLastSix | Pity: $_pityTriggered | Player: $fromPlayerId');
      notifyListeners();

      // Trigger animation completion handling after brief delay (450ms)
      Future.delayed(const Duration(milliseconds: 650), () {
        if (_disposed) return;
        if (_phase == GamePhase.diceRolling) {
          onDiceAnimationComplete();
        }
      });
    }

  Future<void> _onRemotePieceMoved(dynamic data) async {
    if (isMyTurn) return;
    final map = _toMap(data); if (map == null) return;
    _applyScoresAndMissedTurnsMap(map);

    final pieceId       = map[SocketPayloadKeys.pieceId]       as String? ?? '';
    final positions     = List<int>.from(map[SocketPayloadKeys.positions] as List? ?? []);
    final isHomeToStart = map[SocketPayloadKeys.isHomeToStart] as bool?   ?? false;
    
    if (_isWaitingForAck && isMyTurn) {
      debugPrint("⚠️ Ignore duplicate own move");
      return;
    }
    
    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    movingPieceId = pieceId;
    _phase  = GamePhase.movingPiece;
    _setAnimating(true);
    notifyListeners();

    try {
      if (isHomeToStart) {
        if (positions.isNotEmpty) {
          _updatePiece(piece, positions.first, playerIdx);
          notifyListeners();
        }
        await Future.delayed(const Duration(milliseconds: 200));
      } else {
        for (final pos in positions) {
          _updatePiece(piece, pos, playerIdx);
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 260));
        }
        if (positions.isNotEmpty) {
          final last = positions.last;
          if (GameHelper.isFinishedPosition(last)) {
            _markPieceCompleted(pieceId, playerIdx);
            _audio.play(AudioEvent.pawnFinished);
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error during remote move animation: $e');
    } finally {
      _setAnimating(false);
      movingPieceId = null;
      notifyListeners();
    }
  }

  // ── Remote piece killed ──
  Future<void> _onRemotePieceKilled(dynamic data) async {
    if (isMyTurn) return;
    final map = _toMap(data); if (map == null) return;
    _applyScoresAndMissedTurnsMap(map);

    final pieceId   = map[SocketPayloadKeys.pieceId] as String? ?? '';
    final playerIdx = _findPlayerIdxByPieceId(pieceId);
    if (playerIdx == null) return;
    final piece = _findPieceById(pieceId, playerIdx);
    if (piece == null) return;

    _audio.play(AudioEvent.pawnKill);
    await _animateKillAndSendHome(piece, playerIdx);
    notifyListeners();
  }

  void _updateMaxMissedChances(Map<String, dynamic> map) {
    final serverMax = (map['max_missed_chances'] as num?)?.toInt() ??
                      (map['maxMissedChances'] as num?)?.toInt();
    if (serverMax != null && serverMax > 0) {
      _maxMissedChances = serverMax;
    }
  }

  void _applyScoresAndMissedTurnsMap(Map<String, dynamic> map) {
    _updateMaxMissedChances(map);
    if (_room == null) return;
    final Map? scoresMap = map['scores'] is Map ? map['scores'] as Map : null;
    final Map? missedMap = map['missed_turns_map'] is Map ? map['missed_turns_map'] as Map : null;
    final String lastPId = map['lastPlayerId']?.toString() ?? '';
    final int? lastMissed = (map['lastPlayerMissedTurns'] as num?)?.toInt();

    if (scoresMap == null && missedMap == null && lastMissed == null) return;

    final updated = players.map((p) {
      int newScore = p.score;
      if (scoresMap != null) {
        final sc = (scoresMap[p.id] as num?)?.toInt() ??
                   (scoresMap[p.userId] as num?)?.toInt();
        if (sc != null) newScore = sc;
      }

      int newMissed = p.missedTurns;
      if (missedMap != null) {
        final ms = (missedMap[p.id] as num?)?.toInt() ??
                   (missedMap[p.userId] as num?)?.toInt();
        if (ms != null) newMissed = ms;
      }

      if (lastPId.isNotEmpty && lastMissed != null && (p.id == lastPId || p.userId == lastPId)) {
        newMissed = lastMissed;
      }

      return p.copyWith(score: newScore, missedTurns: newMissed);
    }).toList();

    _room = _room!.copyWith(players: updated);
  }

  void _mergeServerPlayers(List rawPlayersList) {
    if (_room == null) return;
    final updatedPlayers = players.map((existingPlayer) {
      final serverPlayerMap = rawPlayersList.cast<Map<String, dynamic>?>().firstWhere(
        (p) => p?['id'] == existingPlayer.id || p?['user_id'] == existingPlayer.id || p?['id'] == existingPlayer.userId,
        orElse: () => null,
      );

      if (serverPlayerMap == null) return existingPlayer;

      final serverPiecesRaw = serverPlayerMap['pieces'] as List? ?? [];
      final mergedPieces = existingPlayer.pieces.map((existingPiece) {
        final serverPieceMap = serverPiecesRaw.cast<Map<String, dynamic>?>().firstWhere(
          (sp) => sp?['id'] == existingPiece.id,
          orElse: () => null,
        );

        if (serverPieceMap == null) return existingPiece;
        final serverPos = (serverPieceMap['position'] as num?)?.toInt() ?? -1;

        // 🔥 SAFEST PROTECTION:
        // Allow -1 IF piece was actually killed (existingPiece.isBeingKilled) OR piece is at home.
        // Ignore -1 ONLY IF piece is currently active on board AND was NOT killed!
        if (existingPiece.position >= 0 && serverPos < 0 && !existingPiece.isBeingKilled) {
          return existingPiece;
        }
        return existingPiece.copyWith(
          position: serverPos,
          isCompleted: serverPieceMap['isCompleted'] == true || serverPos == GameHelper.POSITION_FINISHED,
        );
      }).toList();

      return existingPlayer.copyWith(
        score: (serverPlayerMap['score'] as num?)?.toInt() ?? existingPlayer.score,
        missedTurns: (serverPlayerMap['missed_turns'] as num?)?.toInt() ?? existingPlayer.missedTurns,
        eliminated: serverPlayerMap['eliminated'] == true || serverPlayerMap['eliminated'] == 1,
        pieces: mergedPieces,
      );
    }).toList();

    _room = _room!.copyWith(players: updatedPlayers);
  }

  void _onRemoteTurnChanged(dynamic data, [int retryCount = 0]) {
    final map = _toMap(data); if (map == null) return;
    final newIndex = map['currentPlayerIndex'] as int? ?? 0;
    final isExtraTurn = map['isExtraTurn'] as bool? ?? false;
    
    if (newIndex < 0 || newIndex >= players.length) {
      debugPrint('⚠️ Invalid currentPlayerIndex: $newIndex — ignored');
      return;
    }

    // 🔥 Reset animation & ACK locks for turn change
    _isAnimating = false;
    _isWaitingForAck = false;
    _applyTurnChange(newIndex, isExtraTurn, map);
    debugPrint('🔄 Turn Applied → ${currentPlayer?.name} | My turn: $isMyTurn | Extra: $isExtraTurn');
  }

  void _applyTurnChange(int newIndex, bool isExtraTurn, [Map<String, dynamic>? map]) {
    if (map != null) {
      _applyScoresAndMissedTurnsMap(map);

      // Merge updated players list from turn_changed payload without overwriting valid active piece positions!
      if (map[SocketPayloadKeys.players] is List && _room != null) {
        final rawPlayersList = map[SocketPayloadKeys.players] as List;

        final updatedPlayers = players.map((existingPlayer) {
          final serverPlayerMap = rawPlayersList.cast<Map<String, dynamic>?>().firstWhere(
            (p) => p?['id'] == existingPlayer.id || p?['user_id'] == existingPlayer.id || p?['id'] == existingPlayer.userId,
            orElse: () => null,
          );

          if (serverPlayerMap == null) return existingPlayer;

          final serverPiecesRaw = serverPlayerMap['pieces'] as List? ?? [];
          final mergedPieces = existingPlayer.pieces.map((existingPiece) {
            final serverPieceMap = serverPiecesRaw.cast<Map<String, dynamic>?>().firstWhere(
              (sp) => sp?['id'] == existingPiece.id,
              orElse: () => null,
            );

            if (serverPieceMap == null) return existingPiece;
            final serverPos = (serverPieceMap['position'] as num?)?.toInt() ?? -1;

            // 🔥 SAFEST PROTECTION:
            // Allow -1 IF piece was actually killed (existingPiece.isBeingKilled) OR piece is at home.
            // Ignore -1 ONLY IF piece is currently active on board AND was NOT killed!
            if (existingPiece.position >= 0 && serverPos < 0 && !existingPiece.isBeingKilled) {
              return existingPiece;
            }
            return existingPiece.copyWith(
              position: serverPos,
              isCompleted: serverPieceMap['isCompleted'] == true || serverPos == GameHelper.POSITION_FINISHED,
            );
          }).toList();

          return existingPlayer.copyWith(
            score: (serverPlayerMap['score'] as num?)?.toInt() ?? existingPlayer.score,
            missedTurns: (serverPlayerMap['missed_turns'] as num?)?.toInt() ?? existingPlayer.missedTurns,
            eliminated: serverPlayerMap['eliminated'] == true || serverPlayerMap['eliminated'] == 1,
            pieces: mergedPieces,
          );
        }).toList();

        _room = _room!.copyWith(players: updatedPlayers);
      }
    }

    final isSamePlayer = (newIndex == _currentPlayerIndex);
    _currentPlayerIndex = newIndex;
    _isWaitingForAck = false;
    movingPieceId = null;

    if (!isSamePlayer) {
      _consecutiveSixes = 0;
      _rollsSinceLastSix = 0;
      _pityTriggered = false;
    }

    if (!isSamePlayer || _phase == GamePhase.waitingForDice || _phase == GamePhase.selectingPiece) {
      _phase = GamePhase.waitingForDice;
    }

    if (isExtraTurn) {
      _audio.play(AudioEvent.extraTurn);
    }
    
    _startTurnTimer(map);

    debugPrint('🔄 Turn Applied → ${currentPlayer?.name} | My turn: $isMyTurn | Phase: $_phase');
    notifyListeners();
  }

  void _startTurnTimer([Map<String, dynamic>? map]) {
    _turnCountdown?.cancel();

    if (map != null) {
      _turnTimeLimit = (map['turn_timer'] as num?)?.toInt() ??
                       (map['turnTimerSeconds'] as num?)?.toInt() ?? _turnTimeLimit;

      final endsAt = (map['turnEndsAt'] as num?)?.toInt() ?? 0;
      if (endsAt > 0) {
        _turnEndsAtTimestamp = endsAt;
      } else {
        _turnEndsAtTimestamp = DateTime.now().millisecondsSinceEpoch + (_turnTimeLimit * 1000);
      }
    } else {
      _turnEndsAtTimestamp = DateTime.now().millisecondsSinceEpoch + (_turnTimeLimit * 1000);
    }

    _syncRemainingTime();

    if (_phase == GamePhase.gameOver) return;

    _turnCountdown = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_disposed || _phase == GamePhase.gameOver) {
        timer.cancel();
        return;
      }
      _syncRemainingTime();
    });
  }

  void _syncRemainingTime() {
    if (_turnEndsAtTimestamp <= 0) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final remainingMs = _turnEndsAtTimestamp - nowMs;
    final calculated = (remainingMs / 1000).ceil().clamp(0, turnTimeLimit);
    if (calculated != _remainingTime) {
      _remainingTime = calculated;
      notifyListeners();
    }
  }

  void _stopTurnTimer() {
    _turnCountdown?.cancel();
    notifyListeners();
  }

    void _handleTurnTimeout() {
      _stopTurnTimer();
      if (currentPlayer == null) return;
      
      final pid = currentPlayer!.id;
      _missedChancesMap[pid] = (_missedChancesMap[pid] ?? 0) + 1;
      notifyListeners();

      if ((_missedChancesMap[pid] ?? 0) >= 3) {
        debugPrint('🚨 $pid eliminated due to inactivity');
        leaveRoom(pid); // Eliminate
        return;
      }

      if (isMyTurn) {
        debugPrint('🤖 Timeout! Auto-playing for local player...');
        if (_phase == GamePhase.waitingForDice) {
          rollDice();
        } else if (_phase == GamePhase.selectingPiece) {
          final pieces = _getValidPieces();
          if (pieces.isNotEmpty) {
             // Move the piece that is furthest ahead
             pieces.sort((a, b) => b.position.compareTo(a.position));
             movePiece(pieces.first);
          } else {
             _endTurn();
          }
        } else {
          _endTurn();
        }
      }
    }


  void _onRemoteNoValidMoves(dynamic data) {
    debugPrint('📵 [REMOTE] No valid moves broadcast received');
    notifyListeners();
  }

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

  void _onRemoteGameOver(dynamic data) {
    final map = _toMap(data); if (map == null) return;
    final gameOverModel = GameOverModel.fromJson(map);

    _winningAmount = (map['winningAmount'] as num?)?.toDouble() ??
                     (map['winning_amount'] as num?)?.toDouble() ??
                     (map['prize_won'] as num?)?.toDouble() ?? 0.0;

    _rankings.clear();

    for (final r in gameOverModel.rankings) {
      final existingPlayer = players.cast<Player?>().firstWhere(
        (pl) => pl != null && (
          pl.id == r.id ||
          pl.userId == r.id ||
          pl.id == r.userId ||
          pl.userId == r.userId ||
          pl.id == 'p${r.id}' ||
          pl.id == 'p${r.userId}'
        ),
        orElse: () => null,
      );

      final finalPlayer = (existingPlayer != null)
          ? existingPlayer.copyWith(
              score: r.score,
              eliminated: r.eliminated,
            )
          : r;

      if (!_rankings.any((rk) => rk.id == finalPlayer.id)) {
        _rankings.add(finalPlayer);
      }
    }

    final winnerIdStr = gameOverModel.winnerId;
    _winner = _rankings.cast<Player?>().firstWhere(
      (pl) => pl != null && (
        pl.id == winnerIdStr ||
        pl.userId == winnerIdStr ||
        pl.id == 'p${winnerIdStr}'
      ),
      orElse: () => _rankings.isNotEmpty ? _rankings.first : null,
    );

    _phase = GamePhase.gameOver;
    _audio.stopBgMusic();
    _setState(OnlineProviderState.gameOver);
    debugPrint('🏆 GAME OVER | Winner: ${_winner?.name} | Amount: $_winningAmount');
  }

    // void _onPlayerLeft(dynamic data) {
    //   final map = _toMap(data);
    //   if (map == null) return;
    //   final String leftUserId = map['user_id']?.toString()
    //       ?? map['userId']?.toString()
    //       ?? '';
    //
    //   debugPrint('👋 playerLeft: userId=$leftUserId | data: $map');
    //
    //   if (!isGameStarted) {
    //     _onRoomUpdated(data);
    //     return;
    //   }
    //
    //   if (leftUserId.isNotEmpty) {
    //     _markPlayerEliminated(leftUserId);
    //   }
    // }
    void _onPlayerLeft(dynamic data) {
      final map = _toMap(data);
      if (map == null) return;

      // ✅ Find the player with is_left == 1 inside the players array
      final playersList = (map['players'] as List? ?? [])
          .cast<Map<String, dynamic>>();

      final leftPlayerMap = playersList.firstWhere(
            (p) => Player.parseBool(p['is_left']),
        orElse: () => {},
      );

      final String leftUserId = leftPlayerMap['user_id']?.toString() ?? '';

      debugPrint('👋 playerLeft: userId=$leftUserId | data: $map');

      if (!isGameStarted) {
        _onRoomUpdated(data);
        return;
      }

      if (leftUserId.isNotEmpty) {
        _markPlayerEliminated(leftUserId);
      }
    }

    void _onPlayerDisconnected(dynamic data) {
      final map    = _toMap(data); if (map == null) return;
      final userId = map['userId'] as String? ?? '';
      if (userId.isEmpty) return;

      _disconnectedUserIds.add(userId);
      _updatePlayerConnectionByUserId(userId, false);
      notifyListeners();
    }


    void _updatePlayerConnectionByUserId(String userId, bool connected) {
      if (_room == null) return;
      final updated = players.map((p) {
        if (p.id != userId) return p;
        return p.copyWith(isConnected: connected);
      }).toList();
      _room = _room!.copyWith(players: updated);
    }

    void _onPlayerReconnected(dynamic data) {
      final map    = _toMap(data); if (map == null) return;
      final userId = map['userId']?.toString() ?? map['user_id']?.toString() ?? map['playerId']?.toString() ?? '';

      _disconnectedUserIds.remove(userId);
      _updatePlayerConnectionByUserId(userId, true);

      final myUserId = globalUserProvider?.userId ?? '';
      if (userId == myUserId || map['status'] == 'playing' || _state == OnlineProviderState.loading || _state == OnlineProviderState.idle) {
        debugPrint('🔌 Self reconnected → full state sync');
        applyFullStateSync(map);
        return;
      }

      debugPrint('🔌 $userId reconnected');
      notifyListeners();
    }

    void _onPlayerEliminated(dynamic data) {
      final map = _toMap(data); if (map == null) return;
      final elimId = map['eliminatedPlayerId']?.toString() ??
                     map['playerId']?.toString() ??
                     map['user_id']?.toString() ?? '';

      debugPrint('🚨 [PLAYER ELIMINATED] ID: $elimId | Reason: ${map['reason']}');

      if (elimId.isNotEmpty) {
        _markPlayerEliminated(elimId);
      }

      if (elimId == localPlayer?.id || elimId == localPlayer?.userId) {
        _isLocalDisqualified = true;
        notifyListeners();
        return;
      }

      final isGameOver = map['isGameOver'] == true || map['activePlayersCount'] == 1;
      if (isGameOver) {
        _onRemoteGameOver(data);
      } else {
        _applyTurnChange(
          (map['currentPlayerIndex'] as num?)?.toInt() ?? _currentPlayerIndex,
          false,
          map,
        );
      }
    }

    void _onGameStateSync(dynamic data) {
      final map = _toMap(data); if (map == null) return;
      debugPrint('⚡ [GAME STATE SYNC] Applying full state sync from server...');
      applyFullStateSync(map);
    }

    void _onOpponentReconnected(dynamic data) {
      final map = _toMap(data); if (map == null) return;
      final pId = map['playerId']?.toString() ?? map['userId']?.toString() ?? '';
      if (pId.isNotEmpty) {
        _updatePlayerConnectionByUserId(pId, true);
        notifyListeners();
      }
    }


    // ════════════════════════════════════════════════════════════════
  // PLAYER LEAVE
  // ════════════════════════════════════════════════════════════════


  // void playerLeave() {
  //   if (_room == null) return;
  //   _socket.emit(SocketEvents.leaveRoom, {'roomCode': roomCode});
  //   _markPlayerEliminated(_socket.mySocketId ?? '');
  // }


    void leaveRoom(String? userId) {
      if (_room == null) return;

      // 1. Server ko inform karo
      _socket.emit(SocketEvents.leaveRoom, {
        SocketPayloadKeys.roomCode: roomCode,
        SocketPayloadKeys.playerId: userId,
      });

      if (isGameStarted && userId != null) {
        _markPlayerEliminated(userId);
      }
      _clearState();
    }

    // ════════════════════════════════════════════════════════════════
    // GAME ACTIONS — MY TURN ONLY
    // void _markPlayerEliminated(String targetUserId) {
    //   if (_room == null) return;
    //
    //   // ── sirf player.id (userId) se match ──
    //   final playerIdx = players.indexWhere((p) => p.id == targetUserId);
    //   if (playerIdx == -1) {
    //     debugPrint('⚠️ Eliminated: player not found for userId=$targetUserId');
    //     return;
    //   }
    //
    //   final player = players[playerIdx];
    //
    //   if (player.eliminated) {
    //     debugPrint('⚠️ Already eliminated: ${player.name}');
    //     return;
    //   }
    //
    //   debugPrint('💀 Eliminating: ${player.name} (userId=$targetUserId)');
    //
    //   // eliminated mark karo
    //   final updatedPlayers = players.asMap().entries.map((e) {
    //     if (e.key != playerIdx) return e.value;
    //     return e.value.copyWith(eliminated: true);
    //   }).toList();
    //   _room = _room!.copyWith(players: updatedPlayers);
    //
    //   // Rankings mein last rank pe dalo
    //   if (!_rankings.any((r) => r.id == player.id)) {
    //     _rankings.add(players[playerIdx]);
    //     debugPrint('📋 ${player.name} → rank ${_rankings.length}');
    //   }
    //
    //   // Agar uski turn thi → next player pe jaao
    //   if (currentPlayer?.id == targetUserId &&
    //       _phase != GamePhase.gameOver) {
    //     debugPrint('🔄 Eliminated player ki turn thi → endTurn');
    //     _endTurn();
    //     return;
    //   }
    //
    //   _checkWinnerAndEmit();
    //   notifyListeners();
    // }


    void _markPlayerEliminated(String targetUserId) {
      if (_room == null) return;

      final updatedPlayers = players.map((p) {
        if (p.id != targetUserId) return p;

        return p.copyWith(eliminated: true, );
      }).toList();

      _room = _room!.copyWith(players: updatedPlayers);

      if (currentPlayer?.id == targetUserId && _phase != GamePhase.gameOver) {
        debugPrint('🏃 Player ($targetUserId) left during turn. Switching turn...');
        _endTurn();
      }

      _checkWinnerAndEmit();
      notifyListeners();
    }



  // ════════════════════════════════════════════════════════════════
  // PUBLIC UI HELPERS
  // ════════════════════════════════════════════════════════════════

  bool canSelectPiece(Piece piece) {
      print("Shubham");
    if (!isMyTurn) return false;
      print("Shubham1");

      if (_phase != GamePhase.selectingPiece) return false;
      print("Shubham2");

      if (_isWaitingForAck) return false;
      print("Shubham3");

      if (piece.color != currentPlayer?.color) return false;
    return _canPieceMove(piece);
  }

  bool canPieceMove(Piece piece) => _canPieceMove(piece);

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
  // STATE HELPERS
  // ════════════════════════════════════════════════════════════════

  void _updatePiece(Piece piece, int newPos, int playerIdx) {
    final pieceIndex =
    GameHelper.findPieceIndex(piece: piece, player: players[playerIdx]);
    if (pieceIndex == null) return;
    final pieces = [...players[playerIdx].pieces];
    pieces[pieceIndex] = piece.copyWith(position: newPos, isCompleted: false);
    _setPlayer(playerIdx, players[playerIdx].copyWith(pieces: pieces));
  }

  Future<void> _animateHomeToStart(
      Piece piece, int startPos, int playerIdx) async
  {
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

  void _updatePieceState(int pIdx, int pieceIdx, Piece updated) {
    final pieces     = [...players[pIdx].pieces];
    pieces[pieceIdx] = updated;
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

  void _setPlayer(int playerIdx, Player updated) {
    if (_room == null) return;
    final list      = [...players];
    list[playerIdx] = updated;
    _room           = _room!.copyWith(players: list);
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
    _isWaitingForAck    = false;
    _phase              = GamePhase.waitingForDice;
    _rankings.clear();
    _winner             = null;
    movingPieceId       = null;
    _listenersRegistered = false;
    _disconnectedUserIds.clear();
    _audio.stopBgMusic();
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
    _listenersRegistered = false;
    _socket.offGameListeners();
    super.dispose();
  }
}