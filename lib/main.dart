import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/offline_ludo_board.dart';
import 'package:ludo_game/ludo_game/service/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/ui/ludo_set_up_screen.dart';
import 'package:ludo_game/ludo_game/ui/splash_screen.dart';

import 'package:provider/provider.dart';
double screenWidth = 0;
double screenHeight = 0;

void main()async {
  WidgetsFlutterBinding.ensureInitialized();

  await AudioService.instance.init();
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
      child:  LayoutBuilder(
        builder: (context, constraints) {
         screenWidth = constraints.maxWidth;
          screenHeight = constraints.maxHeight;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Ludo Game',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            ),
            home:  SplashScreen(),

          );
        }
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../../Res/My_color.dart';


