import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/board/board_config.dart';
import 'package:ludo_game/ludo_game/board/board_structure.dart';
import 'package:ludo_game/ludo_game/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/model/piece.dart';
import 'package:ludo_game/ludo_game/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';

import 'package:ludo_game/ludo_game/themes/ludo_board_theme.dart';
import 'package:provider/provider.dart';

class LudoHomeLayout extends StatelessWidget {
  final double boardSize;
  final AssetTheme theme;

  const LudoHomeLayout({
    super.key,
    required this.boardSize,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final double homeSize =
    BoardConfig.calculateHomeSectionSize(boardSize);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // if (joinedPlayerColors.contains(PlayerColor.green))
              LudoHomeSection(
                boardSize: homeSize,
                homeArea: HomeArea.green,
                theme: theme,
              ),

            // if (joinedPlayerColors.contains(PlayerColor.yellow))
              LudoHomeSection(
                boardSize: homeSize,
                homeArea: HomeArea.yellow,
                theme: theme,
              ),
          ],
        ),

        SizedBox(
          width: BoardConfig.calculateCenterRectangleSize(boardSize),
          height: BoardConfig.calculateCenterRectangleSize(boardSize),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  theme.centerRectangle,
                  fit: BoxFit.cover,
                ),
              ),

              // const CenterPassedPawnLayer(),
            ],
          ),
        ),


        // LudoCenterSection(boardSize: boardSize, theme: theme),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // if (joinedPlayerColors.contains(PlayerColor.red))
              LudoHomeSection(
                boardSize: homeSize,
                homeArea: HomeArea.red,
                theme: theme,
              ),

            // if (joinedPlayerColors.contains(PlayerColor.blue))
              LudoHomeSection(
                boardSize: homeSize,
                homeArea: HomeArea.blue,
                theme: theme,
              ),
          ],
        ),



      ],
    );
  }
}


class LudoHomeSection extends StatefulWidget {
  final HomeArea homeArea;
  final double boardSize;
  final AssetTheme theme;

  const LudoHomeSection({
    super.key,
    required this.homeArea, required this.boardSize, required this.theme,
  });

  @override
  State<LudoHomeSection> createState() => _LudoHomeSectionState();
}

class _LudoHomeSectionState extends State<LudoHomeSection> with SingleTickerProviderStateMixin {
  late final AnimationController _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    // final theme = context.read<AssetThemeService>().theme;
    // final size = BoardConfig.calculateHomeSectionSize(
    //   MediaQuery.of(context).size.width,
    // );

    /// 🔥 SAFE PLAYER FETCH
    final Player? player = game.players.where(
          (p) => GameHelper.homeAreaFromColor(p.color) == widget.homeArea,)
        .cast<Player?>()
        .firstOrNull;

    final bool hasPlayer = player != null;

    if (!hasPlayer) {
      return _buildEmptyHome(widget.boardSize, widget.theme);
    }

    /// 🔥 LEFT CASE
    if (player.hasLeft) {
      return _buildLeftHome(widget.boardSize, widget.theme);
    }



    /// 🔥 WIN CASE (INCLUDING AUTO WIN)
    final bool hasWon = player.hasWon || game.getRankOf(player.color) != null;
    // final bool hasWon = hasPlayer && game.hasPlayerWon(player.color);
    final int? rank = hasPlayer ? game.getRankOf(player.color) : null;

    if (hasWon && rank != null) {
      return _buildWinHome(widget.boardSize, widget.theme, rank);
    }




    final activeColor = hasPlayer
        ? GameHelper.uiColorFromPlayerColor(player.color)
        : null;

    final offsets = BoardConfig.commonHomePawnOffsets;

    final Map<int, Piece> homeSlotMap = hasPlayer
        ? {
      for (final p in player.pieces)
        if (p.isHome && !p.isCompleted)
          p.homeSlotIndex: p
    }
        : {};


    final bool isActiveHome = hasPlayer &&
        game.currentPlayer != null &&
        GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
            widget.homeArea  &&
        game.phase == GamePhase.waitingForDice;

