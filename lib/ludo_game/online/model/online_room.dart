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

class OnlineRoom {
  final String roomCode;
  final String hostSocketId;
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
  });

  // ════════════════════════════════════════════════════════════
  // GETTERS
  // ════════════════════════════════════════════════════════════

  bool get isFull => players.length >= maxPlayers;
  bool get canStart => players.length >= 2 && players.every((p) => p.isReady);
  bool get isGameStarted =>
      status == RoomStatus.playing || status == RoomStatus.finished;
  Player? get currentPlayer =>
      players.isNotEmpty ? players[currentPlayerIndex] : null;

  // ════════════════════════════════════════════════════════════
  // SERIALIZATION — SocketPayloadKeys use karo
  // ════════════════════════════════════════════════════════════

  factory OnlineRoom.fromMap(Map<String, dynamic> map, String mySocketId) {
    final hostSocketId = map[SocketPayloadKeys.hostSocketId] as String? ?? '';

    // Player.fromMap() ko mySocketId + hostSocketId pass karo
    // → isLocalPlayer = (socketId == mySocketId)
    // → isHost        = (socketId == hostSocketId)
    final playersList = (map[SocketPayloadKeys.players] as List? ?? [])
        .map(
          (p) => Player.fromMap(
            p as Map<String, dynamic>,
            mySocketId: mySocketId,
            hostSocketId: hostSocketId,
          ),
        )
        .toList();

    return OnlineRoom(
      roomCode: map[SocketPayloadKeys.roomCode] as String? ?? '',
      hostSocketId: hostSocketId,
      players: playersList,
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
    List<Player>? players,
    RoomStatus? status,
    int? maxPlayers,
    int? currentPlayerIndex,
  }) {
    return OnlineRoom(
      roomCode: roomCode ?? this.roomCode,
      hostSocketId: hostSocketId ?? this.hostSocketId,
      players: players ?? this.players,
      status: status ?? this.status,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
    );
  }
}
