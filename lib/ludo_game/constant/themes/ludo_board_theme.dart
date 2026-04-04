import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
enum BoardThemeType {
  classic, modern, colorful, wooden, neon,
}

class AssetTheme {
  final String name;
  final String description;

  // Home assets
  final String redHome;
  final String greenHome;
  final String blueHome;
  final String yellowHome;
  final String centerRectangle;

  // Arrows
  final String redArrow;
  final String greenArrow;
  final String blueArrow;
  final String yellowArrow;

  // Paths
  final String redPath;
  final String greenPath;
  final String bluePath;
  final String yellowPath;

  // Stops
  final String commonStop;
  final String redHomeStop;
  final String greenHomeStop;
  final String blueHomeStop;
  final String yellowHomeStop;

  // 🔥 PAWNS
  final String redPawn;
  final String greenPawn;
  final String bluePawn;
  final String yellowPawn;
  // Piece
  final String pieceBackground;

  // Colors
  final Color backgroundColor;
  final Color boardBorderColor;
  final Color pathColor;
  final Color homeAreaColor;
  final Color centerColor;
  final List<Color> playerColors;

  final bool useGradients;
  final List<Color>? gradientColors;

  const AssetTheme({
    required this.name,
    required this.description,
    required this.redHome,
    required this.greenHome,
    required this.blueHome,
    required this.yellowHome,
    required this.centerRectangle,
    required this.redArrow,
    required this.greenArrow,
    required this.blueArrow,
    required this.yellowArrow,
    required this.redPath,
    required this.greenPath,
    required this.bluePath,
    required this.yellowPath,
    required this.commonStop,
    required this.redHomeStop,
    required this.greenHomeStop,
    required this.blueHomeStop,
    required this.yellowHomeStop,

    // 🔥 new
    required this.redPawn,
    required this.greenPawn,
    required this.bluePawn,
    required this.yellowPawn,
    required this.pieceBackground,
    required this.backgroundColor,
    required this.boardBorderColor,
    required this.pathColor,
    required this.homeAreaColor,
    required this.centerColor,
    required this.playerColors,
    this.useGradients = false,
    this.gradientColors,
  });

  // ---------- HELPERS ----------

  String getHomeImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redHome;
      case HomeArea.green:
        return greenHome;
      case HomeArea.blue:
        return blueHome;
      case HomeArea.yellow:
        return yellowHome;
    }
  }

  String getArrowImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redArrow;
      case HomeArea.green:
        return greenArrow;
      case HomeArea.blue:
        return blueArrow;
      case HomeArea.yellow:
        return yellowArrow;
    }
  }

  String getPathImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redPath;
      case HomeArea.green:
        return greenPath;
      case HomeArea.blue:
        return bluePath;
      case HomeArea.yellow:
        return yellowPath;
    }
  }

  String getPawnImage(HomeArea area) {
    switch (area) {
      case HomeArea.red:
        return redPawn;
      case HomeArea.green:
        return greenPawn;
      case HomeArea.blue:
        return bluePawn;
      case HomeArea.yellow:
        return yellowPawn;
    }
  }

  String homeStop(HomeArea a) =>
      a == HomeArea.red ? redHomeStop :
      a == HomeArea.green ? greenHomeStop :
      a == HomeArea.blue ? blueHomeStop : yellowHomeStop;
}