    if (isActiveHome && !_blink.isAnimating) {
      _blink.repeat();
    } else if (!isActiveHome && _blink.isAnimating) {
      _blink.stop();
      _blink.value = 0;
    }
    final bool shouldHighlightPawn =
        hasPlayer &&
            game.currentPlayer != null &&
            GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
                widget.homeArea &&
            game.diceValue == 6 &&
            homeSlotMap.isNotEmpty &&
            game.phase == GamePhase.selectingPiece;
    return SizedBox(
      width: widget.boardSize,
      height: widget.boardSize,
      child: AnimatedBuilder(
        animation: _blink,
        builder: (_, __) {
          final showOverlay = _blink.value < 0.5;

          return Stack(
            children: [
              /// HOME IMAGE (ALWAYS)
              Positioned.fill(
                child: Image.asset(
                  widget.theme.getHomeImage(widget.homeArea),
                  fit: BoxFit.cover,
                ),
              ),

              /// TURN FLASH
              if (isActiveHome && showOverlay)
                Positioned.fill(
                  child: Container(
                    color: activeColor!.withOpacity(0.35),
                  ),
                ),

              /// HOME PAWNS (ONLY IF PLAYER EXISTS)
              if (hasPlayer)
                for (int slot = 0; slot < offsets.length; slot++)
                  if (homeSlotMap.containsKey(slot))
                    Positioned(
                      left: widget.boardSize * offsets[slot].dx,
                      top: widget.boardSize * offsets[slot].dy,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () {
                          final piece = homeSlotMap[slot]!;
                          if (game.currentPlayer?.color !=
                              piece.color ||
                              game.phase !=
                                  GamePhase.selectingPiece) return;
                          game.movePiece(piece);
                        },
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          scale: shouldHighlightPawn ? 1.15 : 1.0,
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [

                              /// 🔥 Bottom Border Ring
                              if (shouldHighlightPawn)
                                Positioned(
                                  bottom: -3,
                                  child: Container(
                                    width: widget.boardSize * 0.12,
                                    height: widget.boardSize * 0.12,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                              /// Pawn Image
                              Image.asset(
                                widget.theme.getPawnImage(widget.homeArea),
                                width: widget.boardSize * 0.22,
                                height: widget.boardSize * 0.22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWinHome(
      double size,
      AssetTheme theme,
      int rank,
      ) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              theme.getHomeImage(widget.homeArea),
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '#$rank',
                  style: TextStyle(
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '🏆',
                  style: TextStyle(fontSize: size * 0.2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftHome(
      double size,
      AssetTheme theme,
      ) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              theme.getHomeImage(widget.homeArea),
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
                color: Colors.black.withOpacity(0.6)),
          ),
          Center(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.directions_run,
                  size: size * 0.3,
                  color: Colors.redAccent,
                ),
                Text(
                  "LEFT",
                  style: TextStyle(
                    fontSize: size * 0.18,
                    fontWeight:
                    FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildEmptyHome(
      double size,
      AssetTheme theme,
      ) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        theme.getHomeImage(widget.homeArea),
        fit: BoxFit.cover,
      ),
    );
  }
}


class CenterPassedPawnLayer extends StatelessWidget {
  const CenterPassedPawnLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    final theme = context.read<AssetThemeService>().theme;

    return LayoutBuilder(
      builder: (_, constraints) {
        final size = constraints.maxWidth;
        final pawnSize = size * 0.22;

        return Stack(
          children: game.players
              .expand<Widget>((player) {
            final finishedPawns =
            player.pieces.where((p) => p.isCompleted).toList();

            if (finishedPawns.isEmpty) return const <Widget>[];

            Offset base;
            switch (player.color) {
              case PlayerColor.red:
                base = Offset(size * 0.15, size * 0.55);
                break;
              case PlayerColor.green:
                base = Offset(size * 0.15, size * 0.15);
                break;
              case PlayerColor.yellow:
                base = Offset(size * 0.55, size * 0.15);
                break;
              case PlayerColor.blue:
                base = Offset(size * 0.55, size * 0.55);
                break;
            }

            return List.generate(finishedPawns.length, (i) {
              final dx = (i % 2) * pawnSize * 0.55;
              final dy = (i ~/ 2) * pawnSize * 0.55;

              return Positioned(
                left: base.dx + dx,
                top: base.dy + dy,
                child: Image.asset(
                  theme.getPawnImage(
                    GameHelper.homeAreaFromColor(player.color),
                  ),
                  width: pawnSize,
                  height: pawnSize,
                ),
              );
            });
          }).toList(),
        );
      },
    );
  }
}

