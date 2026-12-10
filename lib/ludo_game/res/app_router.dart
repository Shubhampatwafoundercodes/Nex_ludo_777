import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/account_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/auth/login_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/auth/otp_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/notifications/notifications_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/splash/splash_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/turbo/ludo_turbo_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/add_cash_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/withdraw_money_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String home = '/home';
  static const String account = '/account';
  static const String editProfile = '/edit-profile';
  static const String wallet = '/wallet';
  static const String payoutSettings = '/payout-settings';
  static const String gameHome = '/game-home';
  static const String policy = '/policy';
  static const String ludoTurbo = '/ludo-turbo';
  static const String notifications = '/notifications';
  static const String addCash = '/add-cash';
  static const String withdraw = '/withdraw';

  static CustomTransitionPage _buildSmoothPage({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curveAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curveAnimation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curveAnimation),
            child: child,
          ),
        );
      },
    );
  }

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: splash,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: login,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const PremiumLudoLogin(),
        ),
      ),
      GoRoute(
        path: otp,
        pageBuilder: (context, state) {
          final phone = state.extra as String? ?? '';
          return _buildSmoothPage(
            context: context,
            state: state,
            child: OtpVerifyScreen(phone: phone),
          );
        },
      ),
      GoRoute(
        path: home,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const NewLudoHomeScreen(),
        ),
      ),
      GoRoute(
        path: account,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const AccountScreen(),
        ),
      ),
      GoRoute(
        path: editProfile,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: wallet,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const WalletScreen(),
        ),
      ),
      GoRoute(
        path: payoutSettings,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const PayoutSettingsScreen(),
        ),
      ),
      GoRoute(
        path: gameHome,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const NewLudoHomeScreen(),
        ),
      ),
      GoRoute(
        path: ludoTurbo,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const LudoTurboScreen(),
        ),
      ),
      GoRoute(
        path: notifications,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: addCash,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const AddCashScreen(),
        ),
      ),
      GoRoute(
        path: withdraw,
        pageBuilder: (context, state) => _buildSmoothPage(
          context: context,
          state: state,
          child: const WithdrawMoneyScreen(),
        ),
      ),
      GoRoute(
        path: policy,
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return _buildSmoothPage(
            context: context,
            state: state,
            child: PolicyDetailScreen(
              title: args['title'] ?? 'Policy',
              fallbackContent: args['content'] ?? '',
              icon: args['icon'] ?? Icons.info_outline,
              iconColor: args['iconColor'] ?? Colors.blue,
              contentSelector: args['contentSelector'],
            ),
          );
        },
      ),
    ],
  );
}
