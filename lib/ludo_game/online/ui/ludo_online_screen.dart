import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_provider.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/service/agora_service.dart';
import 'package:ludo_game/ludo_game/online/ui/ludo_board_design/online_ludo_board.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_game_setting_screen.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_winner_popup.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:ludo_game/ludo_game/ui/ludo_home_screen.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/game_setting_toggle_btn_widget.dart';
import 'package:ludo_game/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';


class OnlineLudoScreen extends StatefulWidget {
  const OnlineLudoScreen({super.key});

  @override
  State<OnlineLudoScreen> createState() => _OnlineLudoScreenState();
}

class _OnlineLudoScreenState extends State<OnlineLudoScreen>  with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AudioService.instance.bgMusicEnabled) {
      AudioService.instance.playBgMusic();
    }
    
    // Start chat simulation for attractive UI testing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnlineGameProvider>().startChatSimulation();
    });
  }

  void _onBackPressed() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ExitGameBottomSheet(
        onTap: () {
          final game = context.read<OnlineGameProvider>();
          final userId = context.read<UserProvider>();
          final voice = context.read<VoiceProvider>();

          voice.leaveVoice();
          game.leaveRoom(userId.userId);
          Navigator.pushReplacement(context,CupertinoPageRoute(builder: (context)=>LudoHomeScreen()));
        },
      ),





































    );
  }

  void _showOptionsMenu(BuildContext context) {

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: context.read<AudioProvider>(),
          child: const GameOnlineSettingSheet(),
        );
      },
    );
  }

  @override
  void dispose() {
    AudioService.instance.pauseBgMusic();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final audio = AudioService.instance;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      audio.pauseBgMusic();
    }
    if (state == AppLifecycleState.resumed) {
      if (audio.bgMusicEnabled) audio.playBgMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBackPressed();
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(Assets.assets.uiImage.ludobg.path),
                fit: BoxFit.fill,
              ),
            ),
            child: Stack(
              alignment: AlignmentGeometry.center,
              children: [
                // ── BOARD ──
                const Center(child: OnlineLudoBoard()),

                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 16,
                  child: GameSettingMenuBtn(
                    onTap: () => _showOptionsMenu(context),
                  ),
                ),

                // ── DISCONNECTED BANNER ──
                if (!game.isConnected)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 60,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade700,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:  Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          ConstText(text:
                            'Reconnecting...',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                          ),
                        ],
                      ),
                    ),
                  ),

                if (game.phase == GamePhase.gameOver)
                  OnlineWinnerPopUp(),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

