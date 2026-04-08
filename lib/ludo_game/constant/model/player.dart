import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/bot_ai_service/bot_ai.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';
import 'piece.dart';






// class Player {
//   final String id;
//   final String name;
//   final PlayerColor color;
//   final PlayerType type;
//   final bool isLocalPlayer;
//   final List<Piece> pieces;
//
//   final bool eliminated;
//   final int score;
//
//   final BotDifficulty botDifficulty;
//
//   const Player({
//     required this.id,
//     required this.name,
//     required this.color,
//     required this.type,
//     required this.isLocalPlayer,
//     required this.pieces,
//     this.eliminated = false,
//     this.score = 0,
//
//     this.botDifficulty = BotDifficulty.medium,
//   });
//
//   /// ---------- FACTORY ----------
//   factory Player.create({
//     required String id,
//     required String name,
//     required PlayerColor color,
//     PlayerType type = PlayerType.human,
//     required bool isLocalPlayer,
//     BotDifficulty botDifficulty = BotDifficulty.medium,
//   }) {
//
//
//     final pieces = List.generate(4, (index) {
//       return Piece(
//         id: '${color.name}_piece_$index',
//         playerId: id,
//         color: color,
//         position: GameHelper.POSITION_HOME,
//         homeSlotIndex: index,
//         isCompleted: false,
//       );
//     });
//     return Player(
//       id: id,
//       name: name,
//       color: color,
//       type: type,
//       isLocalPlayer: isLocalPlayer,
//       pieces: pieces,
//       botDifficulty: botDifficulty,
//     );
//   }
//
//   /// ---------- PIECE GROUPS ----------
//   bool get isBot => type == PlayerType.bot;
//
//    bool get hasWon => pieces.where((p) => p.isCompleted).length == GameHelper.PIECES_PER_PLAYER;
//    bool get hasLeft => eliminated;
//
//   List<Piece> get homePieces => pieces.where((p) => p.isHome && !p.isCompleted).toList();
//   List<Piece> get activePieces =>
//       pieces.where((p) => !p.isCompleted).toList();
//   List<Piece> get boardPieces =>
//       pieces.where((p) => !p.isHome && !p.isCompleted).toList();
//   List<Piece> get completedPieces =>
//       pieces.where((p) => p.isCompleted).toList();
//   Color get uiColor => GameHelper.uiColorFromPlayerColor(color);
//
//
//   /// ---------- COPY ----------
//   Player copyWith({
//     String? id,
//     String? name,
//     PlayerColor? color,
//     PlayerType? type,
//     bool? isLocalPlayer,
//     List<Piece>? pieces,
//     bool? eliminated,
//     int? score,
//     BotDifficulty? botDifficulty,
//   }) {
//     return Player(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       color: color ?? this.color,
//       type: type ?? this.type,
//       isLocalPlayer: isLocalPlayer ?? this.isLocalPlayer,
//       pieces: pieces ?? this.pieces,
//       eliminated: eliminated ?? this.eliminated,
//       score: score ?? this.score,
//       botDifficulty: botDifficulty ?? this.botDifficulty,
//     );
//   }
//
//   @override
//   String toString() =>
//       'Player($name color:$color local:$isLocalPlayer)';
// }


/// ════════════════════════════════════════════════════════════════
/// PLAYER MODEL — offline + online dono handle karta hai

/// ════════════════════════════════════════════════════════════════
class Player {
  // ── CORE (offline + online dono) ─────────────────────────────
  final String id;
  final String name;
  final PlayerColor color;
  final PlayerType type;
  final bool isLocalPlayer;
  final List<Piece> pieces;
  final bool eliminated;
  final int score;
  final BotDifficulty botDifficulty;




  // ── 🌐 ONLINE ONLY (offline mein null/default rahega) ─────────
  /// Socket.io socket id
  final String? socketId;

  /// Player ready hai room mein?
  final bool isReady;

  /// Socket connected hai?
  final bool isConnected;

  /// Is player ne room create kiya?
  final bool isHost;

