import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/board/board_config.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';
import 'package:ludo_game/ludo_game/constant/widget/pawn_widget.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:provider/provider.dart';

// ──────────────────────────────────────────────────────────
// ONLINE PAWN LAYER
// OfflinePawnLayer ka exact mirror
// 🔑 Sirf 2 cheezein alag:
//   1. context.watch<OnlineGameProvider>()
//   2. isActive = game.canSelectPiece(piece)
//      (isMyTurn + socketId + phase + canMove sab ek mein)
// ──────────────────────────────────────────────────────────
class OnlinePawnLayer extends StatelessWidget {
  final double boardSize;
  const OnlinePawnLayer({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    final game  = context.watch<OnlineGameProvider>();
    if (!game.isGameStarted) return const SizedBox();
    final theme = context.read<AssetThemeService>().theme;

    final cellSize     = BoardConfig.calculateCellSize(boardSize);
    final basePawnSize = BoardConfig.calculateBoardPawnSize(cellSize);

    // Moving piece separately track karo
    Piece? movingPiece;
    for (final p in game.players) {
      for (final piece in p.pieces) {
        if (piece.id == game.movingPieceId) {
          movingPiece = piece;
          break;
        }
      }
      if (movingPiece != null) break;
    }

    // Moving piece ko cellMap mein mat daalo
    final Map<int, List<Piece>> cellMap = {};
    for (final p in game.players) {
      for (final piece in p.pieces) {
        if (piece.isHome) continue;
        if (piece.id == game.movingPieceId) continue;
        final displayPos = piece.displayPositionPassingPieces;
        cellMap.putIfAbsent(displayPos, () => []).add(piece);
      }
    }

    // Normal pawns
    final List<Widget> pawnWidgets = cellMap.entries.expand((entry) {
      final position = entry.key;
      final pieces   = entry.value;

      final cellCenter = BoardConfig.getCellCenterOffset(position, cellSize);
      final count      = pieces.length;

      double sizeFactor = 1.0;
      if (count == 2) sizeFactor = 0.8;
      if (count == 3) sizeFactor = 0.73;
      if (count >= 4) sizeFactor = 0.65;

      final sorted = [...pieces]
        ..sort((a, b) {
          if (a.position != b.position) return a.position.compareTo(b.position);
          final cur     = game.currentPlayer?.color;
          final aActive = a.color == cur;
          final bActive = b.color == cur;
          if (aActive && !bActive) return 1;
          if (!aActive && bActive) return -1;
          return 0;
        });

      return List.generate(pieces.length, (i) {
        final piece = sorted[sorted.length - 1 - i];

        // 🔑 Online mein sirf canSelectPiece use karo
        // Offline mein isHumanTurn + isCurrentPlayerPiece + phase alag tha
        final isActive = game.canSelectPiece(piece);

        final pawnSize = basePawnSize * sizeFactor;
        final anchor   = BoardConfig.pawnFootAnchor(pawnSize);

        final offset = piece.isFinished
            ? BoardConfig.getPassingPawnOffset(i, pieces.length, pawnSize)
            : BoardConfig.getCellMultiPawnPositionSet(
          index: i,
          count: pieces.length,
          pawnSize: pawnSize,
        );

        return AnimatedPositioned(
          key: ValueKey(piece.id),
          duration: piece.isBeingKilled
              ? const Duration(milliseconds: 35)
              : const Duration(milliseconds: 250),
          curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
          left: cellCenter.dx - anchor.dx + offset.dx,
          top:  cellCenter.dy - anchor.dy + offset.dy,
          child: PawnWidget(
            piece: piece,
            pawnSize: pawnSize,
            isActive: isActive,
            pawnImagePath: theme.getPawnImage(
              GameHelper.homeAreaFromColor(piece.color),
            ),
            onTap: isActive ? () => game.movePiece(piece) : null,
          ),
        );
      });
    }).toList();

    // Moving pawn — sabse last (sabke upar)
    if (movingPiece != null) {
      final piece      = movingPiece;
      final displayPos = piece.displayPositionPassingPieces;
      final cellCenter = BoardConfig.getCellCenterOffset(displayPos, cellSize);
      final pawnSize   = basePawnSize;
      final anchor     = BoardConfig.pawnFootAnchor(pawnSize);

      pawnWidgets.add(
        AnimatedPositioned(
          key: ValueKey(piece.id),
          duration: piece.isBeingKilled
              ? const Duration(milliseconds: 35)
              : const Duration(milliseconds: 250),
          curve: piece.isBeingKilled ? Curves.linear : Curves.easeOutBack,
          left: cellCenter.dx - anchor.dx,
          top:  cellCenter.dy - anchor.dy,
          child: PawnWidget(
            piece: piece,
            pawnSize: pawnSize,
            isActive: false,
            pawnImagePath: theme.getPawnImage(
              GameHelper.homeAreaFromColor(piece.color),
            ),
            onTap: null,
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: pawnWidgets);
  }
}