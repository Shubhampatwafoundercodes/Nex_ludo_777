// import 'package:flutter/material.dart';
// import 'package:ludo_game/generated/assets.dart';
// import 'package:ludo_game/ludo_game/constant/board/board_config.dart';
// import 'package:ludo_game/ludo_game/constant/board/board_structure.dart';
// import 'package:ludo_game/ludo_game/constant/widget/board_cell_widget.dart';
// import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
//
// import 'package:ludo_game/ludo_game/online/ui/pawn/online_pawn_layer.dart';
// import 'package:provider/provider.dart';
//
// // ──────────────────────────────────────────────────────────
// // ONLINE LUDO BOARD
// // LudoBoard ka exact mirror
// // 🔑 Sirf 3 widgets replace hue:
// //   OfflineLudoHomeLayout → OnlineHomeLayout
// //   OfflinePawnLayer      → OnlinePawnLayer
// //   OfflineDiceOverlay    → OnlineDiceOverlay
// // ──────────────────────────────────────────────────────────
// class OnlineLudoBoard extends StatefulWidget {
//   const OnlineLudoBoard({super.key});
//
//   @override
//   State<OnlineLudoBoard> createState() => _OnlineLudoBoardState();
// }
//
// class _OnlineLudoBoardState extends State<OnlineLudoBoard> {
//   @override
//   Widget build(BuildContext context) {
//     final theme = context.watch<AssetThemeService>().theme;
//     final cells = BoardStructure.getAllCells();
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final size = BoardConfig.calculateBoardSize(
//           constraints.maxWidth,
//           constraints.maxHeight,
//         );
//
//         return Center(
//           child: Stack(
//             clipBehavior: Clip.none,
//             alignment: Alignment.center,
//             children: [
//               Container(
//                 width: size,
//                 height: size,
//                 decoration: BoxDecoration(
//                   color: theme.backgroundColor,
//                   border: Border.all(color: theme.boardBorderColor, width: 3),
//                   image: DecorationImage(
//                     image: AssetImage(Assets.boardsClassicBoard),
//                     fit: BoxFit.fill,
//                   ),
//                 ),
//                 child: AspectRatio(
//                   aspectRatio: 1,
//                   child: Stack(
//                     children: [
//                       // Grid cells
//                       GridView.count(
//                         crossAxisCount: BoardConfig.boardSize,
//                         crossAxisSpacing: 0,
//                         mainAxisSpacing: 0,
//                         physics: const NeverScrollableScrollPhysics(),
//                         shrinkWrap: true,
//                         padding: EdgeInsets.zero,
//                         children: cells
//                             .map((cell) => BoardCellWidget(cell: cell))
//                             .toList(),
//                       ),
//                       // 🔑 Online home layout
//                       OnlineHomeLayout(boardSize: size, theme: theme),
//                       // 🔑 Online pawn layer
//                       OnlinePawnLayer(boardSize: size),
//                     ],
//                   ),
//                 ),
//               ),
//               // 🔑 Online dice overlay
//               OnlineDiceOverlay(boardSize: size),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }