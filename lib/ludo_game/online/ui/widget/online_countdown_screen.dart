import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_online_screen.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

class OnlineCountdownScreen extends StatefulWidget {
  const OnlineCountdownScreen({super.key});

  @override
  State<OnlineCountdownScreen> createState() => _OnlineCountdownScreenState();
}

class _OnlineCountdownScreenState extends State<OnlineCountdownScreen> with TickerProviderStateMixin {
  int _counter = 5;
  Timer? _timer;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  OnlineGameProvider? _provider;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _startTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_provider == null) {
      _provider = context.read<OnlineGameProvider>();
      _provider!.addListener(_onStateChange);
    }
  }

  void _onStateChange() {
    if (!mounted) return;
    if (_provider?.state == OnlineProviderState.playing) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: _provider!,
            child: const OnlineLudoScreen(),
          ),
        ),
      );
    }
  }

  void _startTimer() {
    _controller.forward(from: 0.0);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_counter > 1) {
        if (mounted) {
          setState(() {
            _counter--;
          });
          _controller.forward(from: 0.0);
        }
      } else {
        _timer?.cancel();
        _provider?.finishCountdown();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _provider?.removeListener(_onStateChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.85),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ConstText(
              text: "GAME STARTING IN",
              color: Colors.white70,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
            const SizedBox(height: 40),
            ScaleTransition(
              scale: _scaleAnimation,
              child: Text(
                '$_counter',
                style: const TextStyle(
                  fontSize: 120,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFFD700),
                  shadows: [
                    Shadow(color: Colors.orange, blurRadius: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 60),
            const CircularProgressIndicator(
              color: Color(0xFFFFD700),
            ),
            const SizedBox(height: 20),
            const ConstText(
              text: "Get your dice ready!",
              color: Colors.white54,
              fontSize: 16,
              fontStyle: FontStyle.italic,
            ),
          ],
        ),
      ),
    );
  }
}
