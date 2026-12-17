import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_online_screen.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/lifetime_cashback_dialog.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/account_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/edit_profile_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/account_view.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/common_app_header.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_bottom_nav_bar.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_view_content.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/tournament_view.dart';
import 'package:nex_ludo_777/ludo_game/ui/notifications/notifications_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/turbo/ludo_turbo_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';

class NewLudoHomeScreen extends StatefulWidget {
  const NewLudoHomeScreen({super.key});

  @override
  State<NewLudoHomeScreen> createState() => _NewLudoHomeScreenState();
}

class _NewLudoHomeScreenState extends State<NewLudoHomeScreen> {
  int _currentIndex = 0;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    AudioService.instance.stopBgMusic();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profile = context.read<ProfileProvider>();

      // ALWAYS fetch profile on returning to home so wallet balance & stats update!
      profile.fetchProfile();

      // Only fetch banners once if not already cached
      if (profile.banners.isEmpty) {
        profile.fetchBanners();
      }

      // Only fetch payout details once if not already loaded
      if (profile.payoutDetails == null) {
        profile.fetchPayoutDetails();
      }

      // Only fetch settings/legal policies once if not already cached
      if (profile.privacyPolicy.isEmpty) {
        profile.fetchSettings();
      }

      // Show first-time / app-open deposit cashback promo popup dialog
      LifetimeCashbackDialog.show(context);
    });
  }

  void _safeNavigate(VoidCallback action) {
    if (_isNavigating) return;
    _isNavigating = true;
    action();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _isNavigating = false;
    });
  }

  void _rejoinActiveMatch(String roomCode) {
    _safeNavigate(() {
      final gameProvider = context.read<OnlineGameProvider>();
      final profile = context.read<ProfileProvider>();

      AppToast.showSuccess(context, 'Rejoining ongoing match...');

      gameProvider.init();
      gameProvider.joinRoom(roomCode: roomCode, playerId: profile.userId);

      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => const OnlineLudoScreen()),
      ).then((_) {
        if (mounted) {
          context.read<ProfileProvider>().fetchProfile();
        }
      });
    });
  }

  void _handleGamePlay(String gameType) {
    switch (gameType) {
      case "ludo_turbo":
        _safeNavigate(() {
          Navigator.push(
            context,
            SmoothPageRoute(child: const LudoTurboScreen()),
          );
        });
        break;
      default:
        AppToast.showInfo(context, 'Game coming soon!');
        break;
    }
  }

  void _showExitSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ExitAppBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0; // Switch to HOME Tab first
          });
        } else {
          _showExitSheet(); // On HOME Tab, show Exit App Confirmation
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FD),
        body: Stack(
          children: [
            // ── Full Screen Content Area ─────────────────────────────
            Positioned.fill(
              child: SafeArea(
                child: Column(
                  children: [
                    // Common Top App Header for Home tab
                    if (_currentIndex == 0)
                      CommonAppHeader(
                        onGiftTap: () {
                          LifetimeCashbackDialog.show(context, forceShow: true);
                        },
                        onNotificationTap: () => _safeNavigate(() {
                          Navigator.push(
                            context,
                            SmoothPageRoute(child: const NotificationsScreen()),
                          );
                        }),
                        onProfileTap: () => _safeNavigate(() {
                          Navigator.push(
                            context,
                            SmoothPageRoute(child: const AccountScreen()),
                          );
                        }),
                        onWalletTap: () => _safeNavigate(() {
                          Navigator.push(
                            context,
                            SmoothPageRoute(child: const WalletScreen()),
                          );
                        }),
                      ),

                    // Active Tab Screen Content
                    Expanded(
                      child: IndexedStack(
                        index: _currentIndex,
                        children: [
                          HomeViewContent(
                            onPlayGame: _handleGamePlay,
                          ),
                          TournamentView(
                            onBackTap: () {
                              setState(() {
                                _currentIndex = 0;
                              });
                            },
                          ),
                          AccountView(
                            onBackTap: () {
                              setState(() {
                                _currentIndex = 0;
                              });
                            },
                            onTournamentsTap: () {
                              setState(() {
                                _currentIndex = 1; // Switch to Tournaments tab
                              });
                            },
                            onEditProfileTap: () => _safeNavigate(() {
                              Navigator.push(
                                context,
                                SmoothPageRoute(child: const EditProfileScreen()),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Premium Left Side Active Match Badge ──
            if (profile.hasActiveMatch && profile.activeMatchRoomCode != null)
              Positioned(
                bottom: 130,
                left: 0,
                // right: 0,
                child: GestureDetector(
                  onTap: () => _rejoinActiveMatch(profile.activeMatchRoomCode!),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E1B4B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFD700),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF00E676),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF00E676),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LIVE MATCH #${profile.activeMatchRoomCode}',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.play_arrow_rounded,
                          color: Color(0xFFFFD700),
                          size: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ── Floating Overlay Bottom Navigation Bar ──────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: HomeBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
