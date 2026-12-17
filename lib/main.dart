import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_provider.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/audio_service.dart';
import 'package:nex_ludo_777/ludo_game/constant/audio/game_haptics.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/set_up_provider.dart';
import 'package:nex_ludo_777/ludo_game/offline/provider/theme_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_lobby_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/service/agora_service.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/connectivity_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/notification_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:nex_ludo_777/ludo_game/service/fcm_service.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

double screenWidth = 0;
double screenHeight = 0;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WakelockPlus.enable(); // Prevents screen from turning off
  AudioService.instance.init();
  GameHaptics.instance.init();

  // Non-blocking FCM initialization (SplashScreen opens immediately without freezing!)
  FcmService.instance.initialize();

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = rootNavigatorKey;
UserProvider? globalUserProvider;
AuthProvider? globalAuthProvider;
ConnectivityProvider? globalConnectivityProvider;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => VoiceProvider()..init()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => OfflineGameProvider()),
        ChangeNotifierProvider(create: (_) => OnlineGameProvider()),
        ChangeNotifierProvider(create: (_) => OnlineLobbyProvider()),
        ChangeNotifierProvider(create: (_) => SetupProvider()),
        ChangeNotifierProvider(create: (_) => AssetThemeService()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => AudioProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          screenWidth = constraints.maxWidth;
          screenHeight = constraints.maxHeight;
          globalUserProvider = context.read<UserProvider>();
          globalAuthProvider = context.read<AuthProvider>();
          globalConnectivityProvider = context.read<ConnectivityProvider>();

          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router,
            title: 'Nex Ludo 777',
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
                      if (connectivity.isOnline && !connectivity.isServerDown) {
                        return const SizedBox.shrink();
                      }

                      String title = connectivity.isOnline
                          ? "Server Maintenance"
                          : "No Internet Connection";
                      String subtitle = connectivity.isOnline
                          ? "Our servers are currently busy or under maintenance. Please try again later."
                          : "Please check your network settings and reconnect to continue playing.";
                      IconData iconData = connectivity.isOnline
                          ? Icons.dns_outlined
                          : Icons.wifi_off_rounded;

                      return Positioned.fill(
                        child: Material(
                          color: Colors.black.withOpacity(0.6),
                          child: Center(
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 40),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(iconData,
                                        color: Colors.red.shade600, size: 48),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    subtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        if (!connectivity.isOnline) {
                                          connectivity.checkConnection();
                                        } else {
                                          connectivity.setServerDown(false);
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red.shade600,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        connectivity.isOnline
                                            ? "Try Again"
                                            : "Check Again",
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
