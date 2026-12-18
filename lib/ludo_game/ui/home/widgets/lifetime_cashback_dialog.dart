import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/add_cash_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LifetimeCashbackDialog extends StatelessWidget {
  const LifetimeCashbackDialog({super.key});

  static Future<void> show(BuildContext context, {bool forceShow = false}) async {
    final profile = context.read<ProfileProvider>();

    // 🛑 If coupon is ALREADY CLAIMED (`already_claimed == true`), DO NOT SHOW POPUP!
    if (!forceShow && profile.isCouponClaimed) {
      return;
    }

    if (!forceShow) {
      final prefs = await SharedPreferences.getInstance();
      final alreadyShown = prefs.getBool('has_shown_cashback_promo_popup') ?? false;
      if (alreadyShown) return;
      await prefs.setBool('has_shown_cashback_promo_popup', true);
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.75),
      builder: (_) => const LifetimeCashbackDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    final coupon = profile.depositCoupon;
    final couponCode = profile.depositCouponCode.isNotEmpty
        ? profile.depositCouponCode
        : (coupon?.code ?? "LIFETIME15");
    final couponTitle = coupon?.title ?? "LIFETIME DEPOSIT CASHBACK";
    final couponDesc = coupon?.description ?? "10% cashback on your deposit";
    final minDep = coupon?.minDepositAmount ?? profile.minDepositAmount;
    final minDepText = minDep > 0 ? "Min deposit ₹$minDep" : "No expiry • Valid on all deposits";

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            decoration: BoxDecoration(
              color: const Color(0xFF04261C),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFF10B981).withOpacity(0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withOpacity(0.18),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                // ── Top Bar: Close (X) & Badge ─────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Close Button (X)
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF093E30),
                          border: Border.all(
                            color: const Color(0xFF34D399).withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFD1FAE5),
                          size: 20,
                        ),
                      ),
                    ),

                    // Badge: ALWAYS AVAILABLE
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF07382B),
                        border: Border.all(
                          color: const Color(0xFF34D399).withOpacity(0.6),
                          width: 1.2,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFF34D399),
                            size: 13,
                          ),
                          SizedBox(width: 5),
                          Text(
                            "ALWAYS AVAILABLE",
                            style: TextStyle(
                              color: Color(0xFF34D399),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Center Gift Icon ───────────────────────────────
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: const Color(0xFF094737),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF10B981).withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.25),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF4757),
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF6B81), Color(0xFFEE5253)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        size: 32,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ── Subheader ──────────────────────────────────────
                Text(
                  couponTitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    fontFamily: 'Poppins',
                  ),
                ),

                const SizedBox(height: 6),

                // ── Main Text: Get 10% cashback ────────────────────
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: "Get\n",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          height: 1.1,
                        ),
                      ),
                      TextSpan(
                        text: "10% cashback",
                        style: TextStyle(
                          color: Color(0xFF00E6A5),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Description ────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    couponDesc,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFA7F3D0),
                      fontSize: 13,
                      height: 1.4,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Offer Code Box ──────────────────────────────────
                CustomPaint(
                  painter: _DashedRectPainter(
                    color: const Color(0xFF10B981).withOpacity(0.7),
                    strokeWidth: 1.5,
                    gap: 5,
                    dash: 6,
                    radius: 16,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF073528),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Your offer code",
                          style: TextStyle(
                            color: Color(0xFFA7F3D0),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        Text(
                          couponCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ── Sub-caption ─────────────────────────────────────
                Text(
                  minDepText,
                  style: const TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                  ),
                ),

                const SizedBox(height: 22),

                // ── Primary Action Button ───────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddCashScreen(initialPromoCode: couponCode),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E6A5),
                      shadowColor: const Color(0xFF00E6A5).withOpacity(0.4),
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Claim 10% cashback",
                      style: TextStyle(
                        color: Color(0xFF04261C),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Secondary Action Button ────────────────────────
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      "Maybe later",
                      style: TextStyle(
                        color: Color(0xFFA7F3D0),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double radius;

  _DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.gap = 5,
    this.dash = 6,
    this.radius = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dashPath.addPath(
          metric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
