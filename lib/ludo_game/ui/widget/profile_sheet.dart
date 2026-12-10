import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/ui/auth/login_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/auth_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/user_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/home/new_ludo_home_screen.dart';
import 'package:provider/provider.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';

// ── Main Profile Screen ──
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileProvider>().fetchSettings();
    });
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Consumer<ProfileProvider>(
        builder: (ctx, profile, _) {
          if (profile.profileLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFD700)),
            );
          }
          return FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              slivers: [
                // ── AppBar ──
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: const Color(0xFF0D0D1A),
                  leading: GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const NewLudoHomeScreen()),
                        );
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  actions: [
                    // Quick Edit Profile Action in AppBar
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFFFD700).withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.edit_rounded,
                                color: Color(0xFFFFD700), size: 14),
                            SizedBox(width: 4),
                            ConstText(
                              text: 'Edit',
                              color: Color(0xFFFFD700),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      children: [
                        // BG gradient
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF1A1040), Color(0xFF0D0D1A)],
                            ),
                          ),
                        ),
                        // Gold glow behind avatar
                        Positioned(
                          top: 60,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFD700)
                                        .withOpacity(0.25),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Avatar
                        Positioned(
                          top: 60,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: _AvatarWidget(
                              url: profile.currentAvatarUrl,
                              size: 100,
                            ),
                          ),
                        ),
                        // Name + phone + Coins badge
                        Positioned(
                          bottom: 06,
                          left: 0,
                          right: 0,
                          child: Column(
                            children: [
                              ConstText(
                                text: profile.userName,
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                              const SizedBox(height: 2),
                              ConstText(
                                text: profile.userPhone,
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 13,
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.4)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🪙 ', style: TextStyle(fontSize: 12)),
                                    ConstText(
                                      text: '${profile.coins} Coins',
                                      color: const Color(0xFFFFD700),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // ── Stats Row ──
                        _sectionLabel('STATISTICS'),
                        const SizedBox(height: 12),
                        _StatsGrid(profile: profile),

                        const SizedBox(height: 28),

                        // ── Account Settings ──
                        _sectionLabel('ACCOUNT SETTINGS'),
                        const SizedBox(height: 12),
                        _MenuTile(
                          icon: Icons.edit_attributes_rounded,
                          title: 'Edit Profile',
                          subtitle: 'Change your name and avatar',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ── GAME & LEGAL ──
                        _sectionLabel('GAME & LEGAL'),
                        const SizedBox(height: 12),
                        _MenuTile(
                          icon: Icons.sports_esports_rounded,
                          title: 'Game Rules & Safety',
                          subtitle: 'Child safety and game rules',
                          onTap: () => _showInfoDialog(
                            context,
                            '📜 Game Rules & Safety',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.childSafety.isNotEmpty ? profile.childSafety : 'Game rules and safety information.'),
                          ),
                        ),
                        _MenuTile(
                          icon: Icons.privacy_tip_rounded,
                          title: 'Privacy Policy',
                          subtitle: 'How we protect your data',
                          onTap: () => _showInfoDialog(
                            context,
                            '🔒 Privacy Policy',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.privacyPolicy.isNotEmpty ? profile.privacyPolicy : 'Privacy policy information.'),
                          ),
                        ),
                        _MenuTile(
                          icon: Icons.description_rounded,
                          title: 'Terms & Conditions',
                          subtitle: 'Rules and guidelines for playing',
                          onTap: () => _showInfoDialog(
                            context,
                            '📄 Terms & Conditions',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.termsConditions.isNotEmpty ? profile.termsConditions : 'Terms and conditions information.'),
                          ),
                        ),
                        _MenuTile(
                          icon: Icons.monetization_on_rounded,
                          title: 'Virtual Coins Policy',
                          subtitle: 'Rules regarding in-game virtual coins',
                          onTap: () => _showInfoDialog(
                            context,
                            '🪙 Virtual Coins Policy',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.virtualCoinPolicy.isNotEmpty ? profile.virtualCoinPolicy : 'Virtual coins policy information.'),
                          ),
                        ),
                        _MenuTile(
                          icon: Icons.delete_outline_rounded,
                          title: 'Account Deletion Policy',
                          subtitle: 'How to delete your account',
                          onTap: () => _showInfoDialog(
                            context,
                            '🗑️ Account Deletion Policy',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.accountDeletionPolicy.isNotEmpty ? profile.accountDeletionPolicy : 'Account deletion information.'),
                          ),
                        ),
                        _MenuTile(
                          icon: Icons.info_outline_rounded,
                          title: 'Disclaimer',
                          subtitle: 'General application disclaimer',
                          onTap: () => _showInfoDialog(
                            context,
                            'ℹ️ Disclaimer',
                            profile.settingsLoading
                                ? 'Loading...'
                                : (profile.disclaimer.isNotEmpty ? profile.disclaimer : 'Disclaimer information.'),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ── Logout Button ──
                        _DangerButton(
                          label: 'Logout',
                          icon: Icons.logout_rounded,
                          onTap: () => _confirmLogout(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text) => ConstText(
    text: text,
    color: Colors.white.withOpacity(0.4),
    fontSize: 11,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.8,
  );

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        title: ConstText(
          text: title,
          color: const Color(0xFFFFD700),
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: ConstText(
              text: content,
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const ConstText(
              text: 'Close',
              color: Color(0xFFFFD700),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.red.withOpacity(0.3)),
        ),
        title: const ConstText(
          text: '👋 Logout?',
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
        content: const ConstText(
          text: 'Are you sure you want to logout?',
          color: Colors.white60,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const ConstText(
                text: 'Cancel', color: Colors.white54),
          ),
          TextButton(
            onPressed: () async {
              await context.read<UserProvider>().logout();
              context.read<AuthProvider>().reset();
              context.read<ProfileProvider>().clear();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => PremiumLudoLogin()),
                    (_) => false,
              );
            },
            child: const ConstText(
              text: 'Logout',
              color: Colors.redAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dedicated Edit Profile Screen ──
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _nameCtrl = TextEditingController(text: profile.userName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        title: const ConstText(
          text: '✏️ EDIT PROFILE',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (ctx, profile, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Avatar Preview ──
                Center(
                  child: Stack(
                    children: [
                      _AvatarWidget(
                        url: profile.selectedAvatar != null
                            ? profile.avatarUrl(profile.selectedAvatar?.avatar)
                            : profile.currentAvatarUrl,
                        size: 110,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFFD700),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.black, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Username Field ──
                ConstText(
                  text: 'DISPLAY NAME',
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: 'Enter your name',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    prefixIcon: const Icon(Icons.person_outline_rounded,
                        color: Color(0xFFFFD700)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                      const BorderSide(color: Color(0xFFFFD700), width: 1.5),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // ── Choose Avatar Picker ──
                ConstText(
                  text: 'CHOOSE AVATAR',
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
                const SizedBox(height: 12),
                _AvatarPicker(profile: profile),

                const SizedBox(height: 40),

                // ── Save Button ──
                _GoldButton(
                  label: (profile.selectedAvatar != null &&
                          !profile.selectedAvatar!.isAlreadyPurchased &&
                          (num.tryParse(profile.selectedAvatar!.price?.toString() ?? '0') ?? 0) > 0)
                      ? 'Unlock for ${profile.selectedAvatar!.price} 🪙'
                      : 'Save Changes',
                  isLoading: profile.editLoading,
                  onTap: () async {
                    final newName = _nameCtrl.text.trim();
                    final ok = await profile.updateProfile(username: newName);
                    if (!context.mounted) return;
                    if (ok) {
                      AppToast.showSuccess(context, 'Profile updated successfully!');
                      Navigator.pop(context);
                    } else {
                      final errorMsg = (profile.updateErrorMessage != null &&
                              profile.updateErrorMessage!.trim().isNotEmpty &&
                              profile.updateErrorMessage != 'Success')
                          ? profile.updateErrorMessage!
                          : 'Failed to update';
                      AppToast.showError(context, errorMsg);
                      profile.resetToCurrentAvatar(); // Local se hi wapas original set karo API hit kiye bina
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Avatar Widget ──
class _AvatarWidget extends StatelessWidget {
  final String url;
  final double size;
  const _AvatarWidget({required this.url, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFD700), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withOpacity(0.3),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: url.isNotEmpty
            ? CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
              color: Colors.white.withOpacity(0.06),
              child: const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFFFD700)))),
          errorWidget: (_, __, ___) => _placeholder(size),
        )
            : _placeholder(size),
      ),
    );
  }

  Widget _placeholder(double sz) => Container(
    color: Colors.white.withOpacity(0.06),
    child: Icon(Icons.person_rounded,
        color: Colors.white38, size: sz * 0.5),
  );
}

// ── Stats Grid ──
class _StatsGrid extends StatelessWidget {
  final ProfileProvider profile;
  const _StatsGrid({required this.profile});

  @override
  Widget build(BuildContext context) {
    final stats = [
      ('🎮', '${profile.gamesPlayed}', 'Played'),
      ('🏆', '${profile.gamesWon}', 'Won'),
      ('💔', '${profile.gamesLost}', 'Lost'),
      ('📊', profile.winRate, 'Win Rate'),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      padding: EdgeInsets.zero,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: stats
          .map((s) => _StatCard(emoji: s.$1, value: s.$2, label: s.$3))
          .toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji, value, label;
  const _StatCard(
      {required this.emoji, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ConstText(
                text: value,
                color: const Color(0xFFFFD700),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
              ConstText(
                text: label,
                color: Colors.white.withOpacity(0.45),
                fontSize: 11,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Avatar Picker ──
class _AvatarPicker extends StatelessWidget {
  final ProfileProvider profile;
  const _AvatarPicker({required this.profile});

  @override
  Widget build(BuildContext context) {
    if (profile.apiAvatars.isEmpty) return const SizedBox();
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: profile.apiAvatars.length,
        padding: EdgeInsets.zero,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final av = profile.apiAvatars[i];
          final isSelected = profile.selectedAvatar?.id == av.id;
          final imgUrl = profile.avatarUrl(av.avatar);
          final bool isPurchased = av.isAlreadyPurchased;
          final num price = num.tryParse(av.price?.toString() ?? '0') ?? 0;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              profile.selectAvatarLocally(av);
            },
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFFD700)
                          : Colors.white.withOpacity(0.15),
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                      BoxShadow(
                        color:
                        const Color(0xFFFFD700).withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 1,
                      )
                    ]
                        : [],
                  ),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: imgUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: Colors.white.withOpacity(0.06)),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.white.withOpacity(0.06),
                        child: const Icon(Icons.person,
                            color: Colors.white38, size: 20),
                      ),
                    ),
                  ),
                ),
                if (!isPurchased && price > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: ConstText(
                      text: '$price🪙',
                      fontSize: 9,
                      color: const Color(0xFFFFD700),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Gold Button ──
class _GoldButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onTap;
  const _GoldButton(
      {required this.label,
        required this.isLoading,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  color: Colors.black, strokeWidth: 2.5))
              : ConstText(
            text: label,
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

// ── Danger Button ──
class _DangerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _DangerButton(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.redAccent, size: 18),
            const SizedBox(width: 8),
            ConstText(
              text: label,
              color: Colors.redAccent,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Menu Tile ──
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFFFFD700), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstText(text: title, color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                  const SizedBox(height: 2),
                  ConstText(text: subtitle, color: Colors.white54, fontSize: 11),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14),
          ],
        ),
      ),
    );
  }
}