// class AssetThemes {
//
//   /// 🟤 CLASSIC
//   static const AssetTheme classic = AssetTheme(
//     name: 'Classic',
//     description: 'Traditional Ludo board',
//
//     // HOMES (COMMON)
//     redHome: Assets.homesRedHome,
//     greenHome: Assets.homesGreenHome,
//     blueHome: Assets.homesBlueHome,
//     yellowHome: Assets.homesYellowHome,
//
//     // CENTER (THEME BASED)
//     centerRectangle: Assets.homesCenterRectangle,
//
//     // ARROWS (COMMON)
//     redArrow: Assets.arrowsRed,
//     greenArrow: Assets.arrowsGreen,
//     blueArrow: Assets.arrowsBlue,
//     yellowArrow: Assets.arrowsYellow,
//
//     // PATH (COMMON)
//     redPath: Assets.pathRed1,
//     greenPath: Assets.pathGreen1,
//     bluePath: Assets.pathBlue1,
//     yellowPath: Assets.pathYellow1,
//
//     // STOPS (COMMON)
//     commonStop: Assets.stopsCommon,
//     redHomeStop: Assets.stopsRedHomeStop1,
//     greenHomeStop: Assets.stopsGreenHomeStop1,
//     blueHomeStop: Assets.stopsBlueHomeStop1,
//     yellowHomeStop: Assets.stopsYellowHomeStop1,
//
//     // 🔥 PAWNS
//     redPawn: Assets.pawnsRedPawn,
//     greenPawn: Assets.pawnsGreenPawn,
//     bluePawn: Assets.pawnsBluePawn,
//     yellowPawn: Assets.pawnsYellowPawn,
//
//
//
//     pieceBackground: Assets.pathWhitePiece,
//
//     backgroundColor: Color(0xFFF5F5DC),
//     boardBorderColor: Color(0xFF8B4513),
//     pathColor: Colors.white,
//     homeAreaColor: Color(0xFFE6E6FA),
//     centerColor: Color(0xFFDDA0DD),
//     playerColors: [Colors.red, Colors.green, Colors.blue, Colors.yellow],
//   );
//
//   /// 🌈 COLORFUL
//   static final AssetTheme colorful = AssetTheme(
//     name: 'Colorful',
//     description: 'Bright & playful board',
//
//     redHome: Assets.homesRedHome1,
//     greenHome: Assets.homesGreenHome1,
//     blueHome: Assets.homesBlueHome1,
//     yellowHome: Assets.homesYellowHome1,
//
//     centerRectangle: Assets.homesCenterRectangle,
//
//     redArrow: Assets.arrowsRed1Arr,
//     greenArrow: Assets.arrowsGreen1Arr,
//     blueArrow: Assets.arrowsBlue1Arr,
//     yellowArrow: Assets.arrowsYellow1Arr,
//
//     redPath: Assets.pathRed1,
//     greenPath: Assets.pathGreen1,
//     bluePath: Assets.pathBlue1,
//     yellowPath: Assets.pathYellow1,
//
//     commonStop: Assets.stopsCommonStop1,
//     redHomeStop: Assets.stopsRedHomeStop1,
//     greenHomeStop: Assets.stopsGreenHomeStop1,
//     blueHomeStop: Assets.stopsBlueHomeStop1,
//     yellowHomeStop: Assets.stopsYellowHomeStop1,
//
//     redPawn: Assets.pawnsPawnRed,
//     greenPawn: Assets.pawnsPawnGreen,
//     bluePawn: Assets.pawnsPawnBlue,
//     yellowPawn: Assets.pawnsPawnYellow,
//     pieceBackground: Assets.pathWhitePiece1,
//
//     backgroundColor: const Color(0xFFFFF8DC),
//     boardBorderColor: Colors.pink,
//     pathColor: Colors.white,
//     homeAreaColor: Colors.cyanAccent,
//     centerColor: Colors.pinkAccent,
//     playerColors: const [
//       Colors.pink,
//       Colors.greenAccent,
//       Colors.blueAccent,
//       Colors.amber,
//     ],
//   );
//
//   /// 🪵 WOODEN
//   static const AssetTheme wooden = AssetTheme(
//     name: 'Wooden',
//     description: 'Premium wooden style',
//
//     redHome: Assets.homesRedHome,
//     greenHome: Assets.homesGreenHome,
//     blueHome: Assets.homesBlueHome,
//     yellowHome: Assets.homesYellowHome,
//
//     centerRectangle: Assets.boardsClassicBoard,
//
//     redArrow: Assets.arrowsRed,
//     greenArrow: Assets.arrowsGreen,
//     blueArrow: Assets.arrowsBlue,
//     yellowArrow: Assets.arrowsYellow,
//
//     redPath: Assets.pathRed1,
//     greenPath: Assets.pathGreen1,
//     bluePath: Assets.pathBlue1,
//     yellowPath: Assets.pathYellow1,
//
//     commonStop: Assets.stopsCommon,
//     redHomeStop: Assets.stopsRedHomeStop1,
//     greenHomeStop: Assets.stopsGreenHomeStop1,
//     blueHomeStop: Assets.stopsBlueHomeStop1,
//     yellowHomeStop: Assets.stopsYellowHomeStop1,
//
//     // 🔥 PAWNS
//     redPawn: Assets.pawnsPawnRed,
//     greenPawn: Assets.pawnsPawnGreen,
//     bluePawn: Assets.pawnsPawnBlue,
//     yellowPawn: Assets.pawnsPawnYellow,
//     pieceBackground: Assets.pathWhitePiece,
//
//     backgroundColor: Color(0xFFDEB887),
//     boardBorderColor: Color(0xFF8B4513),
//     pathColor: Color(0xFFF5DEB3),
//     homeAreaColor: Color(0xFFD2B48C),
//     centerColor: Color(0xFFCD853F),
//     playerColors: [
//       Color(0xFFCD5C5C),
//       Color(0xFF6B8E23),
//       Color(0xFF4682B4),
//       Color(0xFFDAA520),
//     ],
//   );
//
//   static List<AssetTheme> all() => [classic, colorful, wooden];
// }
class AssetThemes {

