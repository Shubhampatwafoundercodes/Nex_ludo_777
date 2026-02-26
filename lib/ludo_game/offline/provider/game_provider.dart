import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/board/board_structure.dart';
import 'package:ludo_game/ludo_game/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/model/piece.dart';
import 'package:ludo_game/ludo_game/model/player.dart';


/// ---------------- GAME PHASE ----------------
enum GamePhase {
  waitingForDice,
  diceRolling,
  selectingPiece,
  movingPiece,
  turnChange,
  gameOver,
}

/// ---------------- GAME PROVIDER ----------------
class OfflineGameProvider extends ChangeNotifier {
  /// PLAYERS
  List<Player>? _players;
  List<Player> get players => _players ?? [];

  bool get isGameStarted => _players != null && _players!.isNotEmpty;

  /// TURN
  int _currentPlayerIndex = 0;

  Player? get currentPlayer =>
      isGameStarted ? _players![_currentPlayerIndex] : null;

  /// DICE
  int _diceValue = 1;
  int get diceValue => _diceValue;

  /// GAME STATE
  GamePhase _phase = GamePhase.waitingForDice;
  GamePhase get phase => _phase;

  /// WINNER
  Player? _winner;
  Player? get winner => _winner;

  /// 🔥 RANKINGS - order mein store hoge jaise win hoge
  final List<Player> _rankings = [];
  List<Player> get rankings => _rankings;
  /// 🔥 Last player (loser)
  Player? get loser {
    if (_phase != GamePhase.gameOver) return null;
    // Last player jo rankings mein nahi hai
    return _players?.firstWhere((p) => !_rankings.any((r) => r.id == p.id), orElse: () => _players!.last);
  }

  final Random _random = Random();

  /// comes time how many 6 comes
  int _consecutiveSixes = 0;


  bool _killThisTurn = false;


  // ---------------- START GAME ----------------

  static const List<PlayerColor> _boardTurnOrder = [
    PlayerColor.blue,
    PlayerColor.red,
    PlayerColor.green,
    PlayerColor.yellow,
  ];

  void startGame(List<Player> players) {
    if (!GameHelper.isValidPlayerCount(players.length)) {
      debugPrint('❌ Invalid player count: ${players.length}');
      return;
    }

    players.sort((a, b) {
      final indexA = _boardTurnOrder.indexOf(a.color);
      final indexB = _boardTurnOrder.indexOf(b.color);
      return indexA.compareTo(indexB);
    });

    _players = players;

    _currentPlayerIndex = 0;

    _diceValue = 1;
    _consecutiveSixes = 0;
    _killThisTurn = false;
    _rankings.clear();

    _phase = GamePhase.waitingForDice;
    _winner = null;

    DebugHelper.printGameState(
      players: _players!,
      currentPlayer: currentPlayer,
      diceValue: _diceValue,
      phase: _phase.toString(),
    );

    notifyListeners();
  }

  /// Reset the game

  void resetGame() {
    if (!isGameStarted) return;

    final playerColors = _players!.map((p) => p.color).toList();
    final newPlayers = playerColors.asMap().entries.map((entry) {
      return Player.create(
        id: 'p${entry.key + 1}',
        name: 'Player ${entry.key + 1}',
        color: entry.value,
        isLocalPlayer: entry.key == 0,
      );
    }).toList();

    startGame(newPlayers);
  }

  // ---------------- DICE ROLL ----------------
  void rollDice() {
    if (!isGameStarted) return;
    if (_phase != GamePhase.waitingForDice) return;
    final random = Random();

    // 🎲 DICE LOGIC
    if (_consecutiveSixes >= 2) {
      _diceValue = random.nextInt(5) + 1; // 1 to 5
      debugPrint('🎲 ${currentPlayer?.name} rolled (6 blocked): $_diceValue');
    } else {
      _diceValue = random.nextInt(6) + 1; // 1 to 6
      debugPrint('🎲 ${currentPlayer?.name} rolled: $_diceValue');
    }

    if (_diceValue == GameHelper.DICE_VALUE_TO_START) {
      _consecutiveSixes++;
    } else {
      _consecutiveSixes = 0;
    }
    // _diceValue=2;
    debugPrint('🎲 ${currentPlayer?.name} rolled: $_diceValue');

       _phase = GamePhase.diceRolling;
       notifyListeners();
  }

