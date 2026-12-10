// ignore: unused_import
import 'package:nex_ludo_777/ludo_game/constant/board/board_structure.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';

class BoardCell {
  final int position;
  final CellType type;
  final HomeArea? homeArea;
  final PathType? pathType;
  final bool isStartingPosition;
  final bool isSafeSquare;
  final bool isCommonStop;
  final bool isHomeStop;
  final bool isArrowPoint;

  const BoardCell({
    required this.position,
    required this.type,
    this.homeArea,
    this.pathType,
    this.isStartingPosition = false,
    this.isSafeSquare = false,
    this.isCommonStop = false,
    this.isHomeStop = false,
    this.isArrowPoint = false,
  });
}