  /// 🟤 CLASSIC
  static const AssetTheme classic = AssetTheme(
    name: 'Classic',
    description: 'Traditional Ludo board',

    // HOMES
    redHome:    'assets/images/homes/red_home.png',
    greenHome:  'assets/images/homes/green_home.png',
    blueHome:   'assets/images/homes/blue_home.png',
    yellowHome: 'assets/images/homes/yellow_home.png',

    // CENTER
    centerRectangle: 'assets/images/homes/center_rectangle.png',

    // ARROWS
    redArrow:    'assets/images/arrows/red.png',
    greenArrow:  'assets/images/arrows/green.png',
    blueArrow:   'assets/images/arrows/blue.png',
    yellowArrow: 'assets/images/arrows/yellow.png',

    // PATH
    redPath:    'assets/images/path/red_1.png',
    greenPath:  'assets/images/path/green_1.png',
    bluePath:   'assets/images/path/blue_1.png',
    yellowPath: 'assets/images/path/yellow_1.png',

    // STOPS
    commonStop:      'assets/images/stops/common.png',
    redHomeStop:     'assets/images/stops/red_home_stop_1.png',
    greenHomeStop:   'assets/images/stops/green_home_stop_1.png',
    blueHomeStop:    'assets/images/stops/blue_home_stop_1.png',
    yellowHomeStop:  'assets/images/stops/yellow_home_stop_1.png',

    // PAWNS
    redPawn:    'assets/images/pawns/red_pawn.png',
    greenPawn:  'assets/images/pawns/green_pawn.png',
    bluePawn:   'assets/images/pawns/blue_pawn.png',
    yellowPawn: 'assets/images/pawns/yellow_pawn.png',

    pieceBackground: 'assets/images/path/white_piece.png',

    backgroundColor: Color(0xFFF5F5DC),
    boardBorderColor: Color(0xFF8B4513),
    pathColor: Colors.white,
    homeAreaColor: Color(0xFFE6E6FA),
    centerColor: Color(0xFFDDA0DD),
    playerColors: [Colors.red, Colors.green, Colors.blue, Colors.yellow],
  );

