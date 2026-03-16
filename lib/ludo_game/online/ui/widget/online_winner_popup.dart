// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/game_winner_popup.dart';
import 'package:ludo_game/ludo_game/ui/ludo_set_up_screen.dart';
import 'package:provider/provider.dart';



// class OnlineWinnerPopUp extends StatefulWidget {
//   const OnlineWinnerPopUp({super.key});
//
//   @override
//   State<OnlineWinnerPopUp> createState() => _OnlineWinnerPopUpState();
// }
//
// class _OnlineWinnerPopUpState extends State<OnlineWinnerPopUp> with TickerProviderStateMixin {
//   late AnimationController _ctrl;
//   late Animation<double> _scale;
//   late Animation<double> _fade;
//
//   @override
//   void initState() {
//     super.initState();
//     _ctrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     );
//     _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
//     _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
//     _ctrl.forward();
//   }
//
//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final game = context.watch<OnlineGameProvider>();
//     final allPlayers = game.players;
//
//     // ── Rankings — offline jaisa logic, sirf ID se check ──
//     final ranked = allPlayers
//         .where((p) => game.getRankOf(p.id) != null)
//         .toList()
//       ..sort((a, b) =>
//           game.getRankOf(a.id)!.compareTo(game.getRankOf(b.id)!));
//
//     final unranked = allPlayers
//         .where((p) => game.getRankOf(p.id) == null && !p.hasLeft)
//         .toList();
//
//     final leftPlayers = allPlayers.where((p) => p.hasLeft).toList();
//
//     return FadeTransition(
//       opacity: _fade,
//       child: Container(
//         color: Colors.black.withAlpha(150),
//         child: Center(
//           child: ScaleTransition(
//             scale: _scale,
//             child: Container(
//               margin: const EdgeInsets.symmetric(horizontal: 28),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(28),
//                 gradient: const LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [Color(0xFF1A3A7A), Color(0xFF0D1E4A)],
//                 ),
//                 border: Border.all(
//                   color: const Color(0xFF3D72C8).withAlpha(110),
//                   width: 1.5,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFF1E88E5).withAlpha(60),
//                     blurRadius: 40,
//                     spreadRadius: 5,
//                   ),
//                 ],
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     decoration: BoxDecoration(
//                       borderRadius: const BorderRadius.vertical(
//                           top: Radius.circular(28)),
//                       gradient: LinearGradient(
//                         colors: [
//                           const Color(0xFFFFD700).withAlpha(30),
//                           Colors.transparent,
//                         ],
//                         begin: Alignment.topCenter,
//                         end: Alignment.bottomCenter,
//                       ),
//                     ),
//                     child: Column(
//                       children: [
//                         const ConstText(text: '🏆', fontSize: 48),
//                         const SizedBox(height: 6),
//                         const ConstText(
//                           text: 'GAME OVER',
//                           color: Color(0xFFFFD700),
//                           fontSize: 22,
//                           fontWeight: FontWeight.w900,
//                           letterSpacing: 3,
//                         ),
//                         if (ranked.isNotEmpty)
//                           ConstText(
//                             text: '${ranked.first.name} wins!',
//                             color: Colors.white.withAlpha(120),
//                             fontSize: 14,
//                             letterSpacing: 0.5,
//                           ),
//                       ],
//                     ),
//                   ),
//
//                   Divider(color: Colors.white.withAlpha(20), height: 1),
//
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         ConstText(
//                           text: 'RANKINGS',
//                           color: Colors.white.withAlpha(80),
//                           fontSize: 11,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 1.5,
//                         ),
//                         SizedBox(height: screenHeight * 0.015),
//
//                         ...ranked.map((p) => RankRowWidget(
//                           player: p,
//                           rank: game.getRankOf(p.id),
//                           completedCount: p.pieces
//                               .where((pc) => pc.isCompleted)
//                               .length,
//                           totalPieces: 4,
//                         )),
//
//                         ...unranked.map((p) => RankRowWidget(
//                           player: p,
//                           rank: null,
//                           completedCount: p.pieces
//                               .where((pc) => pc.isCompleted)
//                               .length,
//                           totalPieces: 4,
//                         )),
//
//                         if (leftPlayers.isNotEmpty) ...[
//                           SizedBox(height: screenHeight * 0.015),
//                           Divider(color: Colors.white.withAlpha(20)),
//                           SizedBox(height: screenHeight * 0.01),
//                           ...leftPlayers.map((p) => RankRowWidget(
//                             player: p,
//                             rank: null,
//                             completedCount: 0,
//                             totalPieces: 4,
//                             isLeft: true,
//                           )),
//                         ],
//                       ],
//                     ),
//                   ),
//
//                   SizedBox(height: screenHeight * 0.012),
//                   Divider(color: Colors.white.withAlpha(10), height: 1),
//
//                   // ── Action buttons ──
//                   Padding(
//                     padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
//                     child: Row(
//                       children: [
//                         // ── Play Again → lobby pe wapas ──
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () {
//                               game.leaveRoom();
//                               Navigator.pushReplacement(
//                                 context,
//                                 CupertinoPageRoute(
//                                   builder: (_) => LudoHomeScreen(),
//                                 ),
//                               );
//                             },
//                             child: Container(
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 gradient: const LinearGradient(
//                                   colors: [
//                                     Color(0xFF1E88E5),
//                                     Color(0xFF1565C0)
//                                   ],
//                                 ),
//                                 borderRadius: BorderRadius.circular(14),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color:
//                                     const Color(0xFF1E88E5).withAlpha(80),
//                                     blurRadius: 12,
//                                   ),
//                                 ],
//                               ),
//                               child: const Center(
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(Icons.replay_rounded,
//                                         color: Colors.white, size: 18),
//                                     SizedBox(width: 6),
//                                     ConstText(
//                                       text: 'Play Again',
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.w800,
//                                       fontSize: 14,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(width: screenWidth * 0.015),
//
//                         // ── Home ──
//                         Expanded(
//                           child: GestureDetector(
//                             onTap: () {
//                               game.leaveRoom();
//                               Navigator.pushReplacement(
//                                 context,
//                                 CupertinoPageRoute(
//                                   builder: (_) => LudoHomeScreen(),
//                                 ),
//                               );
//                             },
//                             child: Container(
//                               height: 48,
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withAlpha(80),
//                                 borderRadius: BorderRadius.circular(14),
//                                 border: Border.all(
//                                   color: Colors.white.withAlpha(20),
//                                 ),
//                               ),
//                               child: Center(
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(Icons.home_rounded,
//                                         color: Colors.white.withAlpha(70),
//                                         size: 18),
//                                     const SizedBox(width: 6),
//                                     ConstText(
//                                       text: 'Home',
//                                       color: Colors.white.withAlpha(140),
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 14,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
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
      game.leaveRoom();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LudoHomeScreen()),
            (route) => false,
      );
    }

    return GameWinnerPopUp(
      ranked:      ranked,
      unranked:    unranked,
      leftPlayers: left,
      getRank:     (p) => game.getRankOf(p.id),
      showHostBadge: true,
      primaryLabel: 'Play Again',
      primaryIcon:  Icons.replay_rounded,
      onPrimary: leaveAndGoHome,
      onHome:    leaveAndGoHome,
    );
  }
}