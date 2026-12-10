// // ignore_for_file: deprecated_member_use
//
// import 'package:flutter/material.dart';
// import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
// import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
// import 'package:nex_ludo_777/ludo_game/offline/provider/set_up_provider.dart';
// import 'package:nex_ludo_777/ludo_game/offline/ui/widget/play_with_computer_sheet.dart' show PlayWithComputerSheet;
// import 'package:nex_ludo_777/ludo_game/offline/ui/widget/setup_offline_player_select_bottom_sheet.dart';
// import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
// import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_play_friend_sheet.dart';
// import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
// import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
// import 'package:nex_ludo_777/ludo_game/ui/account/account_screen.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_bottom_bar.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_header.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_mode_grid.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_stats_row.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_ticker.dart';
// import 'package:nex_ludo_777/ludo_game/ui/home/widgets/home_top_bar.dart';
// import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
// import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
// import 'package:provider/provider.dart';
//
// class LudoHomeScreen extends StatefulWidget {
//   const LudoHomeScreen({super.key});
//
//   @override
//   State<LudoHomeScreen> createState() => _LudoHomeScreenState();
// }
//
// class _LudoHomeScreenState extends State<LudoHomeScreen> {
//   @override
//   void initState() {
//     super.initState();
//     AudioService.instance.stopBgMusic();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       final profile = context.read<ProfileProvider>();
//       if (profile.betValueModel == null || profile.betValueModel!.isEmpty) {
//         profile.fetchCoinPacks();
//       }
//       if (profile.getCoinsValueModel == null || profile.getCoinsValueModel!.isEmpty) {
//         profile.getCoinValueApi();
//       }
//       profile.fetchSettings();
//     });
//   }
//
//   final List<CardData> _cards = [
//     CardData(
//       label: 'Play Friends',
//       imagePath: 'assets/uiImage/four.png',
//       accentColor: const Color(0xFF4CAF50),
//     ),
//     CardData(
//       label: 'Play Offline',
//       imagePath: 'assets/uiImage/one.png',
//       accentColor: const Color(0xFFFFB300),
//     ),
//     CardData(
//       label: 'Play Computer',
//       imagePath: 'assets/uiImage/four.png',
//       accentColor: const Color(0xFFEA55FF),
//     ),
//   ];
//
//   final List<String> _tickers = [
//     '🏆  Rahul won 5 games in a row!',
//     '🎲  Priya rolled 6 six times!',
//     '⚡  New record: game in 4 mins',
//     '🔥  200 games played today!',
//     '👑  Amit reached King rank!',
//   ];
//
//   bool _isNavigating = false;
//
//   void _safeNavigate(VoidCallback action) {
//     if (_isNavigating) return;
//     _isNavigating = true;
//     action();
//     Future.delayed(const Duration(milliseconds: 600), () {
//       if (mounted) _isNavigating = false;
//     });
//   }
//
//   void _onCardTap(BuildContext context, int index) {
//     _safeNavigate(() {
//       if (index == 0) {
//         // Play Friends
//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (_) => ChangeNotifierProvider.value(
//             value: context.read<OnlineGameProvider>(),
//             child: const OnlineFriendsSheet(),
//           ),
//         );
//       } else if (index == 1) {
//         // Offline
//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (_) => ChangeNotifierProvider.value(
//             value: context.read<SetupProvider>(),
//             child: const SetupOfflinePlayerSelectBottomSheet(gameMode: GameMode.offline),
//           ),
//         );
//       } else if (index == 2) {
//         // Computer
//         showModalBottomSheet(
//           context: context,
//           isScrollControlled: true,
//           backgroundColor: Colors.transparent,
//           builder: (_) => ChangeNotifierProvider.value(
//             value: context.read<SetupProvider>(),
//             child: const PlayWithComputerSheet(),
//           ),
//         );
//       }
//     });
//   }
//
//   void _showExitSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (_) => const ExitAppBottomSheet(),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final profileProvider = Provider.of<ProfileProvider>(context);
//
//     return PopScope(
//       canPop: false,
//       onPopInvokedWithResult: (didPop, result) {
//         if (didPop) return;
//         _showExitSheet();
//       },
//       child: Scaffold(
//         body: Container(
//           decoration: const BoxDecoration(
//             image: DecorationImage(
//               image: AssetImage('assets/uiImage/ludobg.png'),
//               fit: BoxFit.fill,
//             ),
//           ),
//           child: SafeArea(
//             child: Column(
//               children: [
//                 // ── Top Bar (Profile & Wallet) ──
//                 HomeTopBar(
//                   onSafeNavigateProfile: () => _safeNavigate(() {
//                     Navigator.push(
//                       context,
//                       SmoothPageRoute(child: const AccountScreen()),
//                     );
//                   }),
//                   onSafeNavigateWallet: () => _safeNavigate(() {
//                     Navigator.push(
//                       context,
//                       SmoothPageRoute(child: const WalletScreen()),
//                     );
//                   }),
//                 ),
//
//                 // ── Header (Logo & Dice) ──
//                 const HomeHeader(),
//
//                 // ── Stats Row ──
//                 HomeStatsRow(profile: profileProvider),
//
//                 const SizedBox(height: 10),
//
//                 // ── Mode Cards Grid ──
//                 HomeModeGrid(
//                   cards: _cards,
//                   onCardTap: (i) => _onCardTap(context, i),
//                 ),
//
//                 // ── Ticker ──
//                 HomeTicker(tickers: _tickers),
//
//                 const SizedBox(height: 12),
//
//                 // ── Bottom Bar Info ──
//                 const HomeBottomBar(),
//
//                 const SizedBox(height: 12),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