  /// Optional avatar URL
  final String? avatarUrl;

  /// Seat index room mein (0-3)
  final int? seatIndex;

  const Player({
    required this.id,
    required this.name,
    required this.color,
    required this.type,
    required this.isLocalPlayer,
    required this.pieces,
    this.eliminated = false,
    this.score = 0,
    this.botDifficulty = BotDifficulty.medium,
    // online — sab optional, offline mein touch nahi karna
    this.socketId,
    this.isReady = false,
    this.isConnected = true,
    this.isHost = false,
    this.avatarUrl,
    this.seatIndex,
  });

  // ══════════════════════════════════════════════════════════════
  // FACTORIES
  // ══════════════════════════════════════════════════════════════
  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value == '1' || value.toLowerCase() == 'true';
    }
    return false;
  }
  static String _parseString(dynamic value) {
    return value?.toString() ?? '';
  }
  /// Offline / bot player banao
  factory Player.create({
    required String id,
    required String name,
    required PlayerColor color,
    PlayerType type = PlayerType.human,
    required bool isLocalPlayer,
    BotDifficulty botDifficulty = BotDifficulty.medium,
  }) {
    return Player(
      id: id,
      name: name,
      color: color,
      type: type,
      isLocalPlayer: isLocalPlayer,
      botDifficulty: botDifficulty,
      pieces: _generatePieces(id, color),
    );
  }

  /// Online player banao (room join pe)
  factory Player.createOnline({
    required String id,
    required String name,
    required PlayerColor color,
    required String socketId,
    required bool isLocalPlayer,
    bool isHost = false,
    String? avatarUrl,
    int? seatIndex,
  }) {
    return Player(
      id: id,
      name: name,
      color: color,
      type: PlayerType.human, // online = always human
      isLocalPlayer: isLocalPlayer,
      pieces: _generatePieces(id, color),
      socketId: socketId,
      isHost: isHost,
      isReady: false,
      isConnected: true,
      avatarUrl: avatarUrl,
      seatIndex: seatIndex,
    );
  }

  /// Internal — pieces generate karo
  static List<Piece> _generatePieces(String playerId, PlayerColor color) {
    return List.generate(4, (index) {
      return Piece(
        id: '${color.name}_piece_$index',
        playerId: playerId,
        color: color,
        position: GameHelper.POSITION_HOME,
        homeSlotIndex: index,
        isCompleted: false,
      );
    });
  }

  // ══════════════════════════════════════════════════════════════
  // GETTERS
  // ══════════════════════════════════════════════════════════════

  bool get isBot => type == PlayerType.bot;
  bool get hasWon =>
      pieces.where((p) => p.isCompleted).length == GameHelper.PIECES_PER_PLAYER;
  bool get hasLeft => eliminated;

  List<Piece> get homePieces =>
      pieces.where((p) => p.isHome && !p.isCompleted).toList();
  List<Piece> get activePieces => pieces.where((p) => !p.isCompleted).toList();
  List<Piece> get boardPieces =>
      pieces.where((p) => !p.isHome && !p.isCompleted).toList();
  List<Piece> get completedPieces =>
      pieces.where((p) => p.isCompleted).toList();
  Color get uiColor => GameHelper.uiColorFromPlayerColor(color);

  // ══════════════════════════════════════════════════════════════
  // COPY WITH — ek hi copyWith, sab kuch handle karta hai
  // ══════════════════════════════════════════════════════════════

  Player copyWith({
    String? id,
    String? name,
    PlayerColor? color,
    PlayerType? type,
    bool? isLocalPlayer,
    List<Piece>? pieces,
    bool? eliminated,
    int? score,
    BotDifficulty? botDifficulty,
    // online
    String? socketId,
    bool? isReady,
    bool? isConnected,
    bool? isHost,
    String? avatarUrl,
    int? seatIndex,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      type: type ?? this.type,
      isLocalPlayer: isLocalPlayer ?? this.isLocalPlayer,
      pieces: pieces ?? this.pieces,
      eliminated: eliminated ?? this.eliminated,
      score: score ?? this.score,
      botDifficulty: botDifficulty ?? this.botDifficulty,
      // online
      socketId: socketId ?? this.socketId,
      isReady: isReady ?? this.isReady,
      isConnected: isConnected ?? this.isConnected,
      isHost: isHost ?? this.isHost,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      seatIndex: seatIndex ?? this.seatIndex,
    );
  }

  // ════════════════════════════════════════════════════════════
  // SERIALIZATION
  // SocketPayloadKeys use karo — direct strings nahi
  //
  // FLOW:
  //   Server → JSON → fromMap() → Player object → UI
  //   Player object → toMap() → JSON → Server
  //
