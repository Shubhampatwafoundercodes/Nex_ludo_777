import 'package:flutter/material.dart';
import 'package:nex_ludo_777/generated/assets.dart';
import 'package:nex_ludo_777/ludo_game/constant/board/board_config.dart';
import 'package:nex_ludo_777/ludo_game/constant/board/board_structure.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/widget/board_cell_widget.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/theme_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/dice/online_dice_layer.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_board_design/online_ludo_home_layout.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/pawn/online_pawn_layer.dart';
import 'package:provider/provider.dart';


// ================================================================

class OnlineLudoBoard extends StatefulWidget {
  const OnlineLudoBoard({super.key});

  @override
  State<OnlineLudoBoard> createState() => _OnlineLudoBoardState();
}

class _OnlineLudoBoardState extends State<OnlineLudoBoard> {





  @override
  Widget build(BuildContext context) {
    final theme = context.watch<AssetThemeService>().theme;
    final game = context.watch<OnlineGameProvider>();

    final cells = BoardStructure.getAllCells();


    final localPlayer = game.players.cast<dynamic>().firstWhere((p) => p.isLocalPlayer, orElse: () => null);

    final localColor = localPlayer?.color as PlayerColor?;
    final rotationAngle = GameHelper.getBoardRotationAngle(localColor);


    return LayoutBuilder(
      builder: (context, constraints) {
        final size = BoardConfig.calculateBoardSize(
          constraints.maxWidth,
          constraints.maxHeight,
        );

        return Center(
            child: SizedBox(
              // width: size,
              // height: size,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: rotationAngle,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        color: theme.backgroundColor,
                        border: Border.all(
                          color: theme.boardBorderColor,
                          width: 3,
                        ),
                        image: DecorationImage(
                          image: AssetImage(Assets.assets.images.boards.classicBoard.path),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Stack(
                          children: [
                            GridView.count(
                              crossAxisCount: BoardConfig.boardSize,
                              crossAxisSpacing: 0,
                              mainAxisSpacing: 0,
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              children: cells.map((cell) => BoardCellWidget(cell: cell)).toList(),
                            ),
                            OnlineLudoHomeLayout(
                              boardSize: size,
                              theme: theme,
                            ),
                            OnlinePawnLayer(boardSize: size),
                          ],
                        ),
                      ),
                    ),
                  ),
                  OnlineDiceLayer(boardSize: size,localColor: localColor,),
                ],
              ),
            ),
        );
      },
    );
  }
}