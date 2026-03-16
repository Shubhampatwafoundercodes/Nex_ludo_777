import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/widget/dice_widget.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:provider/provider.dart';

// ================================================================

class OnlineDiceLayer extends StatelessWidget {
  final double boardSize;

  const OnlineDiceLayer({super.key, required this.boardSize});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    if (!game.isGameStarted) return const SizedBox();

    const positions = {
      PlayerColor.red:    Alignment.bottomLeft,
      PlayerColor.green:  Alignment.topLeft,
      PlayerColor.yellow: Alignment.topRight,
      PlayerColor.blue:   Alignment.bottomRight,
    };

    // ── Padding logic — offline se exact same ──
    final screenSize = MediaQuery.of(context).size;
    final shortestSide = screenSize.shortestSide;

    double horizontalPadding, verticalPadding;
    if (shortestSide < 360) {
      horizontalPadding = boardSize * 0.04;
      verticalPadding   = boardSize * 0.2;
    } else if (shortestSide < 400) {
      horizontalPadding = boardSize * 0.05;
      verticalPadding   = boardSize * 0.27;
    } else {
      horizontalPadding = boardSize * 0.06;
      verticalPadding   = boardSize * 0.3;
    }

    return Stack(
      children: game.players.map((player) {
        final isActive = game.currentPlayer?.id == player.id;
        final isRanked = game.getRankOf(player.id) != null;

        // ── shouldHide — offline se exact same logic ──
        // hasLeft/hasWon/isRanked/gameOver pe dice hide karo
        final shouldHide = player.hasLeft ||
            player.hasWon ||
            isRanked ||
            game.phase == GamePhase.gameOver;

        if (shouldHide) return const SizedBox();

        // ── ONLINE DIFFERENCE: isMyTurn check ──
        // Offline mein: isHuman && isActive → canRoll
        // Online mein:  isMyTurn && isActive → canRoll
        // (online mein sab human hain, bot nahi hote)
        final canRoll = isActive &&
            game.isMyTurn &&
            game.phase == GamePhase.waitingForDice;

        final value = game.diceValue <= 0 ? 1 : game.diceValue;
        final color = GameHelper.uiColorFromPlayerColor(player.color);

        return Align(
          alignment: positions[player.color]!,
          child: Padding(
            padding: EdgeInsets.only(
              left: player.color == PlayerColor.red ||
                  player.color == PlayerColor.green
                  ? horizontalPadding
                  : 0,
              right: player.color == PlayerColor.blue ||
                  player.color == PlayerColor.yellow
                  ? horizontalPadding
                  : 0,
              top: player.color == PlayerColor.green ||
                  player.color == PlayerColor.yellow
                  ? verticalPadding
                  : 0,
              bottom: player.color == PlayerColor.red ||
                  player.color == PlayerColor.blue
                  ? verticalPadding
                  : 0,
            ),
            child: GestureDetector(
              onTap: canRoll ? () => game.rollDice() : null,
              child: DiceWidget(
                value: value,
                shouldRoll: isActive && game.phase == GamePhase.diceRolling,
                onRollComplete: () {
                  if (isActive) {
                    game.onDiceAnimationComplete();
                  }
                },
                borderColor: color,
                canRoll: canRoll,
                showImage: isActive,
                playerName: player.name,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}