// import 'package:flutter/material.dart';
// import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
// import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
//
// class HomeTicker extends StatelessWidget {
//   final List<String> tickers;
//
//   const HomeTicker({super.key, required this.tickers});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.black.withAlpha(80),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: const Color(0xFFFFD700).withAlpha(50),
//           width: 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFD700),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: const ConstText(
//               text: 'LIVE',
//               color: Colors.black,
//               fontSize: 9,
//               fontWeight: FontWeight.w900,
//               letterSpacing: 1,
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: AutoTicker(
//               messages: tickers,
//               style: TextStyle(
//                 color: Colors.white.withAlpha(200),
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
