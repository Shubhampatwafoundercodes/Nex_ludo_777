import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/ludo_board.dart';
import 'package:provider/provider.dart';

class LudoSetupScreen extends StatelessWidget {
  const LudoSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final setup = context.watch<SetupProvider>();

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _playerCountButtons(context),
            if (setup.playerCount == 2) _twoPlayerUI(context),
            if (setup.playerCount == 3) _threePlayerUI(context),
            if (setup.playerCount == 4) _startButton(context),
          ],
        ),
      ),
    );
  }

  Widget _playerCountButtons(BuildContext context) {
    final setup = context.read<SetupProvider>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [2, 3, 4].map((c) {
        return Padding(
          padding: const EdgeInsets.all(8),
          child: ElevatedButton(
            onPressed: () => setup.selectPlayerCount(c),
            child: Text('$c Players'),
          ),
        );
      }).toList(),
    );
  }

  Widget _twoPlayerUI(BuildContext context) {
    final setup = context.watch<SetupProvider>();
    return Column(
      children: [
        const Text('SELECT SIDE'),
        ElevatedButton(
          onPressed: () =>
              setup.selectTwoPlayerPair(PlayerColor.red),
          child: const Text('RED vs YELLOW'),
        ),
        ElevatedButton(
          onPressed: () =>
              setup.selectTwoPlayerPair(PlayerColor.green),
          child: const Text('GREEN vs BLUE'),
        ),
        if (setup.selectedPairPrimary != null)
          _startButton(context),
      ],
    );
  }

  Widget _threePlayerUI(BuildContext context) {
    final setup = context.watch<SetupProvider>();
    return Column(
      children: List.generate(3, (i) {
        return DropdownButton<PlayerColor>(
          value: setup.threePlayerColors[i],
          items: PlayerColor.values
              .map(
                (c) => DropdownMenuItem(
              value: c,
              child: Text(GameHelper.colorName(c)),
            ),
          )
              .toList(),
          onChanged: (v) =>
              setup.selectThreePlayerColor(i, v!),
        );
      })
        ..add(_startButton(context)),
    );
  }

  Widget _startButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        final setup = context.read<SetupProvider>();
        final colors = setup.finalColors;

        final players = colors.asMap().entries.map((e) {
          return Player.create(
            id: 'p${e.key + 1}',
            name: 'Player ${e.key + 1}',
            color: e.value,
            isLocalPlayer: e.key == 0,
          );
        }).toList();

        context.read<OfflineGameProvider>().startGame(players);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LudoScreen(),
          ),
        );
      },
      child: const Text('START GAME'),
    );
  }
}
