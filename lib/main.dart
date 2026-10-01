
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_provider.dart';
import 'package:ludo_game/ludo_game/constant/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/theme_provider.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/provider/online_lobby_provider.dart';
import 'package:ludo_game/ludo_game/online/service/agora_service.dart';
import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/connectivity_provider.dart';
import 'package:ludo_game/ludo_game/ui/splash_screen.dart';

import 'package:provider/provider.dart';

import 'ludo_game/ui/provider/user_provider.dart';
double screenWidth = 0;
double screenHeight = 0;

void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await AudioService.instance.init();
  runApp(const MyApp());
}





final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
UserProvider?  globalUserProvider;
AuthProvider?  globalAuthProvider;
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider(),),
        ChangeNotifierProvider(create: (_) => AuthProvider(),),
        ChangeNotifierProvider(create: (_) => VoiceProvider()..init(),),
        ChangeNotifierProvider(create: (_) => ProfileProvider(),),
        ChangeNotifierProvider(create: (_) => OfflineGameProvider(),),
        ChangeNotifierProvider(create: (_) => OnlineGameProvider(),),
        ChangeNotifierProvider(create: (_) => OnlineLobbyProvider(),),
        ChangeNotifierProvider(create: (_) => SetupProvider(),),
        ChangeNotifierProvider(create: (_) => AssetThemeService(),),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider(),),

        ChangeNotifierProvider(create: (_) => AudioProvider()),


      ],
      child:  LayoutBuilder(
        builder: (context, constraints) {
         screenWidth = constraints.maxWidth;
          screenHeight = constraints.maxHeight;
         globalUserProvider = context.read<UserProvider>();
         globalAuthProvider = context.read<AuthProvider>();
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            title: 'Ludo Game',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            ),
            builder: (context, child) {
              return Stack(
                children: [
                  child!,
                  Consumer<ConnectivityProvider>(
                    builder: (context, connectivity, _) {
                      if (connectivity.isOnline) return const SizedBox.shrink();
                      return Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            color: Colors.red.shade800,
                            padding: EdgeInsets.only(
                              top: MediaQuery.of(context).padding.top + 8,
                              bottom: 8,
                            ),
                            alignment: Alignment.center,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.wifi_off, color: Colors.white, size: 18),
                                SizedBox(width: 10),
                                Text(
                                  "No Internet Connection",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
            home: SplashScreen(),
            // home:  HomeScreen(),

          );
        }
      ),
    );
  }
}






