import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/generated/assets.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_provider.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/service/agora_service.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_board_design/online_ludo_board.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_game_setting_screen.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_winner_popup.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/game_setting_toggle_btn_widget.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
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
    
    // Start chat simulation commented out as requested
    /*
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnlineGameProvider>().startChatSimulation();
    });
    */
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
          Navigator.pushReplacement(context,CupertinoPageRoute(builder: (context)=>const NewLudoHomeScreen()));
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
    AudioService.instance.stopBgMusic();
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
                // ── BOARD (Static part) ──
                const RepaintBoundary(child: Center(child: OnlineLudoBoard())),

                Positioned(
                  top: MediaQuery.of(context).padding.top + 12,
                  right: 16,
                  child: GameSettingMenuBtn(
                    onTap: () => _showOptionsMenu(context),
                  ),
                ),

                /* ── REMOVED REDUNDANT SOCKET BANNER - GLOBAL INTERNET CHECKER ADDED ──
                Selector<OnlineGameProvider, bool>(
                  selector: (_, p) => p.isConnected,
                  builder: (context, isConnected, child) {
                    if (isConnected) return const SizedBox.shrink();
                    return Positioned(...)
                ),
                */

                // ── WINNER POPUP (Selective rebuild) ──
                Selector<OnlineGameProvider, GamePhase>(
                  selector: (_, p) => p.phase,
                  builder: (context, phase, child) {
                    if (phase != GamePhase.gameOver) return const SizedBox.shrink();
                    return OnlineWinnerPopUp();
                  },
                ),

                // ── PING INDICATOR ──
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Selector<OnlineGameProvider, int>(
                    selector: (_, p) => p.ping,
                    builder: (context, ping, child) {
                      Color pingColor = Colors.green;
                      if (ping > 150) pingColor = Colors.orange;
                      if (ping > 300) pingColor = Colors.red;

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.network_check, color: pingColor, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  'PING: ${ping}ms',
                                  style: TextStyle(
                                    color: pingColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

