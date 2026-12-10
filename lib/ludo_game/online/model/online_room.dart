import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';
import 'package:nex_ludo_777/ludo_game/online/model/socket_events.dart';


enum RoomStatus { waiting, playing, finished ,closed}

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
  bool get isClosed => status == RoomStatus.closed;
  bool get isFull => players.length >= maxPlayers;

  bool get canStart =>
      players.length >= 2 &&
          nonHostPlayers.isNotEmpty &&
          nonHostPlayers.every((p) => p.isReady);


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

  bool get isGameStarted => status == RoomStatus.playing || status == RoomStatus.finished;

  Player? get currentPlayer => players.isNotEmpty ? players[currentPlayerIndex] : null;

  // ════════════════════════════════════════════════════════════
  // SERIALIZATION — SocketPayloadKeys use karo
  // ════════════════════════════════════════════════════════════

  factory OnlineRoom.fromMap(
      Map<String, dynamic> map, {
        required String mySocketId,
        required String myUserId,
      }) {
    final hostSocketId = map[SocketPayloadKeys.hostSocketId] as String? ?? '';
    var rawStatus = (map[SocketPayloadKeys.status] ??
        map['game_status'] ??
        'waiting')
        .toString()
        .trim()
        .toLowerCase();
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
    if (rawStatus != 'closed' && playersList.isEmpty) {
      rawStatus = 'closed';
    }

    return OnlineRoom(
      roomCode: map[SocketPayloadKeys.roomCode] as String? ?? '',
      hostSocketId: hostSocketId,
      players: playersList,
      myUserId: myUserId,
      status: RoomStatus.values.firstWhere(
            (e) => e.name == rawStatus,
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
