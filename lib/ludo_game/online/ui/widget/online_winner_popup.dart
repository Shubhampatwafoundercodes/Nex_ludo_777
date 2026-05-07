// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/game_winner_popup.dart';
import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';



class OnlineWinnerPopUp extends StatelessWidget {
  const OnlineWinnerPopUp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final all  = game.players;

    final ranked = all
        .where((p) => game.getRankOf(p.id) != null)
        .toList()
      ..sort((a, b) =>
          game.getRankOf(a.id)!.compareTo(game.getRankOf(b.id)!));

    final unranked = all
        .where((p) => game.getRankOf(p.id) == null && !p.hasLeft)
        .toList();

    final left = all.where((p) => p.hasLeft).toList();

    void leaveAndGoHome() {
      final userId = context.read<UserProvider>();

      game.leaveRoom(userId.userId.toString());
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LudoHomeScreen()),
            (route) => false,
      );
    }

    return GameWinnerPopUp(
      ranked: ranked,
      unranked: unranked,
      leftPlayers: left,
      getRank: (p) => game.getRankOf(p.id),
      onHome: leaveAndGoHome,
    );
  }
}