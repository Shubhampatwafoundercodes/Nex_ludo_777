import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/board/board_cell.dart';
import 'package:ludo_game/ludo_game/board/board_config.dart';
import 'package:ludo_game/ludo_game/board/board_structure.dart';
import 'package:ludo_game/ludo_game/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/model/piece.dart';
import 'package:ludo_game/ludo_game/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/widget/ludo_home_layout.dart' show LudoHomeLayout;
import 'package:ludo_game/ludo_game/themes/ludo_board_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const PlayerTurnIndicator(),
          const SizedBox(height: 10),
          const Expanded(child: LudoBoard()),
          const SizedBox(height: 20),
          // const DiceButton(),
          const SizedBox(height: 20),
          const GameStatusBar(),
          LeaveTestButton(),
          const SizedBox(height: 10),
        ],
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
              // borderRadius: BorderRadius.circular(18),
              border: Border.all(color: theme.boardBorderColor, width: 3),
              // image: DecorationImage(
              //   image: AssetImage(theme.centerRectangle),
              //   fit: BoxFit.fill,
              // ),
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  GridView.count(
                    crossAxisCount: BoardConfig.boardSize,
                    crossAxisSpacing: BoardConfig.cellSpacing,
                    mainAxisSpacing: BoardConfig.cellSpacing,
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

    return Stack(
      children: [
        Positioned.fill(child: background),
        Center(
          child: Text(
            '${cell.position}',
            style: const TextStyle(
              fontSize: 8,
              color: Colors.red,
            ),
          ),
        ),
        // PieceStack(cellPosition: cell.position),
      ],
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

class _PawnWidgetState extends State<PawnWidget>
    with TickerProviderStateMixin {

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
// class PawnWidget extends StatefulWidget {
//   final Piece piece;
//   final double pawnSize;
//   final bool isActive;
//
//   const PawnWidget({
//     super.key,
//     required this.piece,
//     required this.pawnSize,
//     required this.isActive,
//   });
//
//   @override
//   State<PawnWidget> createState() => _PawnWidgetState();
// }
//
// class _PawnWidgetState extends State<PawnWidget> with SingleTickerProviderStateMixin {
//   late final AnimationController _pulse;
//
//   @override
//   void initState() {
//     super.initState();
//     _pulse = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1000),
//       lowerBound: 0.99,
//       upperBound: 1.05,
//     );
//
//     if (widget.isActive) {
//       _pulse.repeat(reverse: true);
//     }
//   }
//
//   @override
//   void didUpdateWidget(covariant PawnWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.isActive && !_pulse.isAnimating) {
//       _pulse.repeat(reverse: true);
//     } else if (!widget.isActive && _pulse.isAnimating) {
//       _pulse.stop();
//       _pulse.value = 1.0;
//     }
//   }
//
//   @override
//   void dispose() {
//     _pulse.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.read<OfflineGameProvider>();
//     final theme = context.read<AssetThemeService>().theme;
//
//     final baseSize = widget.pawnSize * 0.55;
//
//     return IgnorePointer(
//       ignoring: !widget.isActive,
//       child: GestureDetector(
//         onTap: widget.isActive ? () => game.movePiece(widget.piece) : null,
//         child: AnimatedBuilder(
//           animation: _pulse,
//           builder: (_, __) {
//             return Transform.scale(
//               scale: widget.isActive ? _pulse.value : 1.0,
//               child: Stack(
//                 alignment: Alignment.center,
//                 clipBehavior: Clip.none,
//                 children: [
//                   Positioned(
//                     bottom: -widget.pawnSize * 0.11,
//                     child: Container(
//                       width: baseSize,
//                       height: baseSize,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(color: Colors.black87, width: 2),
//                       ),
//                     ),
//                   ),
//
//                   /// 🔥 PAWN IMAGE (OVERLAPPING BASE)
//                   SizedBox(
//                     width: widget.pawnSize,
//                     height: widget.pawnSize,
//                     child: Image.asset(
//                       theme.getPawnImage(
//                         GameHelper.homeAreaFromColor(widget.piece.color),
//                       ),
//                       // fit: BoxFit.contain,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }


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

    return Stack(
      children: game.players.map((p) {
        final isActive = game.currentPlayer?.id == p.id;
        // final hasFinished = p.completedPieces.length == 4;
        final isRanked =
            game.getRankOf(p.color) != null;

        final shouldHide =
            p.hasLeft || p.hasWon || isRanked || game.phase == GamePhase.gameOver;

        if (shouldHide) {
          return const SizedBox();
        }
        final canRoll = isActive && game.phase == GamePhase.waitingForDice;

        final value = game.diceValue <= 0 ? 1 : game.diceValue;
        final color = GameHelper.uiColorFromPlayerColor(p.color);

        Offset offset;
        switch (p.color) {
          case PlayerColor.red:
            offset = const Offset(20, -40);
            break;
          case PlayerColor.green:
            offset = const Offset(20, 40);
            break;
          case PlayerColor.yellow:
            offset = const Offset(-20, 40);
            break;
          case PlayerColor.blue:
            offset = const Offset(-20, -40);
            break;
        }

        return Align(
          alignment: positions[p.color]!,
          child: Transform.translate(
            offset: offset,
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


  const DiceWidget({
    super.key,
    required this.value,
    required this.shouldRoll,
    required this.onRollComplete,
    required this.borderColor,
    required this.canRoll,
    required this.showImage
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
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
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
        ):SizedBox()
      ),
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

class GameStatusBar extends StatelessWidget {
  const GameStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();

    if (!game.isGameStarted) {
      return const Text('Starting game...');
    }

    if (game.phase == GamePhase.gameOver && game.winner != null) {
      return WinnerDialog(winner: game.winner!);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: game.players.map((player) {
          final area =
          GameHelper.homeAreaFromColor(player.color);

          final passingCell =
          BoardStructure.passingPoints[area];

          final passedCount = player.pieces.where(
                (p) => p.position == passingCell,
          ).length;

          final completedCount = player.pieces.where(
                (p) => p.isCompleted,
          ).length;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: player.uiColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${completedCount + passedCount}/4',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: player.uiColor,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}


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