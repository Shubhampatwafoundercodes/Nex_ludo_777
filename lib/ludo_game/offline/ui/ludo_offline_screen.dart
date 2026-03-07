
import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/widget/game_setting_sheet.dart';
import 'package:ludo_game/ludo_game/offline/ui/widget/winner_popup.dart';
import 'package:provider/provider.dart';
import 'ludo_board_design/offline_ludo_board.dart';

class LudoOfflineScreen extends StatefulWidget {
  const LudoOfflineScreen({super.key});

  @override
  State<LudoOfflineScreen> createState() => _LudoOfflineScreenState();
}

class _LudoOfflineScreenState extends State<LudoOfflineScreen> {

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
      builder: (_) => GameOfflineSettingSheet(),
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
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                right: 16,
                child: GameOfflineSettingMenuBtn(onTap: () => _showOptionsMenu(context)),
              ),
              if (game.phase == GamePhase.gameOver)
                GameOfflineWinnerPopUp(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}