  Future<void> onDiceAnimationComplete() async {
    if (_phase != GamePhase.diceRolling) return;

    // 🔍 Now check valid move AFTER animation
    if (!_hasAnyValidMove()) {
      await Future.delayed(Duration(milliseconds: 800));
      debugPrint('📵 No valid moves → auto skip turn');
      _endTurn();
      return;
    }

    _phase = GamePhase.selectingPiece;
    notifyListeners();
  }
  // ---------------- CHECK VALID MOVE ----------------
  bool _hasAnyValidMove() {
    if (!isGameStarted || currentPlayer == null) return false;
    for (final piece in currentPlayer!.pieces) {
      if (_canPieceMove(piece)) return true;
    }
    return false;
  }

  bool _canPieceMove(Piece piece) {
    if (!piece.canMove) return false;


    /// HOME → only on 6
    if (piece.isHome) {
      return _diceValue == GameHelper.DICE_VALUE_TO_START;
    }
    final area = GameHelper.homeAreaFromColor(piece.color);


    /// 🔥 CHECK REAL NEXT POSITION
    final nextPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: _diceValue,
    );

    /// ❌ SAME POSITION = INVALID (overshoot / pass issue)
    if (nextPos == piece.position) return false;
    if (GameHelper.hasOpponentBlockAt(
      position: nextPos,
      currentPlayer: currentPlayer!,
      allPlayers: _players!,
    )) {
      return false;
    }

    return true;
  }

  Future<void> movePiece(Piece piece) async {
    if (_phase != GamePhase.selectingPiece) return;
    if (currentPlayer == null) return;
    if (!_canPieceMove(piece)) return;

    _killThisTurn = false;
    _phase = GamePhase.movingPiece;
    notifyListeners();

    final area = GameHelper.homeAreaFromColor(piece.color);

    final oldPosition = piece.position;

    debugPrint("🎲 Dice: $_diceValue");
    debugPrint("🚀 START MOVE: ${piece.id} from $oldPosition");

    /// 🟢 CASE 1: PIECE IS IN HOME
    if (piece.isHome) {
      final startPos = BoardStructure.getStartingPosition(area)!;

      debugPrint("🏠 Home → StartPos: $startPos");

      _updatePiece(piece, startPos);
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 200));

      _phase = GamePhase.waitingForDice;
      notifyListeners();
      return;
    }

    int steps = _diceValue;
    int currentPos = piece.position;

    for (int i = 0; i < steps; i++) {
      final nextPos = MovementHelper.calculateNextPosition(
        area: area,
        currentPos: currentPos,
        dice: 1,
      );

      debugPrint(
          "➡️ Step ${i + 1}: $currentPos → $nextPos");

      if (nextPos == currentPos) {
        debugPrint("⛔ Movement blocked / overshoot");
        break;
      }

      currentPos = nextPos;

      _updatePiece(piece, currentPos);
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 260));
    }

    debugPrint("🏁 FINAL POSITION: $currentPos");

    /// 🟢 FINISH CHECK
    if (GameHelper.isFinishedPosition(currentPos)) {
      debugPrint("🎉 PIECE FINISHED");

      _completePiece(piece);
      notifyListeners();

      _checkWinner();
      if (_phase == GamePhase.gameOver) return;

      _phase = GamePhase.waitingForDice;
      notifyListeners();
      return;
    }

    /// 🔴 KILL CHECK
    _killThisTurn = await _handleKill(currentPos);

    /// 🎯 TURN DECISION
    if (_diceValue == GameHelper.DICE_VALUE_TO_START || _killThisTurn) {
      debugPrint("🔁 Extra Turn");
      _phase = GamePhase.waitingForDice;
    } else {
      debugPrint("🔄 End Turn");
      _endTurn();
    }

    notifyListeners();
  }

  void _completePiece(Piece piece) {
    final pieceIndex = GameHelper.findPieceIndex(
      piece: piece,
      player: currentPlayer!,
    );

    if (pieceIndex == null) return;

    final updated = piece.copyWith(
      position: GameHelper.POSITION_FINISHED,
      isCompleted: true,
    );

    final pieces = [...currentPlayer!.pieces];
    pieces[pieceIndex] = updated;

    // final newScore = ScoreHelper.calculatePlayerScore(
    //   currentPlayer!.copyWith(pieces: pieces),
    // );

    _players![_currentPlayerIndex] = currentPlayer!.copyWith(
      pieces: pieces,
      // score: newScore,
    );
    _checkWinner();
  }

  // ---------------- UPDATE PIECE ----------------
  /// Update piece position
  void _updatePiece(Piece piece, int newPosition) {
    final pieceIndex = GameHelper.findPieceIndex(
      piece: piece,
      player: currentPlayer!,
    );

    if (pieceIndex == null) return;

    // final updated = piece.moveTo(newPosition);

    final updated = piece.copyWith(
      position: newPosition,
      isCompleted: false,
      // lastMoved: DateTime.now(),
    );
    final updatedPieces = [...currentPlayer!.pieces];
    updatedPieces[pieceIndex] = updated;

    _players![_currentPlayerIndex] = currentPlayer!.copyWith(
      pieces: updatedPieces,
    );
  }


  Future<bool> _handleKill(int position) async {
    final pieceToKill = KillHelper.getPieceToKill(
      position: position,
      currentPlayer: currentPlayer!,
      allPlayers: _players!,
    );

    if (pieceToKill == null) return false;

    final playerIndex = GameHelper.findPlayerIndexByPiece(
      piece: pieceToKill,
      players: _players!,
    );

    if (playerIndex == null) return false;

    await _animateKillAndSendHome(pieceToKill, playerIndex);
    debugPrint('💀 Kill detected → extra turn');
    return true;

  }


  /// Send a piece back to home (when killed)
  Future<void> _animateKillAndSendHome(
      Piece piece,
      int playerIndex,
      ) async
  {
    final player = _players![playerIndex];
    final pieceIndex = GameHelper.findPieceIndex(piece: piece, player: player);
    if (pieceIndex == null) return;

    final area = GameHelper.homeAreaFromColor(piece.color);
    final reversePath = MovementHelper.getReversePathToStart(
      area: area,
      currentPos: piece.position,
    );

    if (reversePath.isEmpty) {
      _sendPieceHome(playerIndex, pieceIndex);
      return;
    }

    _updatePieceState(
      playerIndex,
      pieceIndex,
      piece.copyWith(isBeingKilled: true),
    );
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 16));

    for (final pos in reversePath) {
      _updatePieceState(
        playerIndex,
        pieceIndex,
        _players![playerIndex].pieces[pieceIndex].copyWith(
          position: pos,
          isBeingKilled: true,
        ),
      );
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 40));
    }

    _sendPieceHome(playerIndex, pieceIndex);
  }

  void _sendPieceHome(int playerIndex, int pieceIndex) {
    _updatePieceState(
      playerIndex,
      pieceIndex,
      _players![playerIndex].pieces[pieceIndex].copyWith(
        position: GameHelper.POSITION_HOME,
        isBeingKilled: false,
      ),
    );
    notifyListeners();
  }
