import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/board/board_cell.dart';
import 'package:ludo_game/ludo_game/constant/board/board_config.dart';
import 'package:ludo_game/ludo_game/constant/board/board_structure.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';

import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/widget/ludo_home_layout.dart' show LudoHomeLayout;
import 'package:ludo_game/ludo_game/ui/ludo_set_up_screen.dart';
import 'package:ludo_game/main.dart';
import 'package:ludo_game/res/const_text.dart';

import 'package:provider/provider.dart';

class LudoScreen extends StatefulWidget {
  const LudoScreen({super.key});

  @override
  State<LudoScreen> createState() => _LudoScreenState();
}

class _LudoScreenState extends State<LudoScreen> {

  @override
  void initState() {
    super.initState();
    //
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   context.read<AssetThemeService>()
    //       .setTheme(AssetThemes.classic);
    // });
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _GameOptionsSheet(),
    );
  }
  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();

    return SafeArea(
      top: false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage(Assets.uiImageLudobg),fit: BoxFit.fill)
          ),
          child: Stack(
            alignment: AlignmentGeometry.center,
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: LudoBoard(),
              ),
              // Positioned(
              //   top: MediaQuery.of(context).padding.top + 12,
              //   right: 16,
              //   child: _MenuButton(onTap: () => _showOptionsMenu(context)),
              // ),
              // if (game.phase == GamePhase.gameOver)
              //   _WinnerOverlay(),
              // const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class LudoBoard extends StatefulWidget {
  const LudoBoard({super.key});

  @override
  State<LudoBoard> createState() => _LudoBoardState();
}

class _LudoBoardState extends State<LudoBoard> {

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AssetThemeService>().theme;
    final cells = BoardStructure.getAllCells();

    final size = BoardConfig.calculateBoardSize(
      MediaQuery.of(context).size.width,
      MediaQuery.of(context).size.height,
    );

    return LayoutBuilder(
        builder: (context, constraints) {
          final size = BoardConfig.calculateBoardSize(
            constraints.maxWidth,
            constraints.maxHeight,
          );
        return Center(
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: size,
                height: size,
                // padding: const EdgeInsets.all(BoardConfig.boardPadding),
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  // borderRadius: BorderRadius.circular(18),
                  // color: Colors.black,
                  border: Border.all(color: theme.boardBorderColor, width: 3),
                  image: DecorationImage(
                    image: AssetImage(Assets.boardsClassicBoard),
                    fit: BoxFit.fill,
                  ),
                ),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    children: [
                      GridView.count(
                        crossAxisCount: BoardConfig.boardSize,
                        crossAxisSpacing:0,
                        mainAxisSpacing: 0,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        children: cells.map((cell) => BoardCellWidget(cell: cell))
                            .toList(),
                      ),
                      LudoHomeLayout(
                        boardSize: size,
                        theme: theme,
                      ),
                      PawnLayer(boardSize: size),
                    ],
                  ),
                ),
              ),
              DiceOverlay(boardSize: size),

            ],
          ),
        );
      }
    );
  }
}

class BoardCellWidget extends StatelessWidget {
  final BoardCell cell;
  const BoardCellWidget({super.key, required this.cell});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AssetThemeService>().theme;

    Widget background = const SizedBox();

    switch (cell.type) {
      // case CellType.homeArea:
      //   background = Image.asset(
      //     theme.getHomeImage(cell.homeArea!),
      //     fit: BoxFit.fill,
      //   );
      //   break;

      case CellType.homePath:
        background = Image.asset(
          theme.getPathImage(cell.homeArea!),
          fit: BoxFit.cover,
        );
        break;

      case CellType.homeStop:
        background = Image.asset(
          theme.homeStop(cell.homeArea!),
          fit: BoxFit.cover,
        );
        break;

      case CellType.commonStop:
        background = Image.asset(theme.commonStop, fit: BoxFit.cover);
        break;

      case CellType.movementPath:
        background = Container(color: theme.pathColor);
        break;

      default:
        background = const SizedBox();
    }

