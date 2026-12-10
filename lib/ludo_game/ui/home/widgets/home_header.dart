import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import 'package:nex_ludo_777/main.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          Image.asset(
            'assets/uiImage/ludo_logo.png',
            width: screenWidth * 0.35,
            height: screenHeight * 0.13,
            fit: BoxFit.contain,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
              const SizedBox(width: 4),
              _dot(6, const Color(0xFFFFD700)),
              const SizedBox(width: 4),
              AnimatedRotationWidget(
                child: const ConstText(
                  text: '🎲',
                  fontSize: 30,
                ),
              ),
              const SizedBox(width: 4),
              _dot(6, const Color(0xFFFFD700)),
              const SizedBox(width: 4),
              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dot(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
