// ═════════════════════════════════════════════════════════════════════
// socket_models.dart — Event Helper Models Reusing Master Player/Piece
// ═════════════════════════════════════════════════════════════════════

import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';

class GameOverModel {
  final String roomCode;
  final String winnerId;
  final String reason;
  final List<Player> rankings;

  GameOverModel({
    required this.roomCode,
    required this.winnerId,
    required this.reason,
    required this.rankings,
  });

  factory GameOverModel.fromJson(Map<String, dynamic> json) {
    final rawRankings = json['rankings'] as List? ?? [];
    final parsedRankings = rawRankings
        .whereType<Map<String, dynamic>>()
        .map((e) => Player.fromMap(e))
        .toList();

    return GameOverModel(
      roomCode: json['roomCode']?.toString() ?? json['room_code']?.toString() ?? '',
      winnerId: json['winnerId']?.toString() ?? json['winner_id']?.toString() ?? json['winner']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      rankings: parsedRankings,
    );
  }
}

class TurnChangedModel {
  final String roomCode;
  final int currentPlayerIndex;
  final int turnTimer;
  final bool isExtraTurn;
  final String lastPlayerId;
  final int lastPlayerMissedTurns;

  TurnChangedModel({
    required this.roomCode,
    required this.currentPlayerIndex,
    required this.turnTimer,
    required this.isExtraTurn,
    required this.lastPlayerId,
    required this.lastPlayerMissedTurns,
  });

  factory TurnChangedModel.fromJson(Map<String, dynamic> json) {
    return TurnChangedModel(
      roomCode: json['roomCode']?.toString() ?? json['room_code']?.toString() ?? '',
      currentPlayerIndex: (json['currentPlayerIndex'] as num?)?.toInt() ?? (json['current_player_index'] as num?)?.toInt() ?? 0,
      turnTimer: (json['turn_timer'] as num?)?.toInt() ?? (json['turnTimerSeconds'] as num?)?.toInt() ?? 15,
      isExtraTurn: json['isExtraTurn'] == true || json['is_extra_turn'] == true,
      lastPlayerId: json['lastPlayerId']?.toString() ?? json['playerId']?.toString() ?? '',
      lastPlayerMissedTurns: (json['lastPlayerMissedTurns'] as num?)?.toInt() ?? 0,
    );
  }
}

class PieceMovedModel {
  final String roomCode;
  final String playerId;
  final String pieceId;
  final List<int> positions;
  final bool isHomeToStart;
  final int score;

  PieceMovedModel({
    required this.roomCode,
    required this.playerId,
    required this.pieceId,
    required this.positions,
    required this.isHomeToStart,
    required this.score,
  });

  factory PieceMovedModel.fromJson(Map<String, dynamic> json) {
    final rawPositions = json['positions'] as List? ?? [];
    final parsedPositions = rawPositions.map((e) => (e as num).toInt()).toList();

    return PieceMovedModel(
      roomCode: json['roomCode']?.toString() ?? json['room_code']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? json['user_id']?.toString() ?? '',
      pieceId: json['pieceId']?.toString() ?? json['piece_id']?.toString() ?? '',
      positions: parsedPositions,
      isHomeToStart: json['isHomeToStart'] == true || json['is_home_to_start'] == true,
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }
}
