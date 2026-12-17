import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_provider.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/service/agora_service.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_board_design/online_ludo_board.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_disqualified_modal.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_game_setting_screen.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_winner_popup.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/game_setting_toggle_btn_widget.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';

class OnlineLudoScreen extends StatefulWidget {
  const OnlineLudoScreen({super.key});

  @override
  State<OnlineLudoScreen> createState() => _OnlineLudoScreenState();
}

class _OnlineLudoScreenState extends State<OnlineLudoScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AudioService.instance.bgMusicEnabled) {
      AudioService.instance.playBgMusic();
    }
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
          Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context) => const NewLudoHomeScreen()));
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
    final topPadding = MediaQuery.of(context).padding.top;
    final game = context.watch<OnlineGameProvider>();

    if (game.errorMsg != null &&
        (game.errorMsg!.contains('finished') ||
            game.errorMsg!.contains('FINISHED') ||
            game.errorMsg!.contains('not found'))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final err = game.errorMsg;
        game.clearError();
        context.read<ProfileProvider>().fetchProfile();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          Navigator.pushReplacement(
            context,
            CupertinoPageRoute(builder: (_) => const NewLudoHomeScreen()),
          );
        }
        AppToast.showError(context, err ?? 'Match already finished');
      });
    }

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
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/uiImage/ludobg.png'),
                fit: BoxFit.fill,
              ),
            ),
            child: Stack(
              alignment: AlignmentGeometry.center,
              children: [
                // ── BOARD (Static part) ──
                const RepaintBoundary(child: Center(child: OnlineLudoBoard())),

                // ── TOP EXTREME LEFT: ULTRA COMPACT LIVE SCORE LEADERBOARD WIDGET ──
                Positioned(
                  top: topPadding + 10,
                  left: 0,
                  child: const OnlineLiveScoreLeaderboardCard(),
                ),

                // ── TOP CENTER: 5-MINUTE TOTAL MATCH TIMER (RECONNECTION PROOF) ──
                Positioned(
                  top: topPadding + 10,
                  child: const OnlineMatchTotalTimerWidget(),
                ),

                // ── TOP RIGHT: GAME SETTINGS BUTTON ──
                Positioned(
                  top: topPadding + 12,
                  right: 16,
                  child: GameSettingMenuBtn(
                    onTap: () => _showOptionsMenu(context),
                  ),
                ),

                // ── WINNER POPUP (Selective rebuild) ──
                Selector<OnlineGameProvider, GamePhase>(
                  selector: (_, p) => p.phase,
                  builder: (context, phase, child) {
                    if (phase != GamePhase.gameOver) return const SizedBox.shrink();
                    return OnlineWinnerPopUp();
                  },
                ),

                // ── DISQUALIFICATION POPUP (Selective rebuild) ──
                Selector<OnlineGameProvider, bool>(
                  selector: (_, p) => p.isLocalDisqualified,
                  builder: (context, isDisqualified, child) {
                    if (!isDisqualified) return const SizedBox.shrink();
                    return const OnlineDisqualifiedModal();
                  },
                ),

                // ── NO INTERNET WARNING BANNER (Only shows when offline) ──
                Positioned(
                  bottom: 12,
                  left: 20,
                  right: 20,
                  child: Selector<OnlineGameProvider, bool>(
                    selector: (_, p) => p.isConnected,
                    builder: (context, isConnected, child) {
                      if (isConnected) return const SizedBox.shrink();

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7F1D1D).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEF4444)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No Internet Connection. Reconnecting...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
                        ),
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

// ═════════════════════════════════════════════════════════════════════
// OnlineMatchTotalTimerWidget — TOP CENTER 5-MINUTE TOTAL MATCH TIMER
// ═════════════════════════════════════════════════════════════════════
class OnlineMatchTotalTimerWidget extends StatelessWidget {
  const OnlineMatchTotalTimerWidget({super.key});

  String _formatMatchTime(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final remaining = game.matchRemainingSeconds;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: remaining <= 30 ? const Color(0xFFFF453A) : const Color(0xFFFFD700).withOpacity(0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 15,
            color: remaining <= 30 ? const Color(0xFFFF453A) : const Color(0xFFFFD700),
          ),
          const SizedBox(width: 6),
          Text(
            _formatMatchTime(remaining),
            style: TextStyle(
              color: remaining <= 30 ? const Color(0xFFFF453A) : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// OnlineLiveScoreLeaderboardCard — ULTRA COMPACT EXTREME LEFT SCOREBOARD
// ═════════════════════════════════════════════════════════════════════
class OnlineLiveScoreLeaderboardCard extends StatefulWidget {
  const OnlineLiveScoreLeaderboardCard({super.key});

  @override
  State<OnlineLiveScoreLeaderboardCard> createState() => _OnlineLiveScoreLeaderboardCardState();
}

class _OnlineLiveScoreLeaderboardCardState extends State<OnlineLiveScoreLeaderboardCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final players = [...game.players];

    if (players.isEmpty) return const SizedBox.shrink();

    // Sort players by live score in descending order (#1 Leader on top)
    players.sort((a, b) => b.score.compareTo(a.score));

    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: _isExpanded ? 10 : 5,
          vertical: _isExpanded ? 8 : 4,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A).withOpacity(0.92),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(14),
            bottomRight: Radius.circular(14),
          ),
          border: Border.all(
            color: const Color(0xFFFFD700).withOpacity(0.5),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 8,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: _isExpanded
            ? _buildExpandedContent(players)
            : _buildCollapsedContent(players),
      ),
    );
  }

  // ── COLLAPSED STATE: Ultra Narrow Vertical Capsule (~42px width) ──
  Widget _buildCollapsedContent(List<dynamic> players) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header Row: 🔴 ▶
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) => Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.redAccent,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(_pulseCtrl.value),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFFFD700),
              size: 13,
            ),
          ],
        ),

        const SizedBox(height: 3),

        // Vertical Ultra-Compact Scores (Highest Score on Top #1)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: List.generate(players.length, (i) {
            final p = players[i];
            final pColor = GameHelper.uiColorFromPlayerColor(p.color);
            final isLeader = i == 0 && p.score > 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pColor,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${p.score}',
                    style: TextStyle(
                      color: isLeader ? const Color(0xFFFFD700) : (p.isLocalPlayer ? const Color(0xFFFFD700) : Colors.white),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  // ── EXPANDED STATE: Detailed Vertical Leaderboard List with Usernames ──
  Widget _buildExpandedContent(List<dynamic> players) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Header Row ──
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) => Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.redAccent,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(_pulseCtrl.value),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'LIVE SCORE',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_left_rounded,
              color: Color(0xFFFFD700),
              size: 16,
            ),
          ],
        ),

        const SizedBox(height: 6),

        // ── Sorted Active Players Score List (Top to Bottom) ──
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: List.generate(players.length, (index) {
            final player = players[index];
            final playerColor = GameHelper.uiColorFromPlayerColor(player.color);
            final isLeader = index == 0 && player.score > 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '#${index + 1}',
                    style: TextStyle(
                      color: isLeader ? const Color(0xFFFFD700) : Colors.white60,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(width: 4),

                  // Player Color Dot
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: playerColor,
                    ),
                  ),
                  const SizedBox(width: 6),

                  SizedBox(
                    width: 52,
                    child: Text(
                      player.isLocalPlayer ? 'You' : player.name,
                      style: TextStyle(
                        color: player.isLocalPlayer ? const Color(0xFFFFD700) : Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '${player.score}',
                    style: TextStyle(
                      color: isLeader ? const Color(0xFFFFD700) : Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