    return Container(
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: Colors.black, width: BoardConfig.cellBorderWidth),
          bottom: BorderSide(color: Colors.black, width: BoardConfig.cellBorderWidth),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: background),
          // Center(
          //   child: Text(
          //     '${cell.position}',
          //     style: const TextStyle(
          //       fontSize: 8,
          //       color: Colors.red,
          //     ),
          //   ),
          // ),
          // PieceStack(cellPosition: cell.position),
        ],
      ),
    );
  }
}


class PawnLayer extends StatelessWidget {
  final double boardSize;
  const PawnLayer({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    if (!game.isGameStarted) return const SizedBox();

    final cellSize = BoardConfig.calculateCellSize(boardSize);
    final basePawnSize = BoardConfig.calculateBoardPawnSize(cellSize);
    final activePlayers = game.players.where((p) => !p.hasLeft).toList();


    /// 🔥 group pawns by cell position
    final Map<int, List<Piece>> cellMap = {};
    for (final p in game.players) {
      for (final piece in p.pieces) {
        if(piece.isHome)continue;
        // final area = GameHelper.homeAreaFromColor(piece.color);
        // final passingCell = BoardStructure.passingPoints[area];
        //
        // /// 🟡 PASSING PAWN → fixed grid cell
        // if (passingCell != null && piece.position == passingCell) {
        //   cellMap.putIfAbsent(passingCell, () => []).add(piece);
        //   continue;
        // }
        // if (!piece.isOnBoard) continue;

        final displayPos = piece.displayPositionPassingPieces;

        cellMap.putIfAbsent(displayPos, () => []).add(piece);
      }
    }

    return Stack(
      clipBehavior: Clip.none,
      children: cellMap.entries.expand((entry) {
        final position = entry.key;
        final pieces = entry.value;

        final cellCenter = BoardConfig.getCellCenterOffset(position, cellSize);
        // final origin = BoardConfig.boardOriginOffset();

        final count = pieces.length;

        double sizeFactor = 1.0;
        if (count == 2) sizeFactor = 0.75;
        if (count == 3) sizeFactor = 0.7;
        if (count >= 4) sizeFactor = 0.55;

        final sorted = [...pieces]
          ..sort((a, b) {
            final cur = game.currentPlayer?.color;
            if (a.color == cur) return 1;
            if (b.color == cur) return -1;
            return 0;
          });

        return List.generate(pieces.length, (i) {
          final piece = sorted[i];
          final area = GameHelper.homeAreaFromColor(piece.color);
          final passingCell = BoardStructure.passingPoints[area];

          final isPassingPawn = piece.position == passingCell;

          final isActive =
              piece.color == game.currentPlayer?.color &&
              game.phase == GamePhase.selectingPiece &&
              GameHelper.canPieceMove(
                piece: piece,
                diceValue: game.diceValue,
                playerColor: piece.color,
              );

          /// 🔥 active pawn slightly bigger
          final pawnSize = basePawnSize * sizeFactor * (isActive ? 1.3 : 1);

          final anchor = BoardConfig.pawnFootAnchor(pawnSize);

          /// 🔥 stacking offset
          final offset = piece.isFinished
              ? BoardConfig.getPassingPawnOffset(i, pieces.length, pawnSize):

          BoardConfig.getCellMultiPawnPositionSet(
            index: i,
            count: pieces.length,
            pawnSize: pawnSize,
          );
          print(offset);
          return AnimatedPositioned(
            key: ValueKey(piece.id),
            duration: piece.isBeingKilled
                ? const Duration(milliseconds: 35)
                : const Duration(milliseconds: 250),

            curve: piece.isBeingKilled
                ? Curves.linear
                : Curves.easeOutBack,
            left:  cellCenter.dx - anchor.dx+offset.dx ,
            top: cellCenter.dy - anchor.dy+offset.dy ,
            child: PawnWidget(
              piece: piece,
              pawnSize: pawnSize,
              isActive: isActive,
            ),
          );
        });
      }).toList(),
    );
  }


}




class PawnWidget extends StatefulWidget {
  final double pawnSize;
  final Piece piece;
  final bool isActive;

