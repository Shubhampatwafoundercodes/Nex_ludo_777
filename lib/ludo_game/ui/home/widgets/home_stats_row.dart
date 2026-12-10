// import 'package:flutter/material.dart';
// import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
// import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
//
// class HomeStatsRow extends StatelessWidget {
//   final ProfileProvider profile;
//
//   const HomeStatsRow({super.key, required this.profile});
//
//   @override
//   Widget build(BuildContext context) {
//     final stats = [
//       {'icon': '🎮', 'label': 'Games', 'value': '${profile.gamesPlayed}'},
//       {'icon': '👥', 'label': 'Lost', 'value': '${profile.gamesLost ?? 0}'},
//       {'icon': '🏆', 'label': 'Wins', 'value': '${profile.gamesWon}'},
//       {'icon': '⭐', 'label': 'Level', 'value': 'Lv. ${profile.level ?? 1}'},
//     ];
//
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
//         decoration: BoxDecoration(
//           color: Colors.black.withOpacity(0.35),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: Colors.white.withOpacity(0.1),
//             width: 1,
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: stats.map((stat) {
//             return Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ConstText(text: stat['icon']!, fontSize: 18),
//                 const SizedBox(height: 2),
//                 ConstText(
//                   text: stat['value']!,
//                   color: const Color(0xFFFFD700),
//                   fontSize: 13,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 0.5,
//                 ),
//                 ConstText(
//                   text: stat['label']!,
//                   color: Colors.white.withAlpha(90),
//                   fontSize: 10,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
// }
