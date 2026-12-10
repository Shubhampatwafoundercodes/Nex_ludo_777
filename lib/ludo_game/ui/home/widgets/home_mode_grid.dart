// import 'package:flutter/material.dart';
// import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
// import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
//
// class CardData {
//   final String label;
//   final String imagePath;
//   final Color accentColor;
//   const CardData({
//     required this.label,
//     required this.imagePath,
//     required this.accentColor,
//   });
// }
//
// class HomeModeGrid extends StatelessWidget {
//   final List<CardData> cards;
//   final Function(int) onCardTap;
//
//   const HomeModeGrid({
//     super.key,
//     required this.cards,
//     required this.onCardTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 32),
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(bottom: 6),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 3,
//                     height: 16,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFFFD700),
//                       borderRadius: BorderRadius.circular(2),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   ConstText(
//                     text: 'CHOOSE YOUR MODE',
//                     color: Colors.white.withAlpha(160),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w900,
//                     letterSpacing: 2,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 20,
//                 mainAxisSpacing: 20,
//                 physics: const NeverScrollableScrollPhysics(),
//                 children: List.generate(cards.length, (i) {
//                   return AnimatedFloat(
//                     child: ModeCard(
//                       label: cards[i].label,
//                       imagePath: cards[i].imagePath,
//                       accentColor: cards[i].accentColor,
//                       onTap: () => onCardTap(i),
//                     ),
//                   );
//                 }),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class ModeCard extends StatelessWidget {
//   final String label;
//   final String imagePath;
//   final Color accentColor;
//   final VoidCallback onTap;
//
//   const ModeCard({
//     super.key,
//     required this.label,
//     required this.imagePath,
//     required this.accentColor,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return PremiumPressEffect(
//       glowColor: accentColor,
//       onTap: onTap,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(22),
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     accentColor.withAlpha(60),
//                     Colors.black.withAlpha(140),
//                   ],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 0,
//               left: 0,
//               right: 0,
//               bottom: 28,
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
//                 child: Image.asset(
//                   imagePath,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
//                 color: accentColor.withAlpha(50),
//                 child: Center(
//                   child: ConstText(
//                     text: label.toUpperCase(),
//                     color: Colors.white,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 1.2,
//                     maxLine: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
