import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/board/board_config.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/piece.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/theme_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/pawn/online_pawn_widget.dart';
import 'package:provider/provider.dart';



class OnlinePawnLayer extends StatelessWidget {
  final double boardSize;

  const OnlinePawnLayer({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    return Selector<OnlineGameProvider, _PawnLayerState>(
      selector: (_, g) => _PawnLayerState(
        players: g.players,
        localPlayer: g.localPlayer,
        movingPieceId: g.movingPieceId,
        diceValue: g.diceValue,
        phase: g.phase,
        isMyTurn: g.isMyTurn,
        isConnected: g.isConnected,
        isAnimating: g.isAnimating,
        isWaitingForAck: g.isWaitingForAck,
      ),
      builder: (context, state, child) {
        if (state.players.isEmpty) return const SizedBox.shrink();

        final theme = context.read<AssetThemeService>().theme;
        final cellSize = BoardConfig.calculateCellSize(boardSize);
        final basePawnSize = BoardConfig.calculateBoardPawnSize(cellSize);
        
        final localPlayerDynamic = state.players.cast<dynamic>().firstWhere((p) => p.isLocalPlayer, orElse: () => null);
        final localColor = localPlayerDynamic?.color as PlayerColor?;
        final boardAngle = GameHelper.getBoardRotationAngle(localColor);
        final counterAngle = -boardAngle;

        final List<Widget> pawnWidgets = [];

        // ── 1. Target Indicators (Commented Out as Requested) ──
        /*
        if (state.isMyTurn && state.phase == GamePhase.selectingPiece && state.diceValue > 0) {
          for (final piece in state.localPlayer?.pieces ?? <Piece>[]) {
            if (GameHelper.canPieceMove(piece: piece, diceValue: state.diceValue, playerColor: piece.color)) {
              final area = GameHelper.homeAreaFromColor(piece.color);
              final nextPos = MovementHelper.calculateNextPosition(
                area: area,
                currentPos: piece.position,
                dice: state.diceValue,
              );

              if (nextPos != piece.position && nextPos >= 0) {
                final targetCenter = BoardConfig.getCellCenterOffsetOnline(nextPos, cellSize, localColor);
                
                pawnWidgets.add(
                  Positioned(
                    left: targetCenter.dx - (cellSize / 2),
                    top: targetCenter.dy - (cellSize / 2),
                    child: _TargetPulseIndicator(size: cellSize, color: piece.color),
                  ),
                );
              }
            }
          }
        }
        */

        // ── 2. Kill Indicators ──
        if (state.isMyTurn && state.phase == GamePhase.selectingPiece && state.diceValue > 0) {
          for (final piece in state.localPlayer?.pieces ?? <Piece>[]) {
             final area = GameHelper.homeAreaFromColor(piece.color);
             final nextPos = MovementHelper.calculateNextPosition(
               area: area,
               currentPos: piece.position,
               dice: state.diceValue,
             );
             
             if (nextPos >= 0 && !GameHelper.isSafePosition(nextPos)) {
               final opponentPieces = GameHelper.getOpponentPiecesAtPosition(
                 position: nextPos,
                 currentPlayer: state.localPlayer!,
                 allPlayers: state.players.cast<Player>().toList(),
               );
               
               if (opponentPieces.isNotEmpty && opponentPieces.length < 2) {
                 final killCenter = BoardConfig.getCellCenterOffsetOnline(nextPos, cellSize, localColor);
                 pawnWidgets.add(
                   Positioned(
                     left: killCenter.dx - (cellSize * 0.5),
                     top: killCenter.dy - (cellSize * 1.0),
                     child: const _KillAlertIcon(size: 35),
                   ),
                 );
               }
             }
          }
        }

        final Map<int, List<Piece>> cellMap = {};
        Piece? movingPiece;

        for (final p in state.players) {
          for (final piece in p.pieces) {
            if (piece.id == state.movingPieceId) {
              movingPiece = piece;
              continue;
            }
            if (piece.isHome) continue;
            final displayPos = piece.displayPositionPassingPieces;
            cellMap.putIfAbsent(displayPos, () => []).add(piece);
          }
        }

        // ── 3. Normal Pawns ──
        final List<Widget> pawns = cellMap.entries.expand((entry) {
          final position = entry.key;
          final pieces = entry.value;
          final cellCenter = BoardConfig.getCellCenterOffsetOnline(position, cellSize, localColor);
          final count = pieces.length;

          double sizeFactor = 1.0;
          if (count == 2) sizeFactor = 0.8;
          if (count == 3) sizeFactor = 0.73;
          if (count >= 4) sizeFactor = 0.65;

          return List.generate(pieces.length, (i) {
            final piece = pieces[i];
            final isActive = state.isMyTurn && 
                           state.phase == GamePhase.selectingPiece &&
                           !state.isAnimating && 
                           !state.isWaitingForAck &&
                           piece.color == localColor &&
                           GameHelper.canPieceMove(piece: piece, diceValue: state.diceValue, playerColor: piece.color);

            final pawnSize = basePawnSize * sizeFactor;
            final anchor = BoardConfig.pawnFootAnchor(pawnSize);
            final offset = piece.isFinished
                ? BoardConfig.getPassingPawnOffsetOnline(i, pieces.length, pawnSize, localColor)
                : BoardConfig.getCellMultiPawnPositionSetOnline(index: i, count: pieces.length, pawnSize: pawnSize, localColor: localColor);

            final bool isBeingKilled = piece.isBeingKilled;
            final animDuration = isBeingKilled
                ? const Duration(milliseconds: 100)
                : const Duration(milliseconds: 230);
            final animCurve = isBeingKilled
                ? Curves.linear
                : Curves.easeInOutQuad;

            return AnimatedPositioned(
              key: ValueKey(piece.id),
              duration: animDuration,
              curve: animCurve,
              left: cellCenter.dx - anchor.dx + offset.dx,
              top: cellCenter.dy - anchor.dy + offset.dy,
              child: OnlinePawnWidget(
                piece: piece,
                pawnSize: pawnSize,
                isActive: isActive,
                pawnImagePath: theme.getPawnImage(GameHelper.homeAreaFromColor(piece.color)),
                onTap: isActive ? () => context.read<OnlineGameProvider>().movePiece(piece) : null,
                counterRotation: counterAngle,
              ),
            );
          });
        }).toList();

        pawnWidgets.addAll(pawns);

        // ── 4. Moving Piece ──
        if (movingPiece != null && !movingPiece.isHome) {
          final displayPos = movingPiece.isFinished
              ? movingPiece.displayPositionPassingPieces
              : movingPiece.position;
          final cellCenter = BoardConfig.getCellCenterOffsetOnline(displayPos, cellSize, localColor);
          final anchor = BoardConfig.pawnFootAnchor(basePawnSize);
          final bool isMovingKilled = movingPiece.isBeingKilled;
          final movingDuration = isMovingKilled
              ? const Duration(milliseconds: 100)
              : const Duration(milliseconds: 230);
          final movingCurve = isMovingKilled
              ? Curves.linear
              : Curves.easeInOutQuad;

          pawnWidgets.add(
            AnimatedPositioned(
              key: ValueKey(movingPiece.id),
              duration: movingDuration,
              curve: movingCurve,
              left: cellCenter.dx - anchor.dx,
              top: cellCenter.dy - anchor.dy,
              child: OnlinePawnWidget(
                piece: movingPiece,
                pawnSize: basePawnSize,
                isActive: false,
                pawnImagePath: theme.getPawnImage(GameHelper.homeAreaFromColor(movingPiece.color)),
                counterRotation: counterAngle,
              ),
            ),
          );
        }

        return RepaintBoundary(
          child: Stack(
            clipBehavior: Clip.none,
            children: pawnWidgets,
          ),
        );
      },
    );
  }
}

class _PawnLayerState {
  final List<Player> players;
  final Player? localPlayer;
  final String? movingPieceId;
  final int diceValue;
  final GamePhase phase;
  final bool isMyTurn;
  final bool isConnected;
  final bool isAnimating;
  final bool isWaitingForAck;

