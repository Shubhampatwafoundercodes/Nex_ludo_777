import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';

class HomeNoticeBar extends StatelessWidget {
  final List<String>? notices;

  const HomeNoticeBar({
    super.key,
    this.notices,
  });

  @override
  Widget build(BuildContext context) {
    final list = notices ??
        [
          'Our WhatsApp support number has been updated. Please contact official support for queries.',
          'Welcome to Nex Ludo! Win instant coin rewards in daily tournaments.',
        ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EB),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFFFE0B2).withOpacity(0.6),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Speaker Icon Badge
          Container(
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: Color(0xFFFF6D00),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),

          // NOTICE Badge
          const Text(
            'NOTICE',
            style: TextStyle(
              color: Color(0xFFD84315),
              fontWeight: FontWeight.w900,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(width: 10),

          // Marquee / AutoTicker text
          Expanded(
            child: AutoTicker(
              messages: list,
              style: const TextStyle(
                color: Color(0xFF6D4C41),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
