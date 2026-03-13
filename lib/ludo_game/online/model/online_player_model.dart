import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';

/// Online player — Player ke upar extra online fields
/// Offline Player model unchanged rehta hai
class OnlinePlayer extends Player {
  final String socketId;
  final bool isReady;
  final bool isConnected;
  final bool isHost;

  const OnlinePlayer({
    required super.id,
    required super.name,
    required super.color,
    required super.type,
    required super.isLocalPlayer,
    required super.pieces,
    super.eliminated,
    super.score,
    required this.socketId,
    this.isReady = false,
    this.isConnected = true,
    this.isHost = false,
  });

  factory OnlinePlayer.create({
    required String id,
    required String name,
    required PlayerColor color,
    required String socketId,
    required bool isLocalPlayer,
    bool isHost = false,
  }) {
    // Reuse offline Player.create logic for pieces
    final base = Player.create(
      id: id,
      name: name,
      color: color,
      isLocalPlayer: isLocalPlayer,
    );

    return OnlinePlayer(
      id: base.id,
      name: base.name,
      color: base.color,
      type: PlayerType.human, // Online = always human
      isLocalPlayer: isLocalPlayer,
      pieces: base.pieces,
      socketId: socketId,
      isHost: isHost,
    );
  }

  /// Server se aaye map se banao
  factory OnlinePlayer.fromMap(Map<String, dynamic> map, String mySocketId) {
    final base = Player.create(
      id: map['id'],
      name: map['name'],
      color: PlayerColor.values.firstWhere((e) => e.name == map['color']),
      isLocalPlayer: map['socketId'] == mySocketId,
    );

    // Pieces server se aaye toh override karo
    final List<Piece> pieces = map['pieces'] != null
        ? (map['pieces'] as List)
        .map((p) => Piece.fromMap(p as Map<String, dynamic>))
        .toList()
        : base.pieces;

    return OnlinePlayer(
      id: base.id,
      name: base.name,
      color: base.color,
      type: PlayerType.human,
      isLocalPlayer: base.isLocalPlayer,
      pieces: pieces,
      socketId: map['socketId'] ?? '',
      isReady: map['isReady'] ?? false,
      isConnected: map['isConnected'] ?? true,
      isHost: map['isHost'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'color': color.name,
    'socketId': socketId,
    'isReady': isReady,
    'isConnected': isConnected,
    'isHost': isHost,
    'pieces': pieces.map((p) => p.toMap()).toList(),
  };

  OnlinePlayer copyWithOnline({
    String? id,
    String? name,
    PlayerColor? color,
    bool? isLocalPlayer,
    List<Piece>? pieces,
    bool? eliminated,
    int? score,
    String? socketId,
    bool? isReady,
    bool? isConnected,
    bool? isHost,
  }) {
    return OnlinePlayer(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      type: PlayerType.human,
      isLocalPlayer: isLocalPlayer ?? this.isLocalPlayer,
      pieces: pieces ?? this.pieces,
      eliminated: eliminated ?? this.eliminated,
      score: score ?? this.score,
      socketId: socketId ?? this.socketId,
      isReady: isReady ?? this.isReady,
      isConnected: isConnected ?? this.isConnected,
      isHost: isHost ?? this.isHost,
    );
  }
}