  _PawnLayerState({
    required this.players,
    this.localPlayer,
    this.movingPieceId,
    required this.diceValue,
    required this.phase,
    required this.isMyTurn,
    required this.isConnected,
    required this.isAnimating,
    required this.isWaitingForAck,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _PawnLayerState &&
          runtimeType == other.runtimeType &&
          players == other.players &&
          movingPieceId == other.movingPieceId &&
          diceValue == other.diceValue &&
          phase == other.phase &&
          isMyTurn == other.isMyTurn &&
          isAnimating == other.isAnimating &&
          isWaitingForAck == other.isWaitingForAck &&
          isConnected == other.isConnected;

  @override
  int get hashCode => Object.hash(players, movingPieceId, diceValue, phase, isMyTurn, isConnected, isAnimating, isWaitingForAck);
}

class _TargetPulseIndicator extends StatelessWidget {
  final double size;
  final PlayerColor color;
  const _TargetPulseIndicator({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      child: Container(
        width: size * 0.75,
        height: size * 0.75,
        decoration: BoxDecoration(
          color: GameHelper.uiColorFromPlayerColor(color).withOpacity(0.3),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.8),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: GameHelper.uiColorFromPlayerColor(color).withOpacity(0.4),
              blurRadius: 8,
              spreadRadius: 1,
            )
          ],
        ),
      ),
    );
  }
}

class _KillAlertIcon extends StatefulWidget {
  final double size;
  const _KillAlertIcon({required this.size});

  @override
  State<_KillAlertIcon> createState() => _KillAlertIconState();
}

class _KillAlertIconState extends State<_KillAlertIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.2).animate(_ctrl),
      child: Icon(Icons.gps_fixed, color: Colors.redAccent, size: widget.size),
    );
  }
}