  const PawnWidget({
    super.key,
    required this.pawnSize,
    required this.piece,
    this.isActive = false,
  });

  @override
  State<PawnWidget> createState() => _PawnWidgetState();
}

class _PawnWidgetState extends State<PawnWidget> with TickerProviderStateMixin {

  late AnimationController _moveController;
  late Animation<double> _jump;
  late Animation<double> _scale;
  late AnimationController _pulse;
  //
  // late AnimationController _killController;
  // late Animation<double> _killProgress;

  int _lastPosition = -1;

  @override
  void initState() {
    super.initState();

    /// 🔥 MOVE CONTROLLER
    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _jump = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -(widget.pawnSize * 0.12)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -(widget.pawnSize * 0.12), end: 0.0),
        weight: 50,
      ),
    ]).animate(_moveController);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_moveController);

    /// 🔥 ACTIVE PULSE
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
      lowerBound: 0.9,
      upperBound: 1,
    );

    /// 🔥 KILL CONTROLLER
    // _killController = AnimationController(
    //   vsync: this,
    //   duration: const Duration(milliseconds: 450),
    // );
    //
    // _killProgress = CurvedAnimation(
    //   parent: _killController,
    //   curve: Curves.linear,
    // );

    if (widget.isActive) {
      _pulse.repeat(reverse: true);
    }

    _lastPosition = widget.piece.position;
  }


  @override
  void didUpdateWidget(covariant PawnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final positionChanged = widget.piece.position != _lastPosition;
    if (widget.piece.isBeingKilled) {
      _moveController.stop();
      _moveController.reset();
      return;
    }
    if (positionChanged) {
      _lastPosition = widget.piece.position;

      if (!widget.piece.isBeingKilled) {
        _moveController.forward(from: 0);
      } else {
        _moveController.stop();
        _moveController.reset();
      }
    }

    // Pulse
    if (widget.isActive && !widget.piece.isBeingKilled) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      if (_pulse.isAnimating) {
        _pulse.stop();
        _pulse.value = 1.0;
      }
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.read<OfflineGameProvider>();
    final theme = context.read<AssetThemeService>().theme;
    final baseSize = widget.pawnSize * 0.6;
    final isKilled = widget.piece.isBeingKilled;

    return IgnorePointer(
      ignoring: !widget.isActive,
      child: GestureDetector(
        onTap: widget.isActive
            ? () => game.movePiece(widget.piece)
            : null,
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _moveController,
            _pulse,
          ]),
          builder: (context, child) {
            final double currentJump = isKilled ? 0.0 : _jump.value;
            final double currentScale = isKilled
                ? 1.0
                : _scale.value * (widget.isActive ? _pulse.value : 1.0);


            /// 🔥 KILL MODE
            if (widget.piece.isBeingKilled ) {
              return _buildPawn(theme, baseSize);
            }

            /// 🔥 NORMAL MOVE
            return Transform.translate(
              offset: Offset(0, _jump.value),
              child: Transform.scale(
                scale: _scale.value *
                    (widget.isActive ? _pulse.value : 1.0),
                child: _buildPawn(theme, baseSize),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPawn(theme, double baseSize) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [

        Positioned(
          bottom: -widget.pawnSize * 0.10,
          child: Container(
            width: baseSize,
            height: baseSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isActive
                    ? GameHelper.uiColorFromPlayerColor(widget.piece.color)
                    : Colors.black87,
                width: 2,
              ),
            ),
          ),
        ),

        Image.asset(
          theme.getPawnImage(
            GameHelper.homeAreaFromColor(widget.piece.color),
          ),
          width: widget.pawnSize,
          height: widget.pawnSize,
          filterQuality: FilterQuality.high,
        ),
      ],
    );
  }
}


