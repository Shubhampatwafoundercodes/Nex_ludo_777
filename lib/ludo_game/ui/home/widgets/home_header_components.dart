import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/main.dart';
import 'package:provider/provider.dart';

// ── Top Bar (Profile & Wallet Pills) ──
class HomeTopBar extends StatelessWidget {
  final VoidCallback onSafeNavigateProfile;
  final VoidCallback onSafeNavigateWallet;

  const HomeTopBar({
    super.key,
    required this.onSafeNavigateProfile,
    required this.onSafeNavigateWallet,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, auth, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ── Profile pill ──
              GestureDetector(
                onTap: onSafeNavigateProfile,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.15),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                          border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: auth.currentAvatarUrl.isNotEmpty
                              ? CachedNetworkImage(
                            imageUrl: auth.currentAvatarUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFFFD700),
                              ),
                            ),
                            errorWidget: (_, __, ___) => const Icon(
                              Icons.person,
                              color: Colors.white54,
                              size: 32,
                            ),
                          )
                              : const Icon(
                            Icons.person,
                            color: Colors.white54,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: auth.userName.split(' ').first,
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          ConstText(
                            text: '${auth.gamesWon}/${auth.gamesPlayed} wins',
                            color: Colors.white.withAlpha(140),
                            fontSize: 10,
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withAlpha(160),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),

              // ── Wallet pill ──
              GestureDetector(
                onTap: onSafeNavigateWallet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                        ),
                        child: const Center(
                          child: Text('🪙', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: '₹${auth.walletAmount.toStringAsFixed(2)}',
                            color: const Color(0xFFFFD700),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          ConstText(
                            text: 'Wallet',
                            color: Colors.white.withAlpha(140),
                            fontSize: 10,
                            letterHeight: 0,
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.25),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Color(0xFFFFD700),
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Header Logo ──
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
                child: const ConstText(text: '🎲', fontSize: 30),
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

// ── Stats Row ──
class HomeStatsRow extends StatelessWidget {
  final ProfileProvider profile;

  const HomeStatsRow({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final stats = [
      {'icon': '🎮', 'label': 'Games', 'value': '${profile.gamesPlayed}'},
      {'icon': '👥', 'label': 'Lost', 'value': '${profile.gamesLost ?? 0}'},
      {'icon': '🏆', 'label': 'Wins', 'value': '${profile.gamesWon}'},
      {'icon': '⭐', 'label': 'Level', 'value': 'Lv. ${profile.level ?? 1}'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: stats.map((stat) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstText(text: stat['icon']!, fontSize: 18),
                const SizedBox(height: 2),
                ConstText(
                  text: stat['value']!,
                  color: const Color(0xFFFFD700),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
                ConstText(
                  text: stat['label']!,
                  color: Colors.white.withAlpha(90),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── Live Ticker ──
class HomeTicker extends StatelessWidget {
  final List<String> tickers;

  const HomeTicker({super.key, required this.tickers});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(80),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD700).withAlpha(50), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const ConstText(
              text: 'LIVE',
              color: Colors.black,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AutoTicker(
              messages: tickers,
              style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
