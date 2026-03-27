
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/provider/online_lobby_provider.dart';
import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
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
        ChangeNotifierProvider(create: (_) => OnlineGameProvider(),),
        ChangeNotifierProvider(create: (_) => OnlineLobbyProvider(),),
        ChangeNotifierProvider(create: (_) => SetupProvider(),),
        ChangeNotifierProvider(create: (_) => AssetThemeService(),),
        ChangeNotifierProvider(create: (_) => AuthProvider(),),
        ChangeNotifierProvider(create: (_) => UserProvider(),),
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
            home: SplashScreen(),
            // home:  HomeScreen(),

          );
        }
      ),
    );
  }
}