class DiceOverlay extends StatelessWidget {
  final double boardSize;
  const DiceOverlay({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    if (!game.isGameStarted) return const SizedBox();

    final positions = {
      PlayerColor.red: Alignment.bottomLeft,
      PlayerColor.green: Alignment.topLeft,
      PlayerColor.yellow: Alignment.topRight,
      PlayerColor.blue: Alignment.bottomRight,
    };

    final screenSize = MediaQuery.of(context).size;
    final shortestSide = screenSize.shortestSide;
    double horizontalPadding, verticalPadding;
    if (shortestSide < 360) { // Very small devices (like iPhone SE)
      horizontalPadding = boardSize * 0.04; // 4% for sides
      verticalPadding = boardSize * 0.2;    // 12% for top/bottom
    } else if (shortestSide < 400) { // Small devices
      horizontalPadding = boardSize * 0.05; // 5% for sides
      verticalPadding = boardSize * 0.27;    // 15% for top/bottom
    } else { // Normal devices
      horizontalPadding = boardSize * 0.06; // 6% for sides
      verticalPadding = boardSize * 0.3;    // 18% for top/bottom
    }

    return Stack(
      children: game.players.map((p) {
        final isActive = game.currentPlayer?.id == p.id;
        // final hasFinished = p.completedPieces.length == 4;
        final isRanked = game.getRankOf(p.color) != null;

        final shouldHide = p.hasLeft || p.hasWon || isRanked || game.phase == GamePhase.gameOver;

        if (shouldHide) {
          return const SizedBox();
        }
        final canRoll = isActive && game.phase == GamePhase.waitingForDice;

        final value = game.diceValue <= 0 ? 1 : game.diceValue;
        final color = GameHelper.uiColorFromPlayerColor(p.color);

        return Align(
          alignment: positions[p.color]!,
          child:  Padding(
        padding: EdgeInsets.only(
        left: p.color == PlayerColor.red || p.color == PlayerColor.green
            ? horizontalPadding
            : 0,
          right: p.color == PlayerColor.blue || p.color == PlayerColor.yellow
              ? horizontalPadding
              : 0,
          top: p.color == PlayerColor.green || p.color == PlayerColor.yellow
              ? verticalPadding
              : 0,
          bottom: p.color == PlayerColor.red || p.color == PlayerColor.blue
              ? verticalPadding
              : 0,
        ),
            child: GestureDetector(
              onTap: canRoll ? () => game.rollDice() : null,
              child: DiceWidget(
                value: value,
                shouldRoll: isActive && game.phase == GamePhase.diceRolling,
                onRollComplete: () {
                  game.onDiceAnimationComplete();
                },
                borderColor: color,
                canRoll: canRoll,
                showImage: isActive,
                playerName: p.name,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}


class DiceWidget extends StatefulWidget {
  final int value;
  final bool shouldRoll;
  final VoidCallback onRollComplete;
  final Color borderColor;
  final bool canRoll;
  final bool showImage;
  final String playerName;


  const DiceWidget({
    super.key,
    required this.value,
    required this.shouldRoll,
    required this.onRollComplete,
    required this.borderColor,
    required this.canRoll,
    required this.showImage,
    required this.playerName,
  });

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _scale;

  late Animation<double> _translateY;

  late Animation<double> _rotation;

  int _frameIndex = 1;
  bool _rolling = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Scale animation: 1.0 → 1.6 → 1.0
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.4)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.4, end: 1.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _translateY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -30.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -30.0, end: 0.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    _rotation = Tween<double>(begin: 0, end: pi * 6)
        .animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.addListener(() {
      if (_rolling) {
        setState(() {
          _frameIndex = Random().nextInt(5) + 1;
        });
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _rolling = false;
        });
        widget.onRollComplete();
      }
    });
  }

  @override
  void didUpdateWidget(covariant DiceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldRoll && !_rolling) {
      _startRoll();
    }
  }

  void _startRoll() {
    setState(() {
      _rolling = true;
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: screenWidth*0.18,
          height: screenHeight*0.08,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF5DA9FF),
                Color(0xFF1E5ED8),
              ],
            ),
            border: Border.all(
              color: widget.canRoll
                  ? widget.borderColor
                  : Colors.grey,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
            boxShadow: widget.canRoll
                ? [
              BoxShadow(
                color: widget.borderColor.withOpacity(0.4),
                blurRadius: 10,
                spreadRadius: 1,
              )
            ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child:widget.showImage?
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                return Transform.translate(
                  offset: Offset(0, _rolling ? _translateY.value : 0),
                  child: Transform.scale(
                    scale: _rolling ? _scale.value : 1.0,
                    child: Transform.rotate(
                      angle: _rolling ? _rotation.value : 0,
                      child: Image.asset(
                        _rolling
                            ? 'assets/images/dices/red_dices/movement/dice_movement_$_frameIndex.png'
                            : 'assets/images/dices/red_dices/faces/r_face_${widget.value}.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ):SizedBox(),

          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: widget.showImage
                ? widget.borderColor.withOpacity(0.85)
                : Colors.black.withOpacity(0.45),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstText(text:
            widget.playerName,
            maxLine: 1,
            overflow: TextOverflow.ellipsis,
              color: Colors.white,
              fontSize: 11,
              fontWeight:
              widget.showImage ? FontWeight.w800 : FontWeight.w500,
              letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}



class PlayerTurnIndicator extends StatelessWidget {
  const PlayerTurnIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();

    if (!game.isGameStarted || game.currentPlayer == null) {
      return const SizedBox.shrink();
    }

    final player = game.currentPlayer!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: player.uiColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: player.uiColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person, color: player.uiColor),
          const SizedBox(width: 10),
          Text(
            '${player.name}\'s Turn',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: player.uiColor,
            ),
          ),
        ],
      ),
    );
  }
}

// class GameStatusBar extends StatelessWidget {
//   const GameStatusBar({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OfflineGameProvider>();
//
//     if (!game.isGameStarted) {
//       return const Text('Starting game...');
//     }
//
//     if (game.phase == GamePhase.gameOver && game.winner != null) {
//       return WinnerDialog(winner: game.winner!);
//     }
//
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: game.players.map((player) {
//           final area =
//           GameHelper.homeAreaFromColor(player.color);
//
//           final passingCell =
//           BoardStructure.passingPoints[area];
//
//           final passedCount = player.pieces.where(
//                 (p) => p.position == passingCell,
//           ).length;
//
//           final completedCount = player.pieces.where(
//                 (p) => p.isCompleted,
//           ).length;
//
//           return Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 12,
//                 height: 12,
//                 decoration: BoxDecoration(
//                   color: player.uiColor,
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 '${completedCount + passedCount}/4',
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.bold,
//                   color: player.uiColor,
//                 ),
//               ),
//             ],
//           );
//         }).toList(),
//       ),
//     );
//   }
// }


class WinnerDialog extends StatelessWidget {
  final Player winner;
  const WinnerDialog({super.key, required this.winner});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: winner.uiColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: winner.uiColor, width: 3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🏆 WINNER 🏆',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            winner.name,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: winner.uiColor,
            ),
          ),
        ],
      ),
    );
  }
}

class LeaveTestButton extends StatelessWidget {
  const LeaveTestButton({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<OfflineGameProvider>();

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
      ),
      onPressed: () {
        final current = game.currentPlayer?.color;
        if (current != null) {
          game.playerLeave(current);
        }
      },
      child: const Text(
        "LEAVE",
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}











class _MenuButton extends StatelessWidget {
  final VoidCallback onTap;
  const _MenuButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: screenWidth*0.09,
        height:  screenWidth*0.09,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(100),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withAlpha(50),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(30),
              blurRadius: 8,
            ),
          ],
        ),
        child:  Icon(
          Icons.more_vert,
          color: Colors.white,
          size: screenWidth*0.06,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// GAME OPTIONS BOTTOM SHEET
// ─────────────────────────────────────────────
class _GameOptionsSheet extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    final activePlayers = game.players
        .where((p) => !p.hasLeft && !p.hasWon)
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF162955), Color(0xFF0A1628)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 15),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E88E5).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:  Icon(
                  Icons.settings_rounded,
                  color: Color(0xFF64B5F6),
                  size: screenWidth*0.06,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Game Options',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),

           SizedBox(height: screenHeight*0.01),

          // ── PLAYER LEAVE SECTION ──
          if (activePlayers.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: ConstText(text:
                'PLAYER LEAVE',
                  color: Colors.white.withAlpha(120),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: screenHeight*0.015),
            ...activePlayers.map((p) => _PlayerLeaveRow(player: p)),
            SizedBox(height: screenHeight*0.015),
            Divider(color: Colors.white.withAlpha(30)),
            SizedBox(height: screenHeight*0.015),
          ],

          Align(
            alignment: Alignment.centerLeft,
            child: ConstText(text:
              'ACTIONS',
                color: Colors.white.withAlpha(90),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: screenHeight*0.01),

          // Restart
          _OptionTile(
            icon: Icons.restart_alt_rounded,
            label: 'Restart Game',
            color: const Color(0xFF42A5F5),
            onTap: () {
              Navigator.pop(context);
              game.resetGame();
            },
          ),

          SizedBox(height: screenHeight*0.015),

          // Exit to home
          _OptionTile(
            icon: Icons.home_rounded,
            label: 'Exit to Home',
            color: const Color(0xFFEF5350),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          SizedBox(height: screenHeight*0.03),

        ],
      ),
    );
  }
}

