import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/online/model/socket_events.dart';

// ================================================================
// OnlineRoom — Room state model
//
// fromMap() / toMap() mein SocketPayloadKeys use karo
// Player.fromMap() ko mySocketId + hostSocketId pass karo
// → isLocalPlayer aur isHost automatically set hote hain
// ================================================================

enum RoomStatus { waiting, ready, playing, finished }

// class OnlineRoom {
//   final String roomCode;
//   final String hostSocketId;
//   final String? myUserId;
//   final List<Player> players;
//   final RoomStatus status;
//   final int maxPlayers;
//   final int currentPlayerIndex;
//
//
//   const OnlineRoom({
//     required this.roomCode,
//     required this.hostSocketId,
//     required this.players,
//     this.status = RoomStatus.waiting,
//     this.maxPlayers = 4,
//     this.currentPlayerIndex = 0,
//       this.myUserId, //
//   });
//
//   // ════════════════════════════════════════════════════════════
//   // GETTERS
//   // ════════════════════════════════════════════════════════════
//
//   bool get isFull => players.length >= maxPlayers;
//   bool get canStart => players.length >= 2 && players.every((p) => p.isReady);
//   bool get isGameStarted =>
//       status == RoomStatus.playing || status == RoomStatus.finished;
//   Player? get currentPlayer =>
//       players.isNotEmpty ? players[currentPlayerIndex] : null;
//
//   // ════════════════════════════════════════════════════════════
//   // SERIALIZATION — SocketPayloadKeys use karo
//   // ════════════════════════════════════════════════════════════
//
//   factory OnlineRoom.fromMap(
//       Map<String, dynamic> map, {
//         required String mySocketId,
//         required String myUserId,
//       }) {
//     final hostSocketId = map[SocketPayloadKeys.hostSocketId] as String? ?? '';
//
//     // Player.fromMap() ko mySocketId + hostSocketId pass karo
//     // → isLocalPlayer = (socketId == mySocketId)
//     // → isHost        = (socketId == hostSocketId)
//     final playersList = (map[SocketPayloadKeys.players] as List? ?? [])
//         .map(
//           (p) => Player.fromMap(
//             p as Map<String, dynamic>,
//             mySocketId: mySocketId,
//             hostSocketId: hostSocketId,
//             myUserId: myUserId,
//           ),
//         )
//         .toList();
//
//     return OnlineRoom(
//       roomCode: map[SocketPayloadKeys.roomCode] as String? ?? '',
//       hostSocketId: hostSocketId,
//       players: playersList,
//       myUserId: myUserId,
//       status: RoomStatus.values.firstWhere(
//         (e) => e.name == map[SocketPayloadKeys.status],
//         orElse: () => RoomStatus.waiting,
//       ),
//       maxPlayers: map[SocketPayloadKeys.maxPlayers] as int? ?? 4,
//       currentPlayerIndex:
//           map[SocketPayloadKeys.currentPlayerIndex] as int? ?? 0,
//     );
//   }
//
//   Map<String, dynamic> toMap() => {
//     SocketPayloadKeys.roomCode: roomCode,
//     SocketPayloadKeys.hostSocketId: hostSocketId,
//     SocketPayloadKeys.players: players.map((p) => p.toMap()).toList(),
//     SocketPayloadKeys.status: status.name,
//     SocketPayloadKeys.maxPlayers: maxPlayers,
//     SocketPayloadKeys.currentPlayerIndex: currentPlayerIndex,
//   };
//
//   OnlineRoom copyWith({
//     String? roomCode,
//     String? hostSocketId,
//     String? myUserId,
//     List<Player>? players,
//     RoomStatus? status,
//     int? maxPlayers,
//     int? currentPlayerIndex,
//   }) {
//     return OnlineRoom(
//       roomCode: roomCode ?? this.roomCode,
//       hostSocketId: hostSocketId ?? this.hostSocketId,
//       myUserId: myUserId ?? this.myUserId,
//       players: players ?? this.players,
//       status: status ?? this.status,
//       maxPlayers: maxPlayers ?? this.maxPlayers,
//       currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
//     );
//   }
// }


// ================================================================
// OnlineRoom — Room state model
//
// CHANGES:
//  1. canStart  → host ko exclude karta hai (host ready nahi hota)
//  2. readyCount getter add kiya — UI progress ke liye
//  3. nonHostPlayers getter add kiya
//  4. allNonHostReady getter add kiya
//  5. localPlayer getter add kiya — provider mein baar baar dhundhna nahi
//  6. hostPlayer getter add kiya
// ================================================================


