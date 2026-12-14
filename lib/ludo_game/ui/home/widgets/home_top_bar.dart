import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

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
