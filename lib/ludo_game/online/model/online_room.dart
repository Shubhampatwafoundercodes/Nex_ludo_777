import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/online/model/online_player_model.dart';

enum RoomStatus {
  waiting,    // Players join kar rahe hain
  ready,      // Sab ready
  playing,    // Game chal raha hai
  finished,   // Game khatam
}

class OnlineRoom {
  final String roomCode;        // 6-digit code e.g. "AB12CD"
  final String hostSocketId;
  final List<OnlinePlayer> players;
  final RoomStatus status;
  final int maxPlayers;

  // Game state (server se sync hoga)
  final int currentPlayerIndex;
  final int diceValue;
  final String? winnerPlayerId;
  final List<String> rankingPlayerIds; // winner order

  const OnlineRoom({
    required this.roomCode,
    required this.hostSocketId,
    required this.players,
    this.status = RoomStatus.waiting,
    this.maxPlayers = 4,
    this.currentPlayerIndex = 0,
    this.diceValue = 1,
    this.winnerPlayerId,
    this.rankingPlayerIds = const [],
  });

  bool get isFull => players.length >= maxPlayers;
  bool get canStart => players.length >= 2 && players.every((p) => p.isReady);
  bool get isGameStarted =>
      status == RoomStatus.playing || status == RoomStatus.finished;
  OnlinePlayer? get currentPlayer =>
      players.isNotEmpty ? players[currentPlayerIndex] : null;

  factory OnlineRoom.fromMap(Map<String, dynamic> map, String mySocketId) {
    final playersList = (map['players'] as List? ?? [])
        .map((p) => OnlinePlayer.fromMap(p as Map<String, dynamic>, mySocketId))
        .toList();

    return OnlineRoom(
      roomCode: map['roomCode'] ?? '',
      hostSocketId: map['hostSocketId'] ?? '',
      players: playersList,
      status: RoomStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => RoomStatus.waiting,
      ),
      maxPlayers: map['maxPlayers'] ?? 4,
      currentPlayerIndex: map['currentPlayerIndex'] ?? 0,
      diceValue: map['diceValue'] ?? 1,
      winnerPlayerId: map['winnerPlayerId'],
      rankingPlayerIds: List<String>.from(map['rankingPlayerIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'roomCode': roomCode,
    'hostSocketId': hostSocketId,
    'players': players.map((p) => p.toMap()).toList(),
    'status': status.name,
    'maxPlayers': maxPlayers,
    'currentPlayerIndex': currentPlayerIndex,
    'diceValue': diceValue,
    'winnerPlayerId': winnerPlayerId,
    'rankingPlayerIds': rankingPlayerIds,
  };

  OnlineRoom copyWith({
    String? roomCode,
    String? hostSocketId,
    List<OnlinePlayer>? players,
    RoomStatus? status,
    int? maxPlayers,
    int? currentPlayerIndex,
    int? diceValue,
    String? winnerPlayerId,
    List<String>? rankingPlayerIds,
  }) {
    return OnlineRoom(
      roomCode: roomCode ?? this.roomCode,
      hostSocketId: hostSocketId ?? this.hostSocketId,
      players: players ?? this.players,
      status: status ?? this.status,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      diceValue: diceValue ?? this.diceValue,
      winnerPlayerId: winnerPlayerId ?? this.winnerPlayerId,
      rankingPlayerIds: rankingPlayerIds ?? this.rankingPlayerIds,
    );
  }
}