// ── Player leave row ──
class _PlayerLeaveRow extends StatelessWidget {
  final Player player;
  const _PlayerLeaveRow({required this.player});

  @override
  Widget build(BuildContext context) {
    final game = context.read<OfflineGameProvider>();
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            player.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          // Leave button
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              game.playerLeave(player.color);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.red.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.exit_to_app_rounded,
                      color: Colors.redAccent, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Leave',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Option tile ──
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                color: color.withOpacity(0.5), size: 20),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════
// WINNER OVERLAY — full screen popup with rankings
// ═══════════════════════════════════════════════════
class _WinnerOverlay extends StatefulWidget {
  @override
  State<_WinnerOverlay> createState() => _WinnerOverlayState();
}

class _WinnerOverlayState extends State<_WinnerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();

    // Build full ranking list:
    // 1. Ranked players (getRankOf != null), sorted by rank
    // 2. Active remaining (shouldn't be, but fallback)
    final allPlayers = game.players;

    final ranked = allPlayers
        .where((p) => game.getRankOf(p.color) != null)
        .toList()
      ..sort((a, b) =>
          game.getRankOf(a.color)!.compareTo(game.getRankOf(b.color)!));

    final unranked = allPlayers
        .where((p) => game.getRankOf(p.color) == null && !p.hasLeft)
        .toList();