// Helper method for clean state updates

  void _updatePieceState(int pIdx, int pieceIdx, Piece updatedPiece) {
    final pieces = [..._players![pIdx].pieces];
    pieces[pieceIdx] = updatedPiece;
    _players![pIdx] = _players![pIdx].copyWith(pieces: pieces);
  }


  // void _sendPieceHome(int playerIndex, int pieceIndex) {
  //
  //   final piece = _players![playerIndex].pieces[pieceIndex];
  //
  //   _updatePieceState(
  //     playerIndex,
  //     pieceIndex,
  //     piece.copyWith(
  //       position: GameHelper.POSITION_HOME,
  //       isBeingKilled: false,
  //     ),
  //   );
  //
  //   notifyListeners();
  //
  //   debugPrint('💀 ${piece.id} sent to home');
  // }
  // ---------------- END TURN ----------------
  /// End current turn and move to next player
  // void _endTurn() {
  //   _diceValue = 0;
  //   _consecutiveSixes = 0;
  //   _killThisTurn = false;
  //
  //   // Next active player (skip won)
  //   int attempts = 0;
  //   do {
  //     _currentPlayerIndex = (_currentPlayerIndex + 1) % _players!.length;
  //     attempts++;
  //   } while (_players![_currentPlayerIndex].hasWon && attempts < _players!.length);
  //
  //   _phase = GamePhase.waitingForDice;
  //   debugPrint('🔄 Turn → ${currentPlayer?.name}');
  //   notifyListeners();
  // }
  void _endTurn() {
    _diceValue = 0;
    _consecutiveSixes = 0;
    _killThisTurn = false;

    if (_players == null || _players!.isEmpty) return;

    final currentColor = currentPlayer!.color;
    int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);

    int safety = 0;

    while (true) {
      nextIndexInBoard =
          (nextIndexInBoard + 1) % _boardTurnOrder.length;

      final nextColor = _boardTurnOrder[nextIndexInBoard];

      final nextPlayer = _players!
          .where((p) => p.color == nextColor)
          .toList();

      if (nextPlayer.isNotEmpty) {
        final candidate = nextPlayer.first;

        // 🔥 SKIP WON OR LEFT
        if (!candidate.hasWon && !candidate.hasLeft) {
          _currentPlayerIndex =
              _players!.indexOf(candidate);
          break;
        }
      }

      safety++;
      if (safety > 4) break;
    }

    _phase = GamePhase.waitingForDice;

    debugPrint('🔄 Turn → ${currentPlayer?.name}');
    notifyListeners();
  }
  // void _endTurn() {
  //   _diceValue = 0;
  //   _consecutiveSixes = 0;
  //   _killThisTurn = false;
  //
  //   if (_players == null || _players!.isEmpty) return;
  //
  //   final currentColor = currentPlayer!.color;
  //
  //   int nextIndexInBoard = _boardTurnOrder.indexOf(currentColor);
  //
  //   while (true) {
  //     nextIndexInBoard =
  //         (nextIndexInBoard + 1) % _boardTurnOrder.length;
  //
  //     final nextColor = _boardTurnOrder[nextIndexInBoard];
  //
  //     final nextPlayer = _players!
  //         .where((p) => p.color == nextColor)
  //         .toList();
  //
  //     if (nextPlayer.isNotEmpty && !nextPlayer.first.hasWon) {
  //       _currentPlayerIndex =
  //           _players!.indexOf(nextPlayer.first);
  //       break;
  //     }
  //   }
  //
  //   _phase = GamePhase.waitingForDice;
  //
  //   debugPrint('🔄 Turn → ${currentPlayer?.name}');
  //   notifyListeners();
  // }

  // ---------------- WIN CHECK ----------------

  void _checkWinner() {
    if (_players == null) return;

    // 🔥 Active players = not won + not left
    final activePlayers = _players!
        .where((p) => !p.hasWon && !p.hasLeft)
        .toList();

    // 🔥 If only 1 active player left → AUTO WIN
    if (activePlayers.length == 1) {
      final winner = activePlayers.first;

      if (!_rankings.any((r) => r.id == winner.id)) {
        _rankings.add(winner);
      }

      _winner = winner;
      _phase = GamePhase.gameOver;

      debugPrint('🏆 AUTO WIN: ${winner.name}');
      notifyListeners();
      return;
    }

    // 🔥 Normal win case (piece completion)
    if (currentPlayer != null &&
        currentPlayer!.hasWon &&
        !_rankings.any((r) => r.id == currentPlayer!.id)) {

      _rankings.add(currentPlayer!);
      debugPrint('🏆 Rank ${_rankings.length}: ${currentPlayer!.name}');
    }

    // 🔥 If only 1 non-winner left → game over
    final remaining =
    _players!.where((p) => !p.hasWon && !p.hasLeft).toList();

    if (remaining.length <= 1) {
      _phase = GamePhase.gameOver;
      notifyListeners();
      return;
    }
  }
  void playerLeave(PlayerColor color) {
    if (!isGameStarted) return;

    final index =
    _players!.indexWhere((p) => p.color == color);

    if (index == -1) return;

    final player = _players![index];

    if (player.hasLeft) return;

    _players![index] = player.copyWith(eliminated: true);

    debugPrint('🚪 ${player.name} LEFT');

    // 🔥 Check winner using same engine
    _checkWinner();

    // 🔥 If current player left → move turn
    if (_currentPlayerIndex == index &&
        _phase != GamePhase.gameOver) {
      _endTurn();
    }

    notifyListeners();
  }



  /// 🔥 Check if player has won (for UI)
  bool hasPlayerWon(PlayerColor color) {
    final player = _players?.firstWhere((p) => p.color == color, orElse: () => Player.create(
        id: '', name: '', color: color, isLocalPlayer: false));
    return player?.hasWon ?? false;
  }

  /// 🔥 Get rank number for a player (1-based), null if not won yet
  int? getRankOf(PlayerColor color) {
    for (int i = 0; i < _rankings.length; i++) {
      if (_rankings[i].color == color) return i + 1;
    }
    return null;
  }

  /// Get game progress (0.0 to 1.0)
  double getGameProgress() {
    return GameHelper.  calculateGameProgress(_players ?? []);
  }

  /// Get player rankings
  List<Player> getPlayerRankings() {
    return GameHelper.getPlayerRankings(_players ?? []);
  }

  /// Get leading player
  Player? getLeadingPlayer() {
    return ScoreHelper.getLeadingPlayer(_players ?? []);
  }

  /// Get all pieces at a position
  List<Piece> getPiecesAtPosition(int position) {
    return GameHelper.getPiecesAtPosition(
      position: position,
      players: _players ?? [],
    );
  }

  /// Check if piece is at risk
  bool isPieceAtRisk(Piece piece) {
    if (currentPlayer == null) return false;

    return KillHelper.isPieceAtRisk(
      piece: piece,
      currentPlayer: currentPlayer!,
      allPlayers: _players ?? [],
    );
  }
}