class OnlineRoom {
  final String roomCode;
  final String hostSocketId;
  final String? myUserId;
  final List<Player> players;
  final RoomStatus status;
  final int maxPlayers;
  final int currentPlayerIndex;

  const OnlineRoom({
    required this.roomCode,
    required this.hostSocketId,
    required this.players,
    this.status = RoomStatus.waiting,
    this.maxPlayers = 4,
    this.currentPlayerIndex = 0,
    this.myUserId,
  });

  // ════════════════════════════════════════════════════════════
  // GETTERS
  // ════════════════════════════════════════════════════════════

  bool get isFull => players.length >= maxPlayers;

  // ── UPDATED: host ko ready count se bahar rakha ──────────────
  // Host ka kaam game start karna hai, ready banana nahi.
  // Sirf non-host players ka isReady check hoga.
  // Minimum 2 players chahiye (host + 1 guest at least).
  bool get canStart =>
      players.length >= 2 &&
          nonHostPlayers.isNotEmpty &&
          nonHostPlayers.every((p) => p.isReady);

  // ── NEW: kitne non-host players ready hain ──────────────────

  int get readyCount => nonHostPlayers.where((p) => p.isReady).length;

  // ── NEW: total non-host players ─────────────────────────────
  int get nonHostCount => nonHostPlayers.length;

  // ── NEW: non-host players list ──────────────────────────────
  List<Player> get nonHostPlayers =>
      players.where((p) => !p.isHost).toList();

  // ── NEW: sirf host player ───────────────────────────────────
  Player? get hostPlayer =>
      players.where((p) => p.isHost).firstOrNull;

  // ── NEW: local player (myUserId ya isLocalPlayer se) ────────
  Player? get localPlayer =>
      players.where((p) => p.isLocalPlayer).firstOrNull;

  // ── NEW: kya sare non-host ready hain ───────────────────────
  bool get allNonHostReady =>
      nonHostPlayers.isNotEmpty &&
          nonHostPlayers.every((p) => p.isReady);

  bool get isGameStarted =>
      status == RoomStatus.playing || status == RoomStatus.finished;

  Player? get currentPlayer =>
      players.isNotEmpty ? players[currentPlayerIndex] : null;

  // ════════════════════════════════════════════════════════════
  // SERIALIZATION — SocketPayloadKeys use karo
  // ════════════════════════════════════════════════════════════

  factory OnlineRoom.fromMap(
      Map<String, dynamic> map, {
        required String mySocketId,
        required String myUserId,
      }) {
    final hostSocketId =
        map[SocketPayloadKeys.hostSocketId] as String? ?? '';

    final playersList = (map[SocketPayloadKeys.players] as List? ?? [])
        .map(
          (p) => Player.fromMap(
        p as Map<String, dynamic>,
        mySocketId: mySocketId,
        hostSocketId: hostSocketId,
        myUserId: myUserId,
      ),
    )
        .toList();

    return OnlineRoom(
      roomCode: map[SocketPayloadKeys.roomCode] as String? ?? '',
      hostSocketId: hostSocketId,
      players: playersList,
      myUserId: myUserId,
      status: RoomStatus.values.firstWhere(
            (e) => e.name == map[SocketPayloadKeys.status],
        orElse: () => RoomStatus.waiting,
      ),
      maxPlayers: map[SocketPayloadKeys.maxPlayers] as int? ?? 4,
      currentPlayerIndex:
      map[SocketPayloadKeys.currentPlayerIndex] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    SocketPayloadKeys.roomCode: roomCode,
    SocketPayloadKeys.hostSocketId: hostSocketId,
    SocketPayloadKeys.players: players.map((p) => p.toMap()).toList(),
    SocketPayloadKeys.status: status.name,
    SocketPayloadKeys.maxPlayers: maxPlayers,
    SocketPayloadKeys.currentPlayerIndex: currentPlayerIndex,
  };

  OnlineRoom copyWith({
    String? roomCode,
    String? hostSocketId,
    String? myUserId,
    List<Player>? players,
    RoomStatus? status,
    int? maxPlayers,
    int? currentPlayerIndex,
  }) {
    return OnlineRoom(
      roomCode: roomCode ?? this.roomCode,
      hostSocketId: hostSocketId ?? this.hostSocketId,
      myUserId: myUserId ?? this.myUserId,
      players: players ?? this.players,
      status: status ?? this.status,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
    );
  }

  @override
  String toString() =>
      'OnlineRoom($roomCode | ${players.length}/$maxPlayers | '
          'canStart:$canStart | ready:$readyCount/$nonHostCount)';
}