    final leftPlayers = allPlayers.where((p) => p.hasLeft).toList();

    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: Colors.black.withAlpha(150),
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A3A7A), Color(0xFF0D1E4A)],
                ),
                border: Border.all(
                  color: const Color(0xFF3D72C8).withAlpha(110),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E88E5).withAlpha(60),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Trophy header ──
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFD700).withAlpha(30),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      children: [
                        const ConstText(text:
                          '🏆',
                        fontSize: 48
                        ),
                        const SizedBox(height: 6),
                         ConstText(text:
                          'GAME OVER',
                            color: Color(0xFFFFD700),
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                        ),
                        if (ranked.isNotEmpty)
                          ConstText(text:
                            '${ranked.first.name} wins!',
                              color: Colors.white.withAlpha(120),
                              fontSize: 14,
                              letterSpacing: 0.5,
                          ),
                      ],
                    ),
                  ),

                  Divider(
                    color: Colors.white.withAlpha(20),
                    height: 1,
                  ),

                  // ── Rankings ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstText(text:
                          'RANKINGS',
                            color: Colors.white.withAlpha(80),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                        ),
                        SizedBox(height: screenHeight*0.015),

                        ...ranked.map((p) => _RankRow(
                          player: p,
                          rank: game.getRankOf(p.color)!,
                          completedCount:
                          p.pieces.where((pc) => pc.isCompleted).length,
                          totalPieces: 4,
                        )),

                        ...unranked.map((p) => _RankRow(
                          player: p,
                          rank: null,
                          completedCount:
                          p.pieces.where((pc) => pc.isCompleted).length,
                          totalPieces: 4,
                        )),

                        if (leftPlayers.isNotEmpty) ...[
                          SizedBox(height: screenHeight*0.015),
                          Divider(color: Colors.white.withAlpha(20)),
                          SizedBox(height: screenHeight*0.01),
                          ...leftPlayers.map((p) => _RankRow(
                            player: p,
                            rank: null,
                            completedCount: 0,
                            totalPieces: 4,
                            isLeft: true,
                          )),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight*0.012),
                  Divider(color: Colors.white.withAlpha(10), height: 1),

                  // ── Action buttons ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Row(
                      children: [
                        // Rematch
                        Expanded(
                          child: GestureDetector(
                            onTap: () => game.resetGame(),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1E88E5),
                                    Color(0xFF1565C0)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1E88E5)
                                        .withAlpha(80),
                                    blurRadius: 12,
                                  )
                                ],
                              ),
                              child: const Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.replay_rounded,
                                        color: Colors.white, size: 18),
                                    SizedBox(width: 6),
                                    ConstText(text:
                                      'Rematch',
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth*0.015),
                        // Home
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context)=>LudoHomeScreen()));
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(80),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withAlpha(20),
                                ),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.home_rounded,
                                        color: Colors.white.withAlpha(70),
                                        size: 18),
                                     SizedBox(width: 6),
                                    ConstText(text:
                                      'Home',
                                        color: Colors.white.withAlpha(140),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Rank row in winner popup ──
class _RankRow extends StatelessWidget {
  final Player player;
  final int? rank;
  final int completedCount;
  final int totalPieces;
  final bool isLeft;

  const _RankRow({
    required this.player,
    required this.rank,
    required this.completedCount,
    required this.totalPieces,
    this.isLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    // Rank badge
    Widget rankBadge;
    if (isLeft) {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(30),
        ),
        child: const Icon(Icons.directions_run,
            color: Colors.redAccent, size: 16),
      );
    } else if (rank == 1) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥇', fontSize: 22)),
      );
    } else if (rank == 2) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥈', fontSize: 22)),
      );
    } else if (rank == 3) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥉', fontSize: 22)),
      );
    } else {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(20),
        ),
        child: Center(
          child: ConstText(text:
            rank != null ? '#$rank' : '-',
              color: Colors.white.withAlpha(100),
              fontSize: 11,
              fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rank == 1
            ? const Color(0xFFFFD700).withOpacity(0.08)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank == 1
              ? const Color(0xFFFFD700).withOpacity(0.3)
              : color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          rankBadge,
          const SizedBox(width: 12),

          // Color dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 4)
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Name
          Expanded(
            child: Text(
              isLeft ? '${player.name} (Left)' : player.name,
              style: TextStyle(
                color: isLeft
                    ? Colors.white.withOpacity(0.4)
                    : Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight:
                rank == 1 ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),

          // Pieces completed
          if (!isLeft)
            Row(
              children: List.generate(totalPieces, (i) {
                final done = i < completedCount;
                return Container(
                  margin: const EdgeInsets.only(left: 3),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? color
                        : color.withOpacity(0.2),
                    border: Border.all(
                      color: color.withOpacity(0.4),
                      width: 1,
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

// ── GameStatusBar (unchanged, kept for reference) ──
class GameStatusBar extends StatelessWidget {
  const GameStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    if (!game.isGameStarted) return  ConstText(text: 'Starting game...');
    if (game.phase == GamePhase.gameOver) return const SizedBox();
    return const SizedBox();
  }
}