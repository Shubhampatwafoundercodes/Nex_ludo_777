import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:provider/provider.dart';

class OnlineDisqualifiedModal extends StatelessWidget {
  final String? reason;

  const OnlineDisqualifiedModal({
    super.key,
    this.reason,
  });

  @override
  Widget build(BuildContext context) {
    void handleReturnHome() {
      final game = context.read<OnlineGameProvider>();
      final userId = context.read<UserProvider>();

      game.leaveRoom(userId.userId.toString());
      Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(builder: (_) => const NewLudoHomeScreen()),
        (route) => false,
      );
    }

    return PopScope(
      canPop: false,
      child: Container(
        color: Colors.black.withOpacity(0.85),
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1B4B),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFFF453A).withOpacity(0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF453A).withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Header
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF453A).withOpacity(0.15),
                  border: Border.all(
                    color: const Color(0xFFFF453A).withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.timer_off_rounded,
                  color: Color(0xFFFF453A),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'DISQUALIFIED',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFFF453A),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),

              Text(
                reason?.isNotEmpty == true
                    ? reason!
                    : 'You missed 3 consecutive turns due to inactivity and have been disqualified from this match.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  height: 1.4,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 24),

              // RETURN TO HOME Button
              GestureDetector(
                onTap: handleReturnHome,
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF453A), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF453A).withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'RETURN TO HOME',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
