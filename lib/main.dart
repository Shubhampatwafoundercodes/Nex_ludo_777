import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/ludo_board.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_set_up_screen.dart';

import 'package:provider/provider.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OfflineGameProvider(),),
        ChangeNotifierProvider(create: (_) => SetupProvider(),),
        ChangeNotifierProvider(create: (_) => AssetThemeService(),),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Ludo Game',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home:  LudoSetupScreen(),

      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../../Res/My_color.dart';


