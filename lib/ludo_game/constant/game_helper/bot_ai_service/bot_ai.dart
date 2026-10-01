

import 'dart:math';
import 'package:ludo_game/ludo_game/constant/board/board_structure.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';


/// Bot AI difficulty levels
enum BotDifficulty {
  easy,
  medium,
  hard,
}

/// Bot AI service for making intelligent moves
class BotAI {
  final Random _random = Random();
  final BotDifficulty difficulty;

  BotAI({this.difficulty = BotDifficulty.medium});

  /// Select the best piece to move based on current game state
  Piece? selectPieceToMove({
    required List<Piece> validPieces,
    required int diceValue,
    required List<Player> allPlayers,
    required Player currentPlayer,
  }) {
    if (validPieces.isEmpty) return null;

    switch (difficulty) {
      case BotDifficulty.easy:
        return _selectRandomPiece(validPieces);
      case BotDifficulty.medium:
        return _selectMediumPiece(
          validPieces,
          diceValue,
          allPlayers,
          currentPlayer,
        );
      case BotDifficulty.hard:
        return _selectHardPiece(
          validPieces,
          diceValue,
          allPlayers,
          currentPlayer,
        );
    }
  }

  // ==================== EASY BOT ====================

  /// Easy bot: Randomly selects any valid piece
  Piece _selectRandomPiece(List<Piece> validPieces) {
    return validPieces[_random.nextInt(validPieces.length)];
  }

  // ==================== MEDIUM BOT ====================

  /// Medium bot: Uses basic strategy with priority
  Piece _selectMediumPiece(
      List<Piece> validPieces,
      int diceValue,
      List<Player> allPlayers,
      Player currentPlayer,
      ) {
    // Priority 1: Kill opponent piece if possible (Katne wala)
    final canKill = validPieces.where((p) =>
        _canKillOpponent(p, diceValue, allPlayers, currentPlayer)
    ).toList();
    if (canKill.isNotEmpty) {
      return canKill.first;
    }

    // Priority 2: Complete a piece if possible (Pass hone wala)
    final canFinish = validPieces.where((p) => _canFinishPiece(p, diceValue)).toList();
    if (canFinish.isNotEmpty) {
      return canFinish.first;
    }

    // Priority 3: Move piece out of home on 6
    if (diceValue == 6) {
      final homePieces = validPieces.where((p) => p.isHome).toList();
      if (homePieces.isNotEmpty) {
        return homePieces.first;
      }
    }
    
    // Priority 4: Save piece at risk
    final atRisk = validPieces.where((p) => 
        KillHelper.isPieceAtRisk(piece: p, currentPlayer: currentPlayer, allPlayers: allPlayers)
    ).toList();
    if (atRisk.isNotEmpty) {
      return atRisk.first;
    }

    // Priority 5: Move piece furthest from home (Progress)
    validPieces.sort((a, b) => b.position.compareTo(a.position));
    return validPieces.first;
  }

  // ==================== HARD BOT ====================

  /// Hard bot: Uses advanced strategy with scoring
  Piece _selectHardPiece(
      List<Piece> validPieces,
      int diceValue,
      List<Player> allPlayers,
      Player currentPlayer,
      ) {
    final scoredPieces = validPieces.map((piece) {
      final score = _calculateMoveScore(
        piece,
        diceValue,
        allPlayers,
        currentPlayer,
      );
      return MapEntry(piece, score);
    }).toList();

    // Sort by score (highest first)
    scoredPieces.sort((a, b) => b.value.compareTo(a.value));

    return scoredPieces.first.key;
  }

