

import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
// ignore: unused_import
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';

import '../board/board_structure.dart';

class Piece {
  final String id;
  final String playerId;
  final PlayerColor color;
  final bool isBeingKilled;
  final List<int>? movementPath;
  final bool isKillAnimation;
  final List<int>? killPath;

  /// -1 = home
  /// >=0 = board position (BoardStructure based)
  final int position; // -1=home, -2=finished, >=0=board
  final int homeSlotIndex; // 0, 1, 2, or 3 - which slot in home area
  final bool isCompleted;
  final DateTime? lastMoved;

  const Piece({
    required this.id,
    required this.playerId,
    required this.color,
    required this.homeSlotIndex,
    this.position = -1,
    this.isCompleted = false,
    this.isBeingKilled = false,
    this.lastMoved,
    this.movementPath,
    this.isKillAnimation = false,
    this.killPath,

  });

  /// ---------- STATES ----------
  bool get isHome => position == GameHelper.POSITION_HOME;

  bool get isOnBoard => position >= 0 && !isCompleted;

  bool get isFinished => position == GameHelper.POSITION_FINISHED;

  bool get isSafe => BoardStructure.commonStops.contains(position) ||
          BoardStructure.isStartingPosition(position);

  bool get canMove => !isCompleted;

  /// ---------- MOVES ----------


  Piece moveTo(int newPosition) {
    return copyWith(
      position: newPosition,
      lastMoved: DateTime.now(),
    );
  }

  Piece sendHome() => copyWith(position: GameHelper.POSITION_HOME, lastMoved: DateTime.now());

  Piece complete() {
    return copyWith(
      isCompleted: true,
      lastMoved: DateTime.now(),
    );
  }

  /// 🔥 ONLY FOR UI
  int get displayPositionPassingPieces {
    if (isFinished) {
      final area = GameHelper.homeAreaFromColor(color);
      return BoardStructure.passingPoints[area]!;
    }
    return position;
  }


  Piece finish() => copyWith(position: GameHelper.POSITION_FINISHED, isCompleted: true);

  /// ---------- COPY ----------
  Piece copyWith({
    String? id,
    String? playerId,
    PlayerColor? color,
    int? position,
    int? homeSlotIndex,
    bool? isCompleted,
    DateTime? lastMoved,
    bool? isBeingKilled,
    List<int>? killPath,


  }) {
    return Piece(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      color: color ?? this.color,
      position: position ?? this.position,
      homeSlotIndex: homeSlotIndex??this.homeSlotIndex, // Keep same slot
      isCompleted: isCompleted ?? this.isCompleted,
      lastMoved: lastMoved ?? this.lastMoved,
      isBeingKilled: isBeingKilled ?? this.isBeingKilled,
      killPath: killPath,


    );
  }

  /// ---------- OPTIONAL (FUTURE FIREBASE) ----------
  Map<String, dynamic> toMap() => {
    SocketPayloadKeys.id:           id,
    SocketPayloadKeys.playerId:     playerId,
    SocketPayloadKeys.color:        color.name,
    SocketPayloadKeys.position:     position,
    SocketPayloadKeys.isCompleted:  isCompleted,
    SocketPayloadKeys.homeSlotIndex: homeSlotIndex,
    // isBeingKilled, lastMoved — server ko nahi bhejna (UI only)
  };

  factory Piece.fromMap(Map<String, dynamic> map) {
    return Piece(
      id:            map[SocketPayloadKeys.id]            as String,
      playerId:      map[SocketPayloadKeys.playerId]      as String,
      color:         PlayerColor.values.firstWhere(
              (e) => e.name == map[SocketPayloadKeys.color]),
      position:      map[SocketPayloadKeys.position]      as int,
      isCompleted:   map[SocketPayloadKeys.isCompleted]   as bool,
      homeSlotIndex: map[SocketPayloadKeys.homeSlotIndex] as int,
    );
  }

  @override
  String toString() =>
      'Piece(id:$id color:$color pos:$position done:$isCompleted)';
}
