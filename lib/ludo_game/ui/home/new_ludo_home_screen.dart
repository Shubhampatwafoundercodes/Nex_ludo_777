// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/set_up_provider.dart';
import 'package:nex_ludo_777/ludo_game/offline/ui/widget/play_with_computer_sheet.dart' show PlayWithComputerSheet;
import 'package:nex_ludo_777/ludo_game/offline/ui/widget/setup_offline_player_select_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_play_friend_sheet.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/account_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/account_view.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/common_app_header.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_bottom_nav_bar.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_view_content.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/widgets/lifetime_cashback_dialog.dart';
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
      // Unused coin pack API calls commented out as requested
      /*
      if (profile.betValueModel == null || profile.betValueModel!.isEmpty) {
        profile.fetchCoinPacks();
      }
      if (profile.getCoinsValueModel == null || profile.getCoinsValueModel!.isEmpty) {
        profile.getCoinValueApi();
      }
      */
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

      // profile.fetchSettings();

      // Show first-time / app-open deposit cashback promo popup dialog
      LifetimeCashbackDialog.show(context);

    });
  }

  void _safeNavigate(VoidCallback action) {
    if (_isNavigating) return;
    _isNavigating = true;
    action();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _isNavigating = false;
    });
  }

  void _handleGamePlay(String gameType) {
    if (gameType == "ludo_ninja" || gameType == "sports_prediction") {
      // Tap action disabled / commented out as requested
      return;
    }
    _safeNavigate(() {
      if (gameType == "ludo_turbo") {
        Navigator.push(
          context,
          SmoothPageRoute(child: const LudoTurboScreen()),
        );
      }
      // else if (gameType == "ludo_nexus_league" || gameType == "play_friends") {
      //   showModalBottomSheet(
      //     context: context,
      //     isScrollControlled: true,
      //     backgroundColor: Colors.transparent,
      //     builder: (_) => ChangeNotifierProvider.value(
      //       value: context.read<OnlineGameProvider>(),
      //       child: const OnlineFriendsSheet(),
      //     ),
      //   );
      // }
      // else if (gameType == "ludo_nexus") {
      //   showModalBottomSheet(
      //     context: context,
      //     isScrollControlled: true,
      //     backgroundColor: Colors.transparent,
      //     builder: (_) => ChangeNotifierProvider.value(
      //       value: context.read<SetupProvider>(),
      //       child: const SetupOfflinePlayerSelectBottomSheet(gameMode: GameMode.offline),
      //     ),
      //   );
      // } else {
      //   showModalBottomSheet(
      //     context: context,
      //     isScrollControlled: true,
      //     backgroundColor: Colors.transparent,
      //     builder: (_) => ChangeNotifierProvider.value(
      //       value: context.read<SetupProvider>(),
      //       child: const PlayWithComputerSheet(),
      //     ),
      //   );
      // }
    });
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