// ═══════════════════════════════════════════════════════════
  Map<String, dynamic> toMap() => {
    SocketPayloadKeys.id:            id,
    SocketPayloadKeys.name:          name,
    SocketPayloadKeys.color:         color.name,
    SocketPayloadKeys.type:          type.name,
    SocketPayloadKeys.isLocalPlayer: isLocalPlayer,
    SocketPayloadKeys.pieces:        pieces.map((p) => p.toMap()).toList(),
    SocketPayloadKeys.eliminated:    eliminated,
    SocketPayloadKeys.score:         score,
    // online fields
    SocketPayloadKeys.socketId:      socketId,
    SocketPayloadKeys.isReady:       isReady,
    SocketPayloadKeys.isConnected:   isConnected,
    SocketPayloadKeys.isHost:        isHost,
    SocketPayloadKeys.avatarUrl:     avatarUrl,
    SocketPayloadKeys.seatIndex:     seatIndex,
  };

  factory Player.fromMap(Map<String, dynamic> map,{
    String? mySocketId,
    String? hostSocketId,
  }) {

    final socketId = map[SocketPayloadKeys.socketId]?.toString();

    // isLocalPlayer: server se aata hai ya socketId se determine karo
    final isLocalPlayer = map[SocketPayloadKeys.isLocalPlayer] as bool?
        ?? (mySocketId != null && socketId == mySocketId);

    // isHost: server se aata hai ya hostSocketId se determine karo
    final isHost = _parseBool(map[SocketPayloadKeys.isHost]);
    final isReady  = _parseBool(map[SocketPayloadKeys.isReady]);
    // (hostSocketId != null && socketId == hostSocketId);

    return Player(
      id: map[SocketPayloadKeys.id]?.toString()  ??"",
      name: map[SocketPayloadKeys.name]?.toString() ??"",
      color: PlayerColor.values.firstWhere(
            (e) => e.name == map[SocketPayloadKeys.color]?.toString(),
        orElse: () => PlayerColor.red,
      ),
      type:          PlayerType.values.firstWhere(
              (e) => e.name == map[SocketPayloadKeys.type],
          orElse: () => PlayerType.human),
      isLocalPlayer: isLocalPlayer,
      pieces:        (map[SocketPayloadKeys.pieces] as List)
          .map((p) => Piece.fromMap(p as Map<String, dynamic>))
          .toList(),
      eliminated:    map[SocketPayloadKeys.eliminated]  as bool?   ?? false,
      score:         map[SocketPayloadKeys.score]        as int?    ?? 0,
      botDifficulty: BotDifficulty.values.firstWhere(
              (e) => e.name == (map['botDifficulty'] ?? 'medium'),
          orElse: () => BotDifficulty.medium),
      // online
      socketId: socketId,
      isReady:       map[SocketPayloadKeys.isReady]      as bool?   ?? false,
      isConnected:   map[SocketPayloadKeys.isConnected]  as bool?   ?? true,
      isHost: isHost,
      avatarUrl:     map[SocketPayloadKeys.avatarUrl]    as String?,
      seatIndex:     map[SocketPayloadKeys.seatIndex]    as int?,
    );
  }

  @override
  String toString() =>
      'Player($name color:$color local:$isLocalPlayer socket:$socketId)';
}