  /// 🌈 COLORFUL
  static const AssetTheme colorful = AssetTheme(
    name: 'Colorful',
    description: 'Bright & playful board',

    redHome:    'assets/images/homes/red_home_1.png',
    greenHome:  'assets/images/homes/green_home_1.png',
    blueHome:   'assets/images/homes/blue_home_1.png',
    yellowHome: 'assets/images/homes/yellow_home_1.png',

    centerRectangle: 'assets/images/homes/center_rectangle.png',

    redArrow:    'assets/images/arrows/red_1_arr.png',
    greenArrow:  'assets/images/arrows/green_1_arr.png',
    blueArrow:   'assets/images/arrows/blue_1_arr.png',
    yellowArrow: 'assets/images/arrows/yellow_1_arr.png',

    redPath:    'assets/images/path/red_1.png',
    greenPath:  'assets/images/path/green_1.png',
    bluePath:   'assets/images/path/blue_1.png',
    yellowPath: 'assets/images/path/yellow_1.png',

    commonStop:     'assets/images/stops/common_stop_1.png',
    redHomeStop:    'assets/images/stops/red_home_stop_1.png',
    greenHomeStop:  'assets/images/stops/green_home_stop_1.png',
    blueHomeStop:   'assets/images/stops/blue_home_stop_1.png',
    yellowHomeStop: 'assets/images/stops/yellow_home_stop_1.png',

    redPawn:    'assets/images/pawns/pawn_red.png',
    greenPawn:  'assets/images/pawns/pawn_green.png',
    bluePawn:   'assets/images/pawns/pawn_blue.png',
    yellowPawn: 'assets/images/pawns/pawn_yellow.png',

    pieceBackground: 'assets/images/path/white_piece_1.png',

    backgroundColor:  Color(0xFFFFF8DC),
    boardBorderColor: Colors.pink,
    pathColor:        Colors.white,
    homeAreaColor:    Colors.cyanAccent,
    centerColor:      Colors.pinkAccent,
    playerColors: [
      Colors.pink,
      Colors.greenAccent,
      Colors.blueAccent,
      Colors.amber,
    ],
  );
  /// 🪵 WOODEN
  /// 🪵 WOODEN
  static const AssetTheme wooden = AssetTheme(
    name: 'Wooden',
    description: 'Premium wooden style',

    redHome:    'assets/images/homes/red_home.png',
    greenHome:  'assets/images/homes/green_home.png',
    blueHome:   'assets/images/homes/blue_home.png',
    yellowHome: 'assets/images/homes/yellow_home.png',

    centerRectangle: 'assets/images/boards/classic_board.jpg',

    redArrow:    'assets/images/arrows/red.png',
    greenArrow:  'assets/images/arrows/green.png',
    blueArrow:   'assets/images/arrows/blue.png',
    yellowArrow: 'assets/images/arrows/yellow.png',

    redPath:    'assets/images/path/red_1.png',
    greenPath:  'assets/images/path/green_1.png',
    bluePath:   'assets/images/path/blue_1.png',
    yellowPath: 'assets/images/path/yellow_1.png',

    commonStop:     'assets/images/stops/common.png',
    redHomeStop:    'assets/images/stops/red_home_stop_1.png',
    greenHomeStop:  'assets/images/stops/green_home_stop_1.png',
    blueHomeStop:   'assets/images/stops/blue_home_stop_1.png',
    yellowHomeStop: 'assets/images/stops/yellow_home_stop_1.png',

    redPawn:    'assets/images/pawns/pawn_red.png',
    greenPawn:  'assets/images/pawns/pawn_green.png',
    bluePawn:   'assets/images/pawns/pawn_blue.png',
    yellowPawn: 'assets/images/pawns/pawn_yellow.png',

    pieceBackground: 'assets/images/path/white_piece.png',

    backgroundColor:  Color(0xFFDEB887),
    boardBorderColor: Color(0xFF8B4513),
    pathColor:        Color(0xFFF5DEB3),
    homeAreaColor:    Color(0xFFD2B48C),
    centerColor:      Color(0xFFCD853F),
    playerColors: [
      Color(0xFFCD5C5C),
      Color(0xFF6B8E23),
      Color(0xFF4682B4),
      Color(0xFFDAA520),
    ],
  );
  static List<AssetTheme> all() => [classic, colorful, wooden];
}