  /// Calculate a score for moving a specific piece
  double _calculateMoveScore(
      Piece piece,
      int diceValue,
      List<Player> allPlayers,
      Player currentPlayer,
      ) {
    double score = 0.0;

    // 1. Priority: Kill opponent (90 points) - Most satisfying for bots
    if (_canKillOpponent(piece, diceValue, allPlayers, currentPlayer)) {
      score += 90.0;
    }

    // 2. Priority: Finish piece (80 points)
    if (_canFinishPiece(piece, diceValue)) {
      score += 80.0;
    }

    // 3. Priority: Get piece out of home (70 points)
    if (piece.isHome && diceValue == 6) {
      score += 70.0;
    }
    
    // 4. Priority: Move to safe square (50 points)
    if (_willBeOnSafeSquare(piece, diceValue, currentPlayer)) {
      score += 50.0;
    }

    // 5. Priority: Save piece at risk (60 points)
    // If piece is currently at risk, moving it is better
    if (KillHelper.isPieceAtRisk(piece: piece, currentPlayer: currentPlayer, allPlayers: allPlayers)) {
      score += 60.0;
    }

    // 6. Progress towards finish (0-40 points based on position)
    if (!piece.isHome) {
      final progressScore = _calculateProgressScore(piece, currentPlayer);
      score += progressScore;
    }

    // Penalty: Moving to a position where piece will be at risk (-40 points)
    // We need to calculate if the NEW position is risky
    final nextPos = _calculateNewPosition(piece, diceValue, currentPlayer);
    if (!GameHelper.isSafePosition(nextPos)) {
       // Simple check: are any opponents behind?
       for (final player in allPlayers) {
         if (player.id == currentPlayer.id) continue;
         for (final op in player.pieces) {
           if (op.isOnBoard) {
             // simplified distance check
             final dist = (nextPos - op.position);
             if (dist > 0 && dist <= 6) score -= 40.0;
           }
         }
       }
    }

    // Small randomness to make bot feel more human
    score += _random.nextDouble() * 10.0;

    return score;
  }

  // ==================== HELPER METHODS ====================

  /// Check if a piece can finish in this move
  bool _canFinishPiece(Piece piece, int diceValue) {
    if (piece.isHome || piece.isCompleted) return false;
    
    final area = GameHelper.homeAreaFromColor(piece.color);
    final nextPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );
    
    return nextPos == GameHelper.POSITION_FINISHED;
  }

  /// Check if moving this piece will kill an opponent
  bool _canKillOpponent(
      Piece piece,
      int diceValue,
      List<Player> allPlayers,
      Player currentPlayer,
      ) {
    final area = GameHelper.homeAreaFromColor(piece.color);
    final nextPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );

    if (nextPos == piece.position || nextPos < 0) return false;

    return KillHelper.canKillAtPosition(
      position: nextPos,
      currentPlayer: currentPlayer,
      allPlayers: allPlayers,
    );
  }

  /// Check if piece will be on a safe square after move
  bool _willBeOnSafeSquare(Piece piece, int diceValue, Player currentPlayer) {
    final area = GameHelper.homeAreaFromColor(piece.color);
    final nextPos = MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );
    
    return GameHelper.isSafePosition(nextPos);
  }

  /// Check if piece is at risk of being killed
  bool _isAtRiskOfBeingKilled(
      Piece piece,
      int diceValue,
      List<Player> allPlayers,
      Player currentPlayer,
      ) {
    return KillHelper.isPieceAtRisk(
      piece: piece,
      currentPlayer: currentPlayer,
      allPlayers: allPlayers,
    );
  }

  /// Calculate progress score (0-30) based on how far piece has progressed
  double _calculateProgressScore(Piece piece, Player currentPlayer) {
    if (piece.isHome) return 0.0;

    final area = GameHelper.homeAreaFromColor(currentPlayer.color);
    final movementPath = BoardStructure.getMovementPath(area);
    final homePath = BoardStructure.getHomePath(area);

    // On home path (closer to finish)
    if (homePath.contains(piece.position)) {
      final index = homePath.indexOf(piece.position);
      return 40.0 + (index / homePath.length) * 10.0; // Higher weight for home path
    }

    // On movement path
    if (movementPath.contains(piece.position)) {
      final index = movementPath.indexOf(piece.position);
      return (index / movementPath.length) * 30.0;
    }

    return 0.0;
  }

  /// Calculate new position after move
  int _calculateNewPosition(Piece piece, int diceValue, Player currentPlayer) {
    final area = GameHelper.homeAreaFromColor(currentPlayer.color);
    return MovementHelper.calculateNextPosition(
      area: area,
      currentPos: piece.position,
      dice: diceValue,
    );
  }

  /// Get home area from player color
  // HomeArea _homeAreaFromColor(PlayerColor color) {
  //   switch (color) {
  //     case PlayerColor.red:
  //       return HomeArea.red;
  //     case PlayerColor.green:
  //       return HomeArea.green;
  //     case PlayerColor.blue:
  //       return HomeArea.blue;
  //     case PlayerColor.yellow:
  //       return HomeArea.yellow;
  //   }
  // }
}