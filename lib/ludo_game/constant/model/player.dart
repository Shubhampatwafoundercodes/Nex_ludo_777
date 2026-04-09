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
  final String id;
  final String? userId;
  final String name;
  final PlayerColor color;
  final PlayerType type;
  final bool isLocalPlayer;
  final List<Piece> pieces;
  final bool eliminated;
  final int score;
  final BotDifficulty botDifficulty;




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
    this.socketId,
    this.isReady = false,
    this.isConnected = true,
    this.isHost = false,
    this.avatarUrl,
    this.seatIndex,
    this.userId
  });

  // ══════════════════════════════════════════════════════════════
  // FACTORIES
  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value == '1' || value.toLowerCase() == 'true';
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
    required String myUserId,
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
        isReady: isHost ? true : false,
      isConnected: true,
      avatarUrl: avatarUrl,
      seatIndex: seatIndex,
      userId: myUserId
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
  String get readyLabel {
    if (isHost) return 'Host';
    if (isReady) return 'Ready';
    return 'Waiting';
  }

  bool get showReadyBadge => isHost || isReady;

  Player copyWith({
    String? id,
    String? userId,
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
      userId: userId ?? this.userId,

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
    "user_id":                       userId,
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
    // Agar botDifficulty bhi server ko bhejna hai:
    "botDifficulty":                 botDifficulty.name,
  };
  // factory Player.fromMap(Map<String, dynamic> map,{
  //   String? mySocketId,
  //   String? hostSocketId,
  // }) {
  //
  //
  //   final id = map['id']?.toString()
  //       ?? map[SocketPayloadKeys.id]?.toString()
  //       ?? '';
  //   final socketId = map[SocketPayloadKeys.socketId]?.toString();
  //
  //   // isLocalPlayer: server se aata hai ya socketId se determine karo
  //   final isLocalPlayer = map[SocketPayloadKeys.isLocalPlayer] as bool?
  //       ?? (mySocketId != null && socketId == mySocketId);
  //
  //   final avatarUrl = map['avatar'] as String?
  //       ?? map[SocketPayloadKeys.avatarUrl] as String?;
  //   final piecesRaw = map[SocketPayloadKeys.pieces] as List?;
  //   final piecesList = (piecesRaw != null && piecesRaw.isNotEmpty)
  //       ? piecesRaw.map((p) => Piece.fromMap(p as Map<String, dynamic>)).toList()
  //       : _generatePieces(id, color);
  //
  //   // isHost: server se aata hai ya hostSocketId se determine karo
  //   final isHost = _parseBool(map[SocketPayloadKeys.isHost]);
  //   final isReady  = _parseBool(map[SocketPayloadKeys.isReady]);
  //   // (hostSocketId != null && socketId == hostSocketId);
  //
  //   return Player(
  //     id: id,
  //     name: map[SocketPayloadKeys.name]?.toString() ??"",
  //     color: PlayerColor.values.firstWhere(
  //           (e) => e.name == map[SocketPayloadKeys.color]?.toString(),
  //       orElse: () => PlayerColor.red,
  //     ),
  //     type:          PlayerType.values.firstWhere(
  //             (e) => e.name == map[SocketPayloadKeys.type],
  //         orElse: () => PlayerType.human),
  //     isLocalPlayer: isLocalPlayer,
  //     pieces:   piecesList,
  //     eliminated: _parseBool(map[SocketPayloadKeys.eliminated] ?? map['eliminated']),
  //     score:         map[SocketPayloadKeys.score]        as int?    ?? 0,
  //     botDifficulty: BotDifficulty.values.firstWhere(
  //             (e) => e.name == (map['botDifficulty'] ?? 'medium'),
  //         orElse: () => BotDifficulty.medium),
  //     // online
  //     socketId: socketId,
  //     isReady:     isReady,
  //     isConnected:   map[SocketPayloadKeys.isConnected]  as bool?   ?? true,
  //     isHost: isHost,
  //     avatarUrl:   avatarUrl,
  //     seatIndex:     map[SocketPayloadKeys.seatIndex]    as int?,
  //   );
  // }
  factory Player.fromMap(
      Map<String, dynamic> map, {
        String? mySocketId,
        String? hostSocketId,
        String? myUserId,
      }) {
    final id = map['id']?.toString()
        ?? map[SocketPayloadKeys.id]?.toString()
        ?? '';


    final name = map['username']?.toString()
        ?? map[SocketPayloadKeys.name]?.toString()
        ?? 'Player';
    final serverUserId = map['user_id']?.toString()
        ?? map['userId']?.toString()
        ?? '';



    final socketId = map[SocketPayloadKeys.socketId]?.toString()
        ?? map['socket_id']?.toString();

    // final isLocalPlayer = _parseBool(map[SocketPayloadKeys.isLocalPlayer]) ||
    //     (mySocketId != null && socketId == mySocketId);
    // final bool isLocalPlayer =
    //     (myUserId != null && myUserId.isNotEmpty && myUserId == serverUserId) ||
    //         (mySocketId != null &&
    //             mySocketId.isNotEmpty &&
    //             socketId == mySocketId) ||
    //         _parseBool(map[SocketPayloadKeys.isLocalPlayer]);
    final bool isLocalPlayer = (myUserId != null && myUserId == serverUserId) ||
        (mySocketId != null && socketId == mySocketId) ||
        _parseBool(map[SocketPayloadKeys.isLocalPlayer]);

    final isHostRaw = map['is_host'] ?? map[SocketPayloadKeys.isHost];
    final isHost = _parseBool(isHostRaw) ||
        (hostSocketId != null && socketId == hostSocketId);

    final isReadyRaw = map['is_ready'] ?? map[SocketPayloadKeys.isReady];
    final isReady = _parseBool(isReadyRaw);

    final colorStr = map['color']?.toString()
        ?? map[SocketPayloadKeys.color]?.toString()
        ?? 'blue';

    final color = PlayerColor.values.firstWhere(
          (e) => e.name == colorStr,
      orElse: () => PlayerColor.blue,
    );

    final avatarUrl = map['avatar']?.toString()
        ?? map[SocketPayloadKeys.avatarUrl]?.toString();



    final piecesRaw = map[SocketPayloadKeys.pieces] as List?;
    final piecesList = (piecesRaw != null && piecesRaw.isNotEmpty)
        ? piecesRaw.map((p) => Piece.fromMap(p as Map<String, dynamic>)).toList()
        : _generatePieces(id, color);

    return Player(
      id: id,
      name: name,
      color: color,
      userId: serverUserId,
      type: PlayerType.values.firstWhere(
            (e) => e.name == (map[SocketPayloadKeys.type]?.toString() ?? ''),
        orElse: () => PlayerType.human,
      ),
      isLocalPlayer: isLocalPlayer,
      pieces: piecesList,
      eliminated: _parseBool(map[SocketPayloadKeys.eliminated] ?? map['eliminated']),
      score: map[SocketPayloadKeys.score] as int? ?? 0,
      botDifficulty: BotDifficulty.values.firstWhere(
            (e) => e.name == (map['botDifficulty'] ?? 'medium'),
        orElse: () => BotDifficulty.medium,
      ),
      socketId: socketId,
      isReady: isReady,
      isConnected: _parseBool(map[SocketPayloadKeys.isConnected] ?? map['is_connected'] ?? true),
      isHost: isHost,
      avatarUrl: avatarUrl,
      seatIndex: map[SocketPayloadKeys.seatIndex] as int?,
    );
  }
  @override
  String toString() =>
      'Player($name color:$color local:$isLocalPlayer socket:$socketId)';
}