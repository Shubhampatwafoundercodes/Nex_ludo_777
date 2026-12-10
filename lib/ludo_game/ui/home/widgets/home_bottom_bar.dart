import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';

class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ConstText(
            text: 'v1.0.0',
            color: Colors.white.withAlpha(120),
            fontSize: 11,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 30.0),
            child: Row(
              children: [
                _colorDot(const Color(0xFFE53935)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFF43A047)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFF1E88E5)),
                const SizedBox(width: 4),
                _colorDot(const Color(0xFFFDD835)),
              ],
            ),
          ),
          ConstText(
            text: 'Made with ❤️',
            color: Colors.white.withAlpha(120),
            fontSize: 11,
          ),
        ],
      ),
    );
  }

  Widget _colorDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color.withOpacity(0.6), blurRadius: 4)],
      ),
    );
  }
}
