import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/change_password_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/game_history_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/payout_settings_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/policy_detail_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountView extends StatelessWidget {
  final VoidCallback? onBackTap;
  final VoidCallback? onTournamentsTap;
  final VoidCallback? onEditProfileTap;

  const AccountView({
    super.key,
    this.onBackTap,
    this.onTournamentsTap,
    this.onEditProfileTap,
  });

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AppToast.showSuccess(context, '$label copied to clipboard!');
  }

  void _shareReferralCode(String referralCode) {
    final message = "🎮 Play Nex Ludo 777 & Win Cash Rewards!\n\nDownload App:\nhttps://nexludo777.com\n\nUse My Referral Code:\n$referralCode";
    Share.share(message);
  }

  void _navigateToPolicy(BuildContext context, String title, String content) {
    Navigator.push(
      context,
      SmoothPageRoute(
        child: PolicyDetailScreen(title: title, content: content),
      ),
    );
  }

  void _logout(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final profileProvider = context.read<ProfileProvider>();

    await userProvider.logout();
    profileProvider.clear();
    authProvider.reset();

    if (context.mounted) {
      context.go(AppRouter.login);
    }
  }

  void _launchUrlHelper(BuildContext context, String urlStr) async {
    final cleanUrl = urlStr.trim();
    if (cleanUrl.isEmpty) return;
    try {
      final uri = Uri.parse(cleanUrl);

      // 1. Try launching directly via external application mode
      bool launched = false;
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}

      // 2. Fallback to platform default mode if external app failed
      if (!launched) {
        try {
          launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
        } catch (_) {}
      }

      // 3. Fallback to canLaunchUrl
      if (!launched && await canLaunchUrl(uri)) {
        await launchUrl(uri);
        launched = true;
      }

      if (!launched && context.mounted) {
        AppToast.showError(context, 'Could not launch link');
      }
    } catch (e) {
      if (context.mounted) AppToast.showError(context, 'Could not open link: $e');
    }
  }

  void _showHelpSupportBottomSheet(BuildContext context, ProfileProvider profile) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).padding.bottom;
        return Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset > 0 ? bottomInset + 16 : 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00ACC1).withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.headset_mic_rounded,
                  color: Color(0xFF00ACC1),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Help & Customer Support',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Contact our support team anytime for assistance',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 24),

              // ── Telegram Channel Button ──
              if (profile.telegramLink.isNotEmpty) ...[
                _buildSupportTile(
                  icon: Icons.send_rounded,
                  iconBg: const Color(0xFFE0F2FE),
                  iconColor: const Color(0xFF0284C7),
                  title: 'Telegram Channel',
                  subtitle: 'Join official Telegram channel for updates',
                  buttonText: 'JOIN TELEGRAM',
                  onTap: () => _launchUrlHelper(context, profile.telegramLink),
                ),
                const SizedBox(height: 12),
              ],

              // ── Support Email Button ──
              _buildSupportTile(
                icon: Icons.email_outlined,
                iconBg: const Color(0xFFEEF2FF),
                iconColor: const Color(0xFF4F46E5),
                title: 'Support Email',
                subtitle: profile.supportEmail,
                buttonText: 'EMAIL US',
                onTap: () => _launchUrlHelper(context, 'mailto:${profile.supportEmail}'),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSupportTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: iconColor,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: Text(
              buttonText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).padding.bottom;
        return Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset > 0 ? bottomInset + 16 : 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFEF4444),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Logout Account?',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to log out of your account?\nYou will need to login again to play games.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  height: 1.5,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'CANCEL',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _logout(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'LOGOUT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        final coins = '₹${profile.walletAmount.toStringAsFixed(2)}';
        final username = profile.userName.isNotEmpty ? profile.userName : 'PLAYER';
        final phone = profile.userPhone.isNotEmpty ? profile.userPhone : '';
        final referralCode = profile.referralCode.isNotEmpty
            ? profile.referralCode
            : profile.userId.isNotEmpty
                ? profile.userId.toUpperCase()
                : 'LUDO777';

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),

                // ── Top Bar Header (< My Account     [0.00]) ───────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: onBackTap,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF1B1C33),
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "My Account",
                        style: TextStyle(
                          color: Color(0xFF1B1C33),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const Spacer(),

                      // Top Right Wallet Balance Pill
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(child: const WalletScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C5CE7),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            coins,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ── Main Scrollable Body ─────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        // ── Profile Avatar & Name Card ───────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Avatar Container
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  Container(
                                    width: 86,
                                    height: 86,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFF6C5CE7),
                                        width: 3,
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(43),
                                      child: profile.currentAvatarUrl.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: profile.currentAvatarUrl,
                                              fit: BoxFit.cover,
                                              errorWidget: (_, __, ___) => _buildDefaultAvatar(),
                                            )
                                          : _buildDefaultAvatar(),
                                    ),
                                  ),

                                  // Camera / Edit Avatar Button
                                  GestureDetector(
                                    onTap: onEditProfileTap,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF6C5CE7),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              Text(
                                username,
                                style: const TextStyle(
                                  color: Color(0xFF1B1C33),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              if (phone.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  phone,
                                  style: const TextStyle(
                                    color: Color(0xFF536DFE),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── All 4 Player Stats Cards (Played, Won, Lost, Win Rate) ──
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                label: "PLAYED",
                                value: "${profile.gamesPlayed}",
                                valueColor: const Color(0xFF1B1C33),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatCard(
                                label: "WON",
                                value: "${profile.gamesWon}",
                                valueColor: const Color(0xFF4CAF50),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatCard(
                                label: "LOST",
                                value: "${profile.gamesLost}",
                                valueColor: const Color(0xFFE53935),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildStatCard(
                                label: "WIN RATE",
                                value: profile.winRate,
                                valueColor: const Color(0xFFFB8C00),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Refer & Earn Purple Card ────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C5CE7), Color(0xFF8E44AD)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C5CE7).withOpacity(0.35),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text('🎁', style: TextStyle(fontSize: 20)),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Refer & Earn",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // FRIENDS JOINED & TOTAL EARNED Sub-stats
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        children: [
                                          const Text(
                                            "FRIENDS JOINED",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "${profile.friendsJoined}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Column(
                                        children: [
                                          const Text(
                                            "TOTAL EARNED",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "₹${profile.totalEarned.toStringAsFixed(2)}",
                                            style: const TextStyle(
                                              color: Color(0xFF00E676),
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // Referral Code Box (Tap to Copy Only Referral Code)
                              GestureDetector(
                                onTap: () => _copyToClipboard(
                                  context,
                                  referralCode,
                                  "Referral code",
                                ),
                                behavior: HitTestBehavior.opaque,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.white24, width: 1),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "YOUR REFERRAL CODE",
                                            style: TextStyle(
                                              color: Colors.white60,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            referralCode,
                                            style: const TextStyle(
                                              color: Color(0xFF00E5FF),
                                              fontSize: 17,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.5,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ],
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => _copyToClipboard(
                                          context,
                                          referralCode,
                                          "Referral code",
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white54),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                        ),
                                        icon: const Icon(Icons.copy_rounded, size: 14),
                                        label: const Text(
                                          "COPY CODE",
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // WhatsApp / Native App Share Button
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: () => _shareReferralCode(referralCode),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00C853),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 2,
                                  ),
                                  icon: const Icon(Icons.share_rounded, size: 18),
                                  label: const Text(
                                    "Share on WhatsApp",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Options List Cards ─────────────────────────────
                        _buildOptionCard(
                          icon: Icons.person_outline_rounded,
                          iconBgColor: const Color(0xFFE3F2FD),
                          iconColor: const Color(0xFF1E88E5),
                          title: "Edit Profile",
                          onTap: onEditProfileTap,
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.lock_reset_rounded,
                          iconBgColor: const Color(0xFFF3E5F5),
                          iconColor: const Color(0xFF8E24AA),
                          title: "Change Password",
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                child: const ChangePasswordScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.account_balance_rounded,
                          iconBgColor: const Color(0xE8E0F2F1),
                          iconColor: const Color(0xFF00897B),
                          title: "Add / View Bank Account",
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                child: const PayoutSettingsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.sports_esports_rounded,
                          iconBgColor: const Color(0xFFE8F5E9),
                          iconColor: const Color(0xFF2E7D32),
                          title: "Game History",
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                child: const GameHistoryScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.emoji_events_outlined,
                          iconBgColor: const Color(0xFFFFF3E0),
                          iconColor: const Color(0xFFFB8C00),
                          title: "Tournaments & Contests",
                          onTap: onTournamentsTap,
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.menu_book_rounded,
                          iconBgColor: const Color(0xFFE0F2FE),
                          iconColor: const Color(0xFF0284C7),
                          title: "Game Rules & Instructions",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Game Instructions & Rules",
                            profile.gameInstructions,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.privacy_tip_outlined,
                          iconBgColor: const Color(0xFFEDE7F6),
                          iconColor: const Color(0xFF7E57C2),
                          title: "Privacy Policy",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Privacy Policy",
                            profile.privacyPolicy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.gavel_rounded,
                          iconBgColor: const Color(0xFFE8EAF6),
                          iconColor: const Color(0xFF3F51B5),
                          title: "Terms & Conditions",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Terms & Conditions",
                            profile.termsConditions,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.account_balance_wallet_outlined,
                          iconBgColor: const Color(0xFFFEF3C7),
                          iconColor: const Color(0xFFD97706),
                          title: "Virtual Amount Policy",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Virtual Amount Policy",
                            profile.virtualCoinPolicy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.delete_outline_rounded,
                          iconBgColor: const Color(0xFFFFEBEE),
                          iconColor: const Color(0xFFE53935),
                          title: "Account Deletion Policy",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Account Deletion Policy",
                            profile.accountDeletionPolicy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.info_outline_rounded,
                          iconBgColor: const Color(0xFFF1F5F9),
                          iconColor: const Color(0xFF475569),
                          title: "Disclaimer & Legal Info",
                          onTap: () => _navigateToPolicy(
                            context,
                            "Disclaimer",
                            profile.disclaimer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.send_rounded,
                          iconBgColor: const Color(0xFFE0F2FE),
                          iconColor: const Color(0xFF0284C7),
                          title: "Telegram Channel",
                          onTap: () => _launchUrlHelper(context, profile.telegramLink),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.headset_mic_outlined,
                          iconBgColor: const Color(0xFFE0F7FA),
                          iconColor: const Color(0xFF00ACC1),
                          title: "Help & Customer Support",
                          onTap: () => _showHelpSupportBottomSheet(context, profile),
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.logout_rounded,
                          iconBgColor: const Color(0xFFFFEBEE),
                          iconColor: const Color(0xFFE53935),
                          title: "Logout Account",
                          onTap: () => _showLogoutConfirmationDialog(context),
                        ),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFF6C5CE7).withOpacity(0.12),
      child: const Icon(
        Icons.person_rounded,
        size: 42,
        color: Color(0xFF6C5CE7),
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8F90A6),
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
              fontFamily: 'Poppins',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFamily: 'Poppins',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1B1C33),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Color(0xFFC7C7CC),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
