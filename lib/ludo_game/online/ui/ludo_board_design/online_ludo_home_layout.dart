// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/board/board_config.dart';
import 'package:ludo_game/ludo_game/constant/board/board_structure.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/constant/themes/ludo_board_theme.dart';
import 'package:ludo_game/ludo_game/constant/widget/board_home_pawn_circular_animated.dart';
import 'package:ludo_game/ludo_game/constant/widget/pawn_widget.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

class OnlineLudoHomeLayout extends StatelessWidget {
  final double boardSize;
  final AssetTheme theme;

  const OnlineLudoHomeLayout({
    super.key,
    required this.boardSize,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final double homeSize = BoardConfig.calculateHomeSectionSize(boardSize);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.green,
              theme: theme,
            ),
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.yellow,
              theme: theme,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OnlineLudoHomeSection(
              boardSize: homeSize,
              homeArea: HomeArea.red,
              theme: theme,
            ),
            OnlineLudoHomeSection(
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

// ════════════════════════════════════════════════════════════════
// OnlineLudoHomeSection
// ════════════════════════════════════════════════════════════════

class OnlineLudoHomeSection extends StatefulWidget {
  final HomeArea homeArea;
  final double boardSize;
  final AssetTheme theme;

  const OnlineLudoHomeSection({
    super.key,
    required this.homeArea,
    required this.boardSize,
    required this.theme,
  });

  @override
  State<OnlineLudoHomeSection> createState() => _OnlineLudoHomeSectionState();
}

class _OnlineLudoHomeSectionState extends State<OnlineLudoHomeSection> with TickerProviderStateMixin {
  late final AnimationController _blink;
  late final AnimationController _rotation;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _blink.dispose();
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    final Player? player = game.players
        .where((p) => GameHelper.homeAreaFromColor(p.color) == widget.homeArea)
        .cast<Player?>()
        .firstOrNull;

    final bool hasPlayer = player != null;

    if (!hasPlayer) {
      return _buildEmptyHome(widget.boardSize, widget.theme);
    }

    if (player.hasLeft) {
      return _buildLeftHome(widget.boardSize, widget.theme);
    }

    final bool hasWon = player.hasWon || game.getRankOf(player.id) != null;
    final int? rank = game.getRankOf(player.id);

    if (hasWon && rank != null) {
      return _buildWinHome(widget.boardSize, widget.theme, rank);
    }

    final activeColor = GameHelper.uiColorFromPlayerColor(player.color);
    final offsets = BoardConfig.commonHomePawnOffsets;

    final Map<int, Piece> homeSlotMap = {
      for (final p in player.pieces)
        if (p.isHome && !p.isCompleted) p.homeSlotIndex: p,
    };

    // ── Blink logic — offline jaisa ──
    final bool isActiveHome =
        game.currentPlayer != null &&
            GameHelper.homeAreaFromColor(game.currentPlayer!.color) ==
                widget.homeArea &&
            game.phase == GamePhase.waitingForDice;

    if (isActiveHome && !_blink.isAnimating) {
      _blink.repeat();
    } else if (!isActiveHome && _blink.isAnimating) {
      _blink.stop();
      _blink.value = 0;
    }

    final bool shouldHighlightPawn =
        hasPlayer &&
            game.isMyTurn &&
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
              // ── HOME IMAGE ──
              Positioned.fill(
                child: Image.asset(
                  widget.theme.getHomeImage(widget.homeArea),
                  fit: BoxFit.fill,
                ),
              ),

              if (isActiveHome && showOverlay)
                Positioned.fill(
                  child: Container(
                    color: activeColor.withOpacity(0.35),
                  ),
                ),

              for (int slot = 0; slot < offsets.length; slot++)
                if (homeSlotMap.containsKey(slot))
                  Builder(
                    builder: (_) {
                      final piece = homeSlotMap[slot]!;

                      final startOffset = Offset(
                        widget.boardSize * offsets[slot].dx,
                        widget.boardSize * offsets[slot].dy,
                      );

                      final cellSize =
                      BoardConfig.calculateCellSize(widget.boardSize);

                      final startCell =
                      BoardStructure.getStartingPosition(widget.homeArea)!;

                      final cellCenter =
                      BoardConfig.getCellCenterOffset(startCell, cellSize);

                      return Stack(
                        children: [
                          // ── HOME SLOT PAWN ──
                          if (game.movingPieceId != piece.id)
                            Positioned(
                              left: startOffset.dx,
                              top: startOffset.dy,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () {
                                  // ── ONLINE DIFFERENCE ──
                                  // Offline: bot check tha
                                  // Online:  canSelectPiece check — isMyTurn + phase + color
                                  if (!game.canSelectPiece(piece)) return;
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
                                      // ── Bottom Border Ring ──
                                      if (shouldHighlightPawn)
                                        Positioned(
                                          bottom: -3,
                                          child: Container(
                                            width: widget.boardSize * 0.12,
                                            height: widget.boardSize * 0.12,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                              BorderRadius.circular(50),
                                              border: Border.all(
                                                color: Colors.black,
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),

                                      // ── Rotating dotted border ──
                                      if (shouldHighlightPawn)
                                        Positioned(
                                          bottom: -6,
                                          child: RotationTransition(
                                            turns: _rotation,
                                            child: CustomPaint(
                                              size: Size(
                                                widget.boardSize * 0.16,
                                                widget.boardSize * 0.16,
                                              ),
                                              painter: DottedCirclePainter(
                                                color: Colors.black,
                                                strokeWidth: 3,
                                                dashCount: 14,
                                              ),
                                            ),
                                          ),
                                        ),

                                      // ── Pawn Image ──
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

                          // ── Animated pawn leaving home ──
                          if (game.movingPieceId == piece.id)
                            HomePawnAnimated(
                              piece: piece,
                              size: widget.boardSize * 0.22,
                              pawnImage:
                              widget.theme.getPawnImage(widget.homeArea),
                              startOffset: startOffset,
                              endOffset: Offset(
                                cellCenter.dx - widget.boardSize * 0.11,
                                cellCenter.dy - widget.boardSize * 0.11,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
            ],
          );
        },
      ),
    );
  }

  // ── WIN HOME — offline jaisa ──
  Widget _buildWinHome(double size, AssetTheme theme, int rank) {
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
                ConstText(
                  text: '#$rank',
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                ConstText(text: '🏆', fontSize: size * 0.2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── LEFT HOME — offline jaisa ──
  Widget _buildLeftHome(double size, AssetTheme theme) {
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
            child: Container(color: Colors.black.withOpacity(0.6)),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.directions_run,
                  size: size * 0.3,
                  color: Colors.redAccent,
                ),
                ConstText(
                  text: 'LEFT',
                  fontSize: size * 0.18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── EMPTY HOME — offline jaisa ──
  Widget _buildEmptyHome(double size, AssetTheme theme) {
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