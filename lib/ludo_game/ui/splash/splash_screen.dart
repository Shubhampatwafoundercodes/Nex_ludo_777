import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    ));

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLogin();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<ProfileProvider>();

      final isLoggedIn = await userProvider.loadUser();

      if (!mounted) return;

      if (isLoggedIn) {
        await authProvider.fetchProfile();
        if (!mounted) return;
        context.go(AppRouter.home);
      } else {
        context.go(AppRouter.login);
      }
    } catch (e) {
      if (!mounted) return;
      context.go(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF060412),
                Color(0xFF0E0926),
                Color(0xFF160E36),
                Color(0xFF090618),
              ],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/uiImage/ludo_logo.png",
                  width: MediaQuery.of(context).size.width * 0.65,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                ConstText(
                  text: "PREMIUM GAMING",
                  color: const Color(0xFF9E87F5),
                  fontSize: 12,
                  letterSpacing: 3.0,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 8),
                const ConstText(
                  text: "Play • Compete • Win",
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
