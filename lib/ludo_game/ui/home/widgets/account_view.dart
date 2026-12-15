import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nex_ludo_777/ludo_game/res/app_router.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/account/payout_settings_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';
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

  void _launchWhatsApp(String message) async {
    final url = Uri.parse("https://wa.me/?text=${Uri.encodeComponent(message)}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _logout(BuildContext context) async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();

    await userProvider.logout();
    authProvider.reset();

    if (!context.mounted) return;
    context.go(AppRouter.login);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        final coins = '₹${profile.walletAmount.toStringAsFixed(2)}';
        final username = profile.userName.isNotEmpty ? profile.userName : 'PLAYER3722';
        final phone = profile.userPhone.isNotEmpty ? profile.userPhone : '7271023722';
        final userId = profile.userId.isNotEmpty ? profile.userId : 'SEB6F4B7';
        final referralCode = userId.toUpperCase();
        final referralLink = "https://nexludo.consultify.site/auth?refer=$referralCode";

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
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Content Scroll Area ─────────────────────────────────────
                Expanded(
                  child: RefreshIndicator(
                    color: const Color(0xFF6C5CE7),
                    onRefresh: () async {
                      await profile.fetchProfile();
                    },
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      child: Column(
                      children: [
                        // ── Profile Avatar & Name Section ────────────────────
                        Center(
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFE8EAF6),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: profile.currentAvatarUrl.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: profile.currentAvatarUrl,
                                              fit: BoxFit.cover,
                                              errorWidget: (_, __, ___) => const Icon(
                                                Icons.person_rounded,
                                                color: Color(0xFF536DFE),
                                                size: 50,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.person_rounded,
                                              color: Color(0xFF536DFE),
                                              size: 50,
                                            ),
                                    ),
                                  ),

                                  // Camera Edit Badge Icon
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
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
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              Text(
                                username.toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF1B1C33),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  fontFamily: 'Poppins',
                                ),
                              ),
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
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Stats Cards Row (GAMES PLAYED | TOTAL WINS) ──────
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                label: "GAMES PLAYED",
                                value: "${profile.gamesPlayed}",
                                valueColor: const Color(0xFF1B1C33),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _buildStatCard(
                                label: "TOTAL WINS",
                                value: "${profile.gamesWon}",
                                valueColor: const Color(0xFF4CAF50),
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
                                        Text(
                                          "10 per friend + 2% lifetime commission",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 11,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Text(
                                    "View All >",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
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
                                      child: const Column(
                                        children: [
                                          Text(
                                            "FRIENDS JOINED",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            "0",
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
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Column(
                                        children: [
                                          Text(
                                            "TOTAL EARNED",
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            "0",
                                            style: TextStyle(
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

                              // Referral Code Box (Only Referral Code kept)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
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
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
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

                              const SizedBox(height: 14),

                              // WhatsApp Share Button
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  onPressed: () => _launchWhatsApp(
                                    "🎮 Play Ludo Nexus with me and get instant coins bonus!\nJoin using my referral code: $referralCode\nLink: $referralLink",
                                  ),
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
                          icon: Icons.account_balance_rounded,
                          iconBgColor: const Color(0xE8E0F2F1),
                          iconColor: const Color(0xFF00897B),
                          title: "Payout Settings",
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
                          icon: Icons.emoji_events_outlined,
                          iconBgColor: const Color(0xFFFFF8E1),
                          iconColor: const Color(0xFFF57F17),
                          title: "Tournaments",
                          onTap: onTournamentsTap,
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.sports_esports_rounded,
                          iconBgColor: const Color(0xFFE8EAF6),
                          iconColor: const Color(0xFF3949AB),
                          title: "Game Rules & Safety",
                          subtitle: "Child safety and game rules",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "📜 Game Rules & Safety",
                                'content': "Game rules and child safety information.",
                                'icon': Icons.sports_esports_rounded,
                                'iconColor': const Color(0xFF3949AB),
                                'contentSelector': (ProfileProvider p) => p.childSafety,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.privacy_tip_rounded,
                          iconBgColor: const Color(0xFFF5F5F5),
                          iconColor: const Color(0xFF616161),
                          title: "Privacy Policy",
                          subtitle: "How we protect your data",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "🔒 Privacy Policy",
                                'content': "Privacy policy and data protection terms.",
                                'icon': Icons.privacy_tip_rounded,
                                'iconColor': const Color(0xFF616161),
                                'contentSelector': (ProfileProvider p) => p.privacyPolicy,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.description_rounded,
                          iconBgColor: const Color(0xFFF5F5F5),
                          iconColor: const Color(0xFF616161),
                          title: "Terms & Conditions",
                          subtitle: "Rules and guidelines for playing",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "📄 Terms & Conditions",
                                'content': "Terms and conditions for playing Nex Ludo.",
                                'icon': Icons.description_rounded,
                                'iconColor': const Color(0xFF616161),
                                'contentSelector': (ProfileProvider p) => p.termsConditions,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.monetization_on_rounded,
                          iconBgColor: const Color(0xFFFFF3E0),
                          iconColor: const Color(0xFFE65100),
                          title: "Virtual Coins Policy",
                          subtitle: "Rules regarding in-game virtual coins",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "🪙 Virtual Coins Policy",
                                'content': "Rules regarding in-game virtual coins.",
                                'icon': Icons.monetization_on_rounded,
                                'iconColor': const Color(0xFFE65100),
                                'contentSelector': (ProfileProvider p) => p.virtualCoinPolicy,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.delete_outline_rounded,
                          iconBgColor: const Color(0xFFFFEBEE),
                          iconColor: const Color(0xFFD32F2F),
                          title: "Account Deletion Policy",
                          subtitle: "How to delete your account",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "🗑️ Account Deletion Policy",
                                'content': "Account deletion instructions and policies.",
                                'icon': Icons.delete_outline_rounded,
                                'iconColor': const Color(0xFFD32F2F),
                                'contentSelector': (ProfileProvider p) => p.accountDeletionPolicy,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.info_outline_rounded,
                          iconBgColor: const Color(0xFFF5F5F5),
                          iconColor: const Color(0xFF616161),
                          title: "Disclaimer",
                          subtitle: "General application disclaimer",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "ℹ️ Disclaimer",
                                'content': "General application disclaimer.",
                                'icon': Icons.info_outline_rounded,
                                'iconColor': const Color(0xFF616161),
                                'contentSelector': (ProfileProvider p) => p.disclaimer,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildOptionCard(
                          icon: Icons.autorenew_rounded,
                          iconBgColor: const Color(0xFFF5F5F5),
                          iconColor: const Color(0xFF616161),
                          title: "Refund Policy",
                          subtitle: "Refund and virtual coins policy terms",
                          onTap: () {
                            context.push(
                              AppRouter.policy,
                              extra: {
                                'title': "Refund Policy",
                                'content': "Refund and virtual coins policy terms.",
                                'icon': Icons.autorenew_rounded,
                                'iconColor': const Color(0xFF616161),
                                'contentSelector': (ProfileProvider p) => p.virtualCoinPolicy,
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        // Logout Account Button
                        Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFFFEBEE),
                              width: 1.2,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => _logout(context),
                            borderRadius: BorderRadius.circular(18),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  color: Color(0xFFFF5252),
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Logout Account",
                                  style: TextStyle(
                                    color: Color(0xFFFF5252),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Version Info
                        const Text(
                          "VERSION 1.0.0 (BETA)",
                          style: TextStyle(
                            color: Color(0xFFB0B7C3),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            fontFamily: 'Poppins',
                          ),
                        ),

                        const SizedBox(height: 100), // Bottom navbar space
                      ],
                    ),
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

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF8E8EA9),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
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
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF1B1C33),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
          subtitle: subtitle != null && subtitle.isNotEmpty
              ? Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8E8EA9),
                    fontSize: 11,
                    fontFamily: 'Poppins',
                  ),
                )
              : null,
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Color(0xFFC4C8D8),
            size: 16,
          ),
        ),
      ),
    );
  }
}
