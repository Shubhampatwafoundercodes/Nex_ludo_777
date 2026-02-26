import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/game_helper/game_helper.dart';
import 'piece.dart';
enum PlayerColor { red, green, yellow , blue}
enum PlayerType { human, bot }

class Player {
  final String id;
  final String name;
  final PlayerColor color;
  final PlayerType type;
  final bool isLocalPlayer;
  final List<Piece> pieces;

  final bool eliminated;
  final int score;

  const Player({
    required this.id,
    required this.name,
    required this.color,
    required this.type,
    required this.isLocalPlayer,
    required this.pieces,
    this.eliminated = false,
    this.score = 0,
  });

  /// ---------- FACTORY ----------
  factory Player.create({
    required String id,
    required String name,
    required PlayerColor color,
    PlayerType type = PlayerType.human,
    required bool isLocalPlayer,
  }) {


    final pieces = List.generate(4, (index) {
      return Piece(
        id: '${color.name}_piece_$index',
        playerId: id,
        color: color,
        position: GameHelper.POSITION_HOME,
        homeSlotIndex: index,
        isCompleted: false,
      );
    });
    return Player(
      id: id,
      name: name,
      color: color,
      type: type,
      isLocalPlayer: isLocalPlayer,
      pieces: pieces,
    );
  }

  /// ---------- PIECE GROUPS ----------

   bool get hasWon => pieces.where((p) => p.isCompleted).length == GameHelper.PIECES_PER_PLAYER;
   bool get hasLeft => eliminated;

  List<Piece> get homePieces => pieces.where((p) => p.isHome && !p.isCompleted).toList();
  List<Piece> get activePieces =>
      pieces.where((p) => !p.isCompleted).toList();
  List<Piece> get boardPieces =>
      pieces.where((p) => !p.isHome && !p.isCompleted).toList();
  List<Piece> get completedPieces =>
      pieces.where((p) => p.isCompleted).toList();
  Color get uiColor => GameHelper.uiColorFromPlayerColor(color);


  /// ---------- COPY ----------
  Player copyWith({
    String? id,
    String? name,
    PlayerColor? color,
    PlayerType? type,
    bool? isLocalPlayer,
    List<Piece>? pieces,
    bool? eliminated,
    int? score,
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
    );
  }

  @override
  String toString() =>
      'Player($name color:$color local:$isLocalPlayer)';
}
