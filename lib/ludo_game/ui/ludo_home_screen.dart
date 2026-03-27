// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/widget/play_with_computer_sheet.dart' show PlayWithComputerSheet;
import 'package:ludo_game/ludo_game/offline/ui/widget/setup_offline_player_select_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_play_friend_sheet.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/animation/animation_ludo_home_screen_common.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/exit_app_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/ui/provider/auth_provider.dart';
import 'package:ludo_game/main.dart';
import 'package:ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';


class LudoHomeScreen extends StatefulWidget {
  const LudoHomeScreen({super.key});

  @override
  State<LudoHomeScreen> createState() => _LudoHomeScreenState();
}

class _LudoHomeScreenState extends State<LudoHomeScreen> {





  final List<_CardData> _cards = [

    _CardData(
      label: 'Play Friends',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFF2255DD),
    ),

    // _CardData(
    //   label: 'Play Online',
    //   imagePath: 'assets/uiImage/four.png',
    //   accentColor: const Color(0xFF2255DD),
    // ),

    _CardData(
      label: 'Play Offline',
      imagePath: 'assets/uiImage/one.png',
      accentColor: const Color(0xFFFFB300),
    ),

    _CardData(
      label: 'Play Computer',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFFEA55FF),
    ),
  ];

  final List<Map<String, String>> _stats = [
    {'icon': '🎮', 'label': 'Games', 'value': '12,483'},
    {'icon': '👥', 'label': 'Players', 'value': '4,291'},
    {'icon': '🏆', 'label': 'Winners', 'value': '3,102'},
    {'icon': '🎲', 'label': 'Dice Rolls', 'value': '98,441'},
  ];
  final List<String> _tickers = [
    '🏆  Rahul won 5 games in a row!',
    '🎲  Priya rolled 6 six times!',
    '⚡  New record: game in 4 mins',
    '🔥  200 games played today!',
    '👑  Amit reached King rank!',
  ];

  void _onCardTap(BuildContext context, int index) {

    if (index == 0) {
      // Play Online
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<OnlineGameProvider>(),
          child:  OnlineFriendsSheet(),
        ),
      );
    }

    if (index == 1) {
      // Offline
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<SetupProvider>(),
          child: const SetupOfflinePlayerSelectBottomSheet(gameMode: GameMode.offline),
        ),
      );
    }else if(index==2){
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<SetupProvider>(),
          child: PlayWithComputerSheet(),
        ),
      );

    }

    // index 0 = online → future
  }
  void _showExitSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ExitAppBottomSheet(),
    );
  }



  void _showProfileSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<UserProvider>(),
        child:  ProfileSheet(),
      ),
    );
  }

  void _showWalletSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<UserProvider>(),
        child: const WalletSheet(),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {

        if (didPop) return;
        /// exit popup
        _showExitSheet();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/uiImage/ludobg.png'),
              fit: BoxFit.fill,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [


                _buildTopBar(),

                // ── HEADER: Crown + LUDO KING title ──
                _buildHeader(size),

                _buildStatsRow(size),

                SizedBox(height: screenHeight*0.013),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 3,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD700),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ConstText(text:
                                'CHOOSE YOUR MODE',
                                  color: Colors.white.withAlpha(160),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                              ),
                            ],
                          ),
                        ),
                         SizedBox(height: screenHeight*0.013),


                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            physics: const NeverScrollableScrollPhysics(),
                            children: List.generate(_cards.length, (i) {
                              return AnimatedFloat(
                                // animation: _floatAnims[i],
                                // builder: (context, child) => Transform.translate(
                                //   offset: Offset(0, _floatAnims[i].value),
                                //   child: child,
                                // ),
                                child: ModeCard(
                                  label:  _cards[i].label,
                                  imagePath:  _cards[i].imagePath,
                                  accentColor: _cards[i].accentColor,
                                  onTap: () => _onCardTap(context, i),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── TICKER ──
                _buildTicker(size),

                SizedBox(height: screenHeight*0.013),

                // ── BOTTOM BAR: Version + decorative ──
                _buildBottomBar(),

                SizedBox(height: screenHeight*0.013),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────
  // HEADER
  // ────────────────────────────────────────────
  Widget _buildHeader(Size size) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          // Logo image
          Image.asset(
            'assets/uiImage/ludo_logo.png',
            width: size.width * 0.28,
            height: size.height*0.1,
            fit: BoxFit.fill,
          ),
          const AnimatedShimmerText(
            text: "LUDO KING",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 5,
            ),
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
  // ────────────────────────────────────────────
  // STATS ROW
  // ────────────────────────────────────────────
  Widget _buildStatsRow(Size size) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _stats.map((stat) {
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
  // ────────────────────────────────────────────
  // TICKER
  // ────────────────────────────────────────────
  Widget _buildTicker(Size size) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(80),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFD700).withAlpha(50),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // LIVE badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(6),
            ),
            child:  ConstText(text:
              'LIVE',
                color: Colors.black,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child:AutoTicker(  messages: _tickers, style:  TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 12,
            ),)

          ),
        ],
      ),
    );
  }
  // ────────────────────────────────────────────
  // BOTTOM BAR
  // ────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ConstText(text:
            'v1.0.0',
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
          ConstText(text:
            'Made with ❤️',
              color: Colors.white.withAlpha(120),
              fontSize: 11,
          ),
        ],
      ),
    );
  }


  // ────────────────────────────────────────────
  // TOP BAR — Profile (left) + Wallet (right)
  // ────────────────────────────────────────────
  Widget _buildTopBar() {
    return Consumer<UserProvider>(
      builder: (context, user, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              // ── Profile pill ──
              GestureDetector(
                onTap: _showProfileSheet,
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
                        child: Center(
                          child: ConstText(text: user.avatarEmoji, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: user.userName.split(' ').first,
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          ConstText(
                            text: '${user.gamesWon}/${user.gamesPlayed} wins',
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
                onTap: _showWalletSheet,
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
                          child: ConstText(text: '🪙', fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstText(
                            text: '${user.coins}',          // ✅ coins, not _userCoins
                            color: const Color(0xFFFFD700),
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          ConstText(
                            text: 'coins',
                            color: Colors.white.withAlpha(140),
                            fontSize: 10,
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






// ────────────────────────────────────────────
// MODE CARD  (same as before, kept clean)
// ────────────────────────────────────────────
class _CardData {
  final String label;
  final String imagePath;
  final Color accentColor;
  const _CardData({
    required this.label,
    required this.imagePath,
    required this.accentColor,
  });
}

class ModeCard extends StatelessWidget {
  final String label;
  final String imagePath;
  final Color accentColor;
  final VoidCallback onTap;

  const ModeCard({
    super.key,
    required this.label,
    required this.imagePath,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumPressEffect(
      glowColor: accentColor,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    accentColor.withAlpha(60),
                    Colors.black.withAlpha(140),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 28,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9,horizontal: 12),
                color: accentColor.withAlpha(50),
                child: Center(
                  child: ConstText(text:
                    label.toUpperCase(),
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    maxLine: 1,
                    overflow: TextOverflow.ellipsis,

                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}






















class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key});

  static const _avatars = ['👑', '🎯', '🔥', '⚡', '🎲', '🦁', '🐯', '🦊'];

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (ctx, user, _) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  _handle(),
                  const SizedBox(height: 20),

                  // ── Avatar + Name + Phone ──────────────────
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFFD700).withOpacity(0.15),
                          border: Border.all(
                              color: const Color(0xFFFFD700).withOpacity(0.5),
                              width: 2),
                        ),
                        child: Center(
                          child: Text(user.avatarEmoji,
                              style: const TextStyle(fontSize: 32)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ConstText(
                              text: user.userName,
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                            const SizedBox(height: 4),
                            ConstText(
                              text: user.userPhone,
                              color: Colors.white.withAlpha(140),
                              fontSize: 13,
                            ),
                          ],
                        ),
                      ),
                      // ✏️ Edit name button
                      GestureDetector(
                        onTap: () => _showEditNameDialog(context, user),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.15)),
                          ),
                          child: const Icon(Icons.edit_outlined,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Stats row ─────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _statCell('🎮', '${user.gamesPlayed}', 'Played'),
                        _dividerV(),
                        _statCell('🏆', '${user.gamesWon}', 'Won'),
                        _dividerV(),
                        _statCell(
                            '💔', '${user.gamesPlayed - user.gamesWon}', 'Lost'),
                        _dividerV(),
                        _statCell(
                          '📊',
                          user.gamesPlayed > 0
                              ? '${((user.gamesWon / user.gamesPlayed) * 100).toStringAsFixed(0)}%'
                              : '0%',
                          'Win rate',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Avatar picker ─────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ConstText(
                      text: 'Choose avatar',
                      color: Colors.white.withAlpha(160),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 52,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _avatars.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final selected = _avatars[i] == user.avatarEmoji;
                        return GestureDetector(
                          onTap: () => user.updateAvatar(_avatars[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? const Color(0xFFFFD700).withOpacity(0.2)
                                  : Colors.white.withOpacity(0.06),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFFFD700)
                                    : Colors.white.withOpacity(0.12),
                                width: selected ? 2 : 1,
                              ),
                              boxShadow: selected
                                  ? [
                                BoxShadow(
                                  color: const Color(0xFFFFD700)
                                      .withOpacity(0.4),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                )
                              ]
                                  : [],
                            ),
                            child: Center(
                              child: Text(_avatars[i],
                                  style: const TextStyle(fontSize: 22)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Logout button ─────────────────────────
                  GestureDetector(
                    onTap: () => _confirmLogout(context, user),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.red.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded,
                              color: Colors.redAccent, size: 18),
                          SizedBox(width: 8),
                          ConstText(
                            text: 'Logout',
                            color: Colors.redAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Edit name dialog ──────────────────────────────────────────
  void _showEditNameDialog(BuildContext context, UserProvider user) {
    final ctrl = TextEditingController(text: user.userName);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        title: const ConstText(
          text: '✏️ Edit Name',
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              BorderSide(color: Colors.white.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              user.updateName(ctrl.text);
              Navigator.pop(context);
            },
            child: const Text('Save',
                style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  // ── Logout confirm ────────────────────────────────────────────
  void _confirmLogout(BuildContext context, UserProvider user) {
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
        content: ConstText(
          text: 'Are you sure you want to logout?',
          color: Colors.white60,
          fontSize: 13,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              user.logout();
              context.read<AuthProvider>().reset();
              // Close sheet + dialog, go to login
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (_) => false);
            },
            child: const Text('Logout',
                style: TextStyle(
                    color: Colors.redAccent, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _handle() => Container(
    width: 40,
    height: 4,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(2),
    ),
  );

  Widget _statCell(String icon, String value, String label) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(icon, style: const TextStyle(fontSize: 18)),
      const SizedBox(height: 4),
      ConstText(
        text: value,
        color: const Color(0xFFFFD700),
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
      ConstText(
        text: label,
        color: Colors.white.withAlpha(100),
        fontSize: 10,
      ),
    ],
  );

  Widget _dividerV() => Container(
      width: 1, height: 40, color: Colors.white.withOpacity(0.1));
}
// ════════════════════════════════════════════════════════════════
// WALLET SHEET
// ════════════════════════════════════════════════════════════════


class WalletSheet extends StatelessWidget {
  const WalletSheet({super.key});

  static const _packs = [
    {'emoji': '💰', 'coins': 100,  'price': '₹10',  'tag': ''},
    {'emoji': '💎', 'coins': 500,  'price': '₹45',  'tag': 'Popular'},
    {'emoji': '👑', 'coins': 1200, 'price': '₹99',  'tag': 'Best value'},
    {'emoji': '🚀', 'coins': 3000, 'price': '₹199', 'tag': ''},
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (ctx, user, _) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.85,
          expand: false,

          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  controller: scrollController, // 🔥 IMPORTANT
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      /// 🔽 Drag handle
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// 🪙 BALANCE CARD
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          key: ValueKey(user.coins),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD700).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFFFD700)
                                  .withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Text('🪙',
                                  style: TextStyle(fontSize: 36)),
                              const SizedBox(height: 8),
                              Text(
                                '${user.coins}',
                                style: const TextStyle(
                                  color: Color(0xFFFFD700),
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Your coin balance',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      /// 💰 BUY COINS LABEL
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Buy coins',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// 🎯 PACKS GRID
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.2,
                        children: _packs.map((pack) {
                          final isPopular =
                              (pack['tag'] as String).isNotEmpty;
                          final coins = pack['coins'] as int;

                          return GestureDetector(
                            onTap: user.buyingCoins
                                ? null
                                : () async {
                              HapticFeedback.lightImpact();
                              await user.buyCoins(
                                coins,
                                '${pack['emoji']} Pack purchased',
                              );

                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '✅ +$coins coins added!'),
                                    backgroundColor:
                                    const Color(0xFFFFD700),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isPopular
                                    ? const Color(0xFFFFD700)
                                    .withOpacity(0.12)
                                    : Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isPopular
                                      ? const Color(0xFFFFD700)
                                      .withOpacity(0.4)
                                      : Colors.white.withOpacity(0.1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(pack['emoji'] as String,
                                      style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$coins coins',
                                          style: const TextStyle(
                                            color: Color(0xFFFFD700),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          pack['price'] as String,
                                          style: TextStyle(
                                            color: Colors.white
                                                .withOpacity(0.7),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      if (user.buyingCoins) ...[
                        const SizedBox(height: 12),
                        const CircularProgressIndicator(),
                      ],

                      const SizedBox(height: 20),

                      /// 📜 TRANSACTIONS
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Recent transactions',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: user.transactions.length,
                        itemBuilder: (_, i) {
                          final tx = user.transactions[i];
                          final isAdd = tx.type == '+';

                          return ListTile(
                            leading: Icon(
                              isAdd
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color:
                              isAdd ? Colors.green : Colors.red,
                            ),
                            title: Text(
                              tx.desc,
                              style:
                              const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              tx.time,
                              style: const TextStyle(color: Colors.grey),
                            ),
                            trailing: Text(
                              '${tx.type}${tx.amount}',
                              style: TextStyle(
                                color:
                                isAdd ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