/// Legacy BoardTheme class for backward compatibility
// class BoardTheme {
//   final String name;
//   final String description;
//   final Color backgroundColor;
//   final String imagePath;
//   final Color boardBorderColor;
//   final Color pathColor;
//   final Color homeAreaColor;
//   final Color centerColor;
//   final List<Color> playerColors;
//   final bool useGradients;
//   final List<Color>? gradientColors;
//
//   const BoardTheme({
//     required this.name,
//     required this.description,
//     required this.backgroundColor,
//     required this.imagePath,
//     required this.boardBorderColor,
//     required this.pathColor,
//     required this.homeAreaColor,
//     required this.centerColor,
//     required this.playerColors,
//     this.useGradients = false,
//     this.gradientColors,
//   });
//
//   static const BoardTheme classic = BoardTheme(
//     name: 'Classic',
//     description: 'Traditional Ludo board with authentic colors',
//     backgroundColor: Color(0xFFF5F5DC),
//     boardBorderColor: Color(0xFF8B4513),
//     pathColor: Color(0xFFFFFFFF),
//     homeAreaColor: Color(0xFFE6E6FA),
//     centerColor: Color(0xFFDDA0DD),
//     playerColors: [Color(0xFFDC143C), Color(0xFF32CD32), Color(0xFF4169E1), Color(0xFFFFD700)],
//     imagePath: 'assets/images/boards/classic_board.jpg',
//     useGradients: false,
//   );
//
//   static const BoardTheme modern = BoardTheme(
//     name: 'Modern',
//     description: 'Contemporary design with sleek aesthetics',
//     backgroundColor: Color(0xFF2C3E50),
//     boardBorderColor: Color(0xFF34495E),
//     pathColor: Color(0xFFECF0F1),
//     homeAreaColor: Color(0xFFBDC3C7),
//     centerColor: Color(0xFF95A5A6),
//     playerColors: [Color(0xFFE74C3C), Color(0xFF2ECC71), Color(0xFF3498DB), Color(0xFFF1C40F)],
//     imagePath: 'assets/images/boards/modern_board.png',
//     useGradients: true,
//     gradientColors: [Color(0xFF2C3E50), Color(0xFF34495E)],
//   );
//
//   static const BoardTheme colorful = BoardTheme(
//     name: 'Colorful',
//     description: 'Vibrant and playful color scheme',
//     backgroundColor: Color(0xFFFFF8DC),
//     boardBorderColor: Color(0xFFFF69B4),
//     pathColor: Color(0xFFFFFACD),
//     homeAreaColor: Color(0xFFE0FFFF),
//     centerColor: Color(0xFFFFB6C1),
//     playerColors: [Color(0xFFFF1493), Color(0xFF00FF7F), Color(0xFF00BFFF), Color(0xFFFFD700)],
//     imagePath: 'assets/images/boards/colorful_board.png',
//     useGradients: true,
//     gradientColors: [Color(0xFFFFF8DC), Color(0xFFFFE4E1)],
//   );
//
//   static const BoardTheme wooden = BoardTheme(
//     name: 'Wooden',
//     description: 'Natural wood texture with warm, earthy tones',
//     backgroundColor: Color(0xFFDEB887),
//     boardBorderColor: Color(0xFF8B4513),
//     pathColor: Color(0xFFF5DEB3),
//     homeAreaColor: Color(0xFFD2B48C),
//     centerColor: Color(0xFFCD853F),
//     playerColors: [Color(0xFFCD5C5C), Color(0xFF6B8E23), Color(0xFF4682B4), Color(0xFFDAA520)],
//     imagePath: 'assets/images/boards/wooden_board.jpg',
//     useGradients: false,
//   );
//
//   static const BoardTheme neon = BoardTheme(
//     name: 'Neon',
//     description: 'Glowing neon effects with dark background',
//     backgroundColor: Color(0xFF000000),
//     boardBorderColor: Color(0xFF00FFFF),
//     pathColor: Color(0xFF1A1A1A),
//     homeAreaColor: Color(0xFF2A2A2A),
//     centerColor: Color(0xFF3A3A3A),
//     playerColors: [Color(0xFFFF0080), Color(0xFF00FF80), Color(0xFF0080FF), Color(0xFFFFFF00)],
//     imagePath: 'assets/images/boards/neon_board.png',
//     useGradients: true,
//     gradientColors: [Color(0xFF000000), Color(0xFF1A1A1A)],
//   );
//
//   static BoardTheme getTheme(BoardThemeType type) {
//     switch (type) {
//       case BoardThemeType.classic:
//         return classic;
//       case BoardThemeType.modern:
//         return modern;
//       case BoardThemeType.colorful:
//         return colorful;
//       case BoardThemeType.wooden:
//         return wooden;
//       case BoardThemeType.neon:
//         return neon;
//     }
//   }
//
//   static List<BoardTheme> getAllThemes() {
//     return [classic, modern, colorful, wooden, neon];
//   }
//
//   BoxDecoration getBoardDecoration() {
//     if (useGradients && gradientColors != null && gradientColors!.length >= 2) {
//       return BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: gradientColors!,
//         ),
//         borderRadius: BorderRadius.circular(8),
//       );
//     }
//
//     return BoxDecoration(
//       color: backgroundColor,
//       borderRadius: BorderRadius.circular(8),
//     );
//   }
//
//   // Get theme by name
//   static BoardTheme? getThemeByName(String name) {
//     try {
//       return getAllThemes().firstWhere((theme) => theme.name == name);
//     } catch (e) {
//       return null;
//     }
//   }
//
//   // Get player color by index
//   Color getPlayerColor(int index) {
//     if (index >= 0 && index < playerColors.length) {
//       return playerColors[index];
//     }
//     return playerColors.first;
//   }
//
//   // Get home area decoration
//   BoxDecoration getHomeAreaDecoration(int playerIndex) {
//     return BoxDecoration(
//       color: homeAreaColor,
//       shape: BoxShape.circle,
//       border: Border.all(color: getPlayerColor(playerIndex), width: 2),
//       boxShadow: [
//         BoxShadow(
//           color: getPlayerColor(playerIndex).withValues(alpha: (0.3 * 255)),
//           blurRadius: 8,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     );
//   }
//
//   // Get center decoration
//   BoxDecoration getCenterDecoration() {
//     return BoxDecoration(
//       color: centerColor,
//       shape: BoxShape.circle,
//       border: Border.all(color: boardBorderColor, width: 2),
//       boxShadow: [
//         BoxShadow(
//           color: centerColor.withValues(alpha: (0.4 * 255)),
//           blurRadius: 10,
//           offset: const Offset(0, 5),
//         ),
//       ],
//     );
//   }
// }



