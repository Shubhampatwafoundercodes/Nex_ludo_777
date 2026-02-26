import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';

import 'package:ludo_game/ludo_game/offline/provider/game_provider.dart';
import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_board_design/ludo_board.dart';
import 'package:ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

// class LudoSetupScreen extends StatelessWidget {
//   const LudoSetupScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final setup = context.watch<SetupProvider>();
//
//     return Scaffold(
//       body: Container(
//         height: double.infinity,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           image: DecorationImage(image: AssetImage(Assets.uiImageLudobg),fit: BoxFit.fill)
//         ),
//         child: Center(
//           child: Column(
//             // mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Image.asset('assets/uiImage/ludo_logo.png',width: double.infinity,),
//
//               _playerCountButtons(context),
//               if (setup.playerCount == 2) _twoPlayerUI(context),
//               if (setup.playerCount == 3) _threePlayerUI(context),
//               if (setup.playerCount == 4) _startButton(context),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _playerCountButtons(BuildContext context) {
//     final setup = context.read<SetupProvider>();
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [2, 3, 4].map((c) {
//         return Padding(
//           padding: const EdgeInsets.all(8),
//           child: ElevatedButton(
//             onPressed: () => setup.selectPlayerCount(c),
//             child: Text('$c Players'),
//           ),
//         );
//       }).toList(),
//     );
//   }
//
//   Widget _twoPlayerUI(BuildContext context) {
//     final setup = context.watch<SetupProvider>();
//     return Column(
//       children: [
//         const Text('SELECT SIDE'),
//         ElevatedButton(
//           onPressed: () =>
//               setup.selectTwoPlayerPair(PlayerColor.red),
//           child: const Text('RED vs YELLOW'),
//         ),
//         ElevatedButton(
//           onPressed: () =>
//               setup.selectTwoPlayerPair(PlayerColor.green),
//           child: const Text('GREEN vs BLUE'),
//         ),
//         if (setup.selectedPairPrimary != null)
//           _startButton(context),
//       ],
//     );
//   }
//
//   Widget _threePlayerUI(BuildContext context) {
//     final setup = context.watch<SetupProvider>();
//     return Column(
//       children: List.generate(3, (i) {
//         return DropdownButton<PlayerColor>(
//           value: setup.threePlayerColors[i],
//           items: PlayerColor.values
//               .map(
//                 (c) => DropdownMenuItem(
//               value: c,
//               child: Text(GameHelper.colorName(c)),
//             ),
//           )
//               .toList(),
//           onChanged: (v) =>
//               setup.selectThreePlayerColor(i, v!),
//         );
//       })
//         ..add(_startButton(context)),
//     );
//   }
//
//   Widget _startButton(BuildContext context) {
//     return ElevatedButton(
//       onPressed: () {
//         final setup = context.read<SetupProvider>();
//         final colors = setup.finalColors;
//
//         final players = colors.asMap().entries.map((e) {
//           return Player.create(
//             id: 'p${e.key + 1}',
//             name: 'Player ${e.key + 1}',
//             color: e.value,
//             isLocalPlayer: e.key == 0,
//           );
//         }).toList();
//
//         context.read<OfflineGameProvider>().startGame(players);
//
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => const LudoScreen(),
//           ),
//         );
//       },
//       child: const Text('START GAME'),
//     );
//   }
// }

class LudoHomeScreen extends StatefulWidget {
  const LudoHomeScreen({super.key});

  @override
  State<LudoHomeScreen> createState() => _LudoHomeScreenState();
}

class _LudoHomeScreenState extends State<LudoHomeScreen> with TickerProviderStateMixin {
  late final List<AnimationController> _floatControllers;
  late final List<Animation<double>> _floatAnims;

  // Crown shimmer
  late final AnimationController _shimmerCtrl;
  late final Animation<double> _shimmerAnim;

  // Ticker scroll
  late final AnimationController _tickerCtrl;
  late final Animation<double> _tickerAnim;

  // Dice spin
  late final AnimationController _diceCtrl;
  late final Animation<double> _diceAnim;

  final List<_CardData> _cards = [
    _CardData(
      label: 'Play Online',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFF2255DD),
    ),
    _CardData(
      label: 'Play Offline',
      imagePath: 'assets/uiImage/one.png',
      accentColor: const Color(0xFFE8A020),
    ),
  ];

  // Fake stats
  final List<_StatItem> _stats = [
    _StatItem(icon: '🎮', label: 'Games', value: '12,483'),
    _StatItem(icon: '👥', label: 'Players', value: '4,291'),
    _StatItem(icon: '🏆', label: 'Winners', value: '3,102'),
    _StatItem(icon: '🎲', label: 'Dice Rolls', value: '98,441'),
  ];

  // Ticker messages
  final List<String> _tickers = [
    '🏆  Rahul won 5 games in a row!',
    '🎲  Priya rolled 6 six times!',
    '⚡  New record: game in 4 mins',
    '🔥  200 games played today!',
    '👑  Amit reached King rank!',
  ];
  int _tickerIndex = 0;

  @override
  void initState() {
    super.initState();

    // Float animations
    _floatControllers = List.generate(_cards.length, (i) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 2200 + i * 300),
      )..repeat(reverse: true);
    });
    _floatAnims = _floatControllers
        .map((c) => Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: c, curve: Curves.easeInOut),
    ))
        .toList();

    // Shimmer
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _shimmerAnim = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );

    // Ticker
    _tickerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000), // har message 3 sec
    );

    _tickerCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // ✅ Next index set karo
        setState(() {
          _tickerIndex = (_tickerIndex + 1) % _tickers.length;
        });
        // ✅ Reset aur aage chalao
        _tickerCtrl.forward(from: 0);
      }
    });

    // ✅ Start karo
    _tickerCtrl.forward();

    // Dice spin
    _diceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
    _diceAnim = Tween<double>(begin: 0, end: 2 * 3.14159).animate(
      CurvedAnimation(parent: _diceCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    for (final c in _floatControllers) c.dispose();
    _shimmerCtrl.dispose();
    _tickerCtrl.dispose();
    _diceCtrl.dispose();
    super.dispose();
  }

  void _onCardTap(BuildContext context, int index) {
    if (index == 1) {
      // Offline
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<SetupProvider>(),
          child: const _SetupBottomSheet(gameMode: GameMode.offline),
        ),
      );
    }
    // index 0 = online → future
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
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
              // ── HEADER: Crown + LUDO KING title ──
              _buildHeader(size),

              // ── STATS ROW ──
              _buildStatsRow(size),

              const SizedBox(height: 8),

              // ── MODE CARDS ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      // Label above cards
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
                            Text(
                              'CHOOSE YOUR MODE',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          physics: const NeverScrollableScrollPhysics(),
                          children: List.generate(_cards.length, (i) {
                            return AnimatedBuilder(
                              animation: _floatAnims[i],
                              builder: (context, child) => Transform.translate(
                                offset: Offset(0, _floatAnims[i].value),
                                child: child,
                              ),
                              child: _ModeCard(
                                data: _cards[i],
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

              const SizedBox(height: 8),

              // ── BOTTOM BAR: Version + decorative ──
              _buildBottomBar(),

              const SizedBox(height: 12),
            ],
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
            width: size.width * 0.45,
            height: size.height*0.18,
            fit: BoxFit.fill,
          ),
          AnimatedBuilder(
            animation: _shimmerAnim,
            builder: (context, child) {
              return ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: const [
                      Color(0xFFFFD700),
                      Color(0xFFFFFFFF),
                      Color(0xFFFFD700),
                    ],
                    stops: [
                      (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                      _shimmerAnim.value.clamp(0.0, 1.0),
                      (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                    ],
                  ).createShader(bounds);
                },
                child: ConstText(text:
                  'LUDO KING',
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 5,
                ),
              );
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dot(4, const Color(0xFFFFD700).withAlpha(80)),
              const SizedBox(width: 4),
              _dot(6, const Color(0xFFFFD700)),
              const SizedBox(width: 4),
              // Spinning dice icon
              AnimatedBuilder(
                animation: _diceAnim,
                builder: (_, __) => Transform.rotate(
                  angle: _diceAnim.value,
                  child: const ConstText(text: '🎲', fontSize: 30),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
          children: _stats.map((s) => _StatWidget(stat: s)).toList(),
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
            child: const Text(
              'LIVE',
              style: TextStyle(
                color: Colors.black,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // ✅ AnimatedSwitcher — _tickerIndex change hone pe switch hoga
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.4),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              ),
              child: Text(
                _tickers[_tickerIndex],
                key: ValueKey<int>(_tickerIndex),
                style: TextStyle(
                  color: Colors.white.withAlpha(200),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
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
              color: Colors.white.withAlpha(50),
              fontSize: 11,
          ),
          Row(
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
          ConstText(text:
            'Made with ❤️',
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

// ────────────────────────────────────────────
// STAT WIDGET
// ────────────────────────────────────────────
class _StatItem {
  final String icon;
  final String label;
  final String value;
  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _StatWidget extends StatelessWidget {
  final _StatItem stat;
  const _StatWidget({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstText(text:stat.icon, fontSize: 18),
        const SizedBox(height: 2),
        ConstText(text:
          stat.value,
            color: Color(0xFFFFD700),
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
        ),
        ConstText(text:
          stat.label,
            color: Colors.white.withAlpha(90),
            fontSize: 10,
            fontWeight: FontWeight.w500,
        ),
      ],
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

class _ModeCard extends StatefulWidget {
  final _CardData data;
  final VoidCallback onTap;
  const _ModeCard({required this.data, required this.onTap});

  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _glowAnim;

  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );
    _glowAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pressCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.data.accentColor;

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _pressCtrl.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _pressCtrl.reverse();
      },
      child: AnimatedBuilder(
        animation: _pressCtrl,
        builder: (_, __) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                // ✅ Layered shadow — depth feel
                boxShadow: [
                  // Far shadow (dark)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.45),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: const Offset(0, 10),
                  ),
                  // Color glow — brighter on press
                  BoxShadow(
                    color: accent.withOpacity(
                      0.35 + _glowAnim.value * 0.25,
                    ),
                    blurRadius: 24 + _glowAnim.value * 10,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // ── Background image — contain so it never crops ──
                    Container(
                      decoration: BoxDecoration(
                        // Subtle gradient bg behind image
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withOpacity(0.25),
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),

                    // Image — centered, contained, no crop
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      bottom: 28, // leave space for label
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                        child: Image.asset(
                          widget.data.imagePath,
                          fit: BoxFit.contain, // ✅ no crop
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.games_rounded,
                            color: accent,
                            size: 48,
                          ),
                        ),
                      ),
                    ),

                    // ── Top highlight line ──
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 1.5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.white.withOpacity(0.4),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ── Bottom label area — frosted glass ──
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 9,
                              horizontal: 10,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withAlpha(50),
                              border: Border(
                                top: BorderSide(
                                  color: Colors.white.withAlpha(30),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Accent dot
                                Container(
                                  width: 6,
                                  height: 6,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent,
                                    boxShadow: [
                                      BoxShadow(
                                        color: accent.withOpacity(0.8),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  widget.data.label.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ── Press overlay ──
                    if (_isPressed)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SetupBottomSheet extends StatefulWidget {
  final GameMode gameMode;

  const _SetupBottomSheet({this.gameMode = GameMode.offline});

  @override
  State<_SetupBottomSheet> createState() => _SetupBottomSheetState();
}

class _SetupBottomSheetState extends State<_SetupBottomSheet> with SingleTickerProviderStateMixin {
  // int _playerCount = 2;

  // 2P: which pair selected — 'ry' = red+yellow, 'gb' = green+blue
  // String? _twoPairSelected; // 'ry' or 'gb'

  // // 3P: selected colors for each slot
  // final List<PlayerColor> _threeColors = [
  //   PlayerColor.red,
  //   PlayerColor.green,
  //   PlayerColor.blue,
  // ];

  // Player names
  final List<TextEditingController> _nameControllers = List.generate(
    4, (i) => TextEditingController(text: 'Player ${i + 1}'),
  );

  late final AnimationController _slideCtrl;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    for (final c in _nameControllers) {
      c.dispose();
    }
    super.dispose();
  }

  // List<PlayerColor> get _finalColors {
  //   switch (_playerCount) {
  //     case 2:
  //       if (_twoPairSelected == 'ry') {
  //         return [PlayerColor.red, PlayerColor.yellow];
  //       } else if (_twoPairSelected == 'gb') {
  //         return [PlayerColor.green, PlayerColor.blue];
  //       }
  //       return [];
  //     case 3:
  //       return _threeColors;
  //     case 4:
  //       return [
  //         PlayerColor.blue,
  //         PlayerColor.red,
  //         PlayerColor.green,
  //         PlayerColor.yellow,
  //       ];
  //     default:
  //       return [];
  //   }
  // }

  bool _canStart(SetupProvider setup) {
    if (setup.playerCount == 2) return setup.selectedPairPrimary != null;
    if (setup.playerCount == 3) return setup.threePlayerColors.toSet().length == 3;
    return true;
  }
  void _startGame(BuildContext context, SetupProvider setup) {
    if (!_canStart(setup)) return;

    final colors = setup.finalColors;

    final players = colors.asMap().entries.map((e) {
      return Player.create(
        id: 'p${e.key + 1}',
        name: _nameControllers[e.key].text.trim().isEmpty
            ? 'Player ${e.key + 1}'
            : _nameControllers[e.key].text.trim(),
        color: e.value,
        isLocalPlayer: widget.gameMode == GameMode.offline
            ? e.key == 0         // offline: sirf first player local
            : true,              // online: sab local (online me alag handle hoga)
      );
    }).toList();

    Navigator.pop(context);

    if (widget.gameMode == GameMode.offline) {
      context.read<OfflineGameProvider>().startGame(players);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LudoScreen()),
      );
    } else {
      // 🌐 Online mode — aage implement hoga
      // context.read<OnlineGameProvider>().createRoom(players);
      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnlineLobbyScreen()));
      debugPrint('🌐 Online mode — room creation here');
    }
  }


  String _pawnImage(PlayerColor c) {
    switch (c) {
      case PlayerColor.red:    return Assets.pawnsPawnRed;
      case PlayerColor.green:  return Assets.pawnsPawnGreen;
      case PlayerColor.blue:   return Assets.pawnsPawnBlue;
      case PlayerColor.yellow: return Assets.pawnsPawnYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final setup = context.watch<SetupProvider>();

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    return SlideTransition(
      position: _slideAnim,
      child: AnimatedPadding(
        padding: EdgeInsets.only(bottom: keyboardHeight),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,

        child: Container(
          // height: MediaQuery.of(context).size.height * 0.78,
          constraints: BoxConstraints(
            maxHeight: screenHeight * 0.7,
          ),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A3A7A),
                Color(0xFF0D1E4A),
              ],
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 12),

              ConstText(text:
                widget.gameMode == GameMode.offline
                    ? 'PLAY OFFLINE'
                    : 'PLAY ONLINE',
                  color: Color(0xFFFFD700),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
              ),

              const SizedBox(height: 16),

              // Player Count Tabs: 2P, 3P, 4P
              _buildPlayerCountTabs(setup),

              const SizedBox(height: 20),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: _buildContent(setup),
                ),
              ),
              const SizedBox(height: 20),

              Align(
                  alignment: AlignmentGeometry.bottomCenter,
                  child: _buildStartButton(context,setup)),

              SizedBox(
                height: keyboardHeight > 0
                    ? 8
                    : MediaQuery.of(context).padding.bottom + 12,
              ),            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerCountTabs(SetupProvider setup) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [2, 3, 4].map((count) {
        final isSelected = setup.playerCount == count;
        return GestureDetector(
          onTap: () => setup.selectPlayerCount(count),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: isSelected
                  ? const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
              )
                  : null,
              color: isSelected ? null : Colors.white.withOpacity(0.1),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : Colors.white.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: isSelected
                  ? [
                BoxShadow(
                  color: const Color(0xFFFFD700).withOpacity(0.4),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              ]
                  : [],
            ),
            child: ConstText(text:
              '${count}P',
                color: isSelected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildContent(SetupProvider setup) {
    switch (setup.playerCount) {
      case 2: return _build2PContent(setup);
      case 3: return _build3PContent(setup);
      case 4: return _build4PContent(setup);
      default: return const SizedBox();
    }
  }

  // ── 2P: Pick pair ──
  Widget _build2PContent(SetupProvider setup) {
    return Column(
      children: [
        const ConstText(text:
          'Choose Your Side',
       color: Colors.white70, fontSize: 14, letterSpacing: 1,
        ),
        const SizedBox(height: 16),
        ...GameHelper.twoPlayerPairs.map((pair) {
          final primary = pair[0];
          final secondary = pair[1];
          final isSelected = setup.selectedPairPrimary == primary;
          final label = '${GameHelper.colorName(primary)}  vs  ${GameHelper.colorName(secondary)}';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _PairCard(
              colors: pair,
              label: label,
              isSelected: isSelected,
              pawnImageBuilder: _pawnImage,
              // ✅ GameHelper.uiColorFromPlayerColor
              colorValueBuilder: GameHelper.uiColorFromPlayerColor,
              onTap: () => setup.selectTwoPlayerPair(primary),
            ),
          );
        }),

        if (setup.selectedPairPrimary != null) ...[
          const Divider(color: Colors.white24),
          const SizedBox(height: 8),
          const ConstText(text:

            'Player Names',
           color: Colors.white60, fontSize: 13
          ),
          const SizedBox(height: 8),
          ...setup.finalColors.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _NameField(
              controller: _nameControllers[e.key],
              index: e.key,
              pawnImage: _pawnImage(e.value),
              accentColor: GameHelper.uiColorFromPlayerColor(e.value),
            ),
          )),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
  // ─────────────── 3P ───────────────
  Widget _build3PContent(SetupProvider setup) {
    return Column(
      children: [
        const ConstText(text:
          'Choose 3 Colors',
         color: Colors.white70, fontSize: 14        ),
        const SizedBox(height: 16),

        ...List.generate(3, (slot) {
          final selectedColor = setup.threePlayerColors[slot];

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                ...PlayerColor.values.map((color) {
                  final isSelected = selectedColor == color;
                  final usedInOther = setup.threePlayerColors
                      .asMap()
                      .entries
                      .any((e) => e.key != slot && e.value == color);
                  final accent = GameHelper.uiColorFromPlayerColor(color);

                  return GestureDetector(
                    onTap: usedInOther
                        ? null
                        : () => setup.selectThreePlayerColor(slot, color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 46,
                      height: 46,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? accent
                              : Colors.white.withOpacity(0.15),
                          width: isSelected ? 3 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(
                          color: accent.withOpacity(0.6),
                          blurRadius: 10,
                          spreadRadius: 1,
                        )]
                            : [],
                        color: Colors.black26,
                      ),
                      child: Opacity(
                        opacity: usedInOther ? 0.2 : 1.0,
                        child: ClipOval(
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Image.asset(
                              _pawnImage(color),
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(width: 8),

                // Name field
                Expanded(
                  child: TextField(
                    controller: _nameControllers[slot],
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10,
                      ),
                      hintText: 'P${slot + 1} Name',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 13,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: GameHelper.uiColorFromPlayerColor(selectedColor)
                              .withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: GameHelper.uiColorFromPlayerColor(selectedColor),
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset(
                          _pawnImage(selectedColor),
                          width: 20,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.circle,
                            color: GameHelper.uiColorFromPlayerColor(selectedColor),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 8),
      ],
    );
  }

  // ─────────────── 4P ───────────────
  Widget _build4PContent(SetupProvider setup) {
    // ✅ finalColors from SetupProvider (4P = all 4 colors)
    final colors = setup.finalColors;

    return Column(
      children: [
        const Text(
          'All 4 Players',
          style: TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 16),
        ...colors.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _NameField(
            controller: _nameControllers[e.key],
            index: e.key,
            pawnImage: _pawnImage(e.value),
            accentColor: GameHelper.uiColorFromPlayerColor(e.value),
          ),
        )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildStartButton(BuildContext context, SetupProvider setup) {
    final canStart = _canStart(setup);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: GestureDetector(
        onTap: canStart ? () => _startGame(context, setup) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: canStart
                ? const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF6B00)],
            )
                : null,
            color: canStart ? null : Colors.white.withOpacity(0.1),
            boxShadow: canStart
                ? [BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.4),
              blurRadius: 16,
              spreadRadius: 2,
            )]
                : [],
          ),
          child: Center(
            child: ConstText(text:
              canStart
                  ? (widget.gameMode == GameMode.offline
                  ? '🎮  PLAY NOW'
                  : '🌐  FIND MATCH')
                  : 'SELECT TO CONTINUE',
                color: canStart ? Colors.black : Colors.white38,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
            ),
            ),
            ),

        ),
      );
  }
}

// ─────────────────────────────────────────────
// PAIR CARD
// ─────────────────────────────────────────────

class _PairCard extends StatelessWidget {
  final List<PlayerColor> colors;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String Function(PlayerColor) pawnImageBuilder;
  final Color Function(PlayerColor) colorValueBuilder;

  const _PairCard({
    required this.colors,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.pawnImageBuilder,
    required this.colorValueBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: isSelected
              ? LinearGradient(colors: [
            colorValueBuilder(colors[0]).withOpacity(0.25),
            colorValueBuilder(colors[1]).withOpacity(0.25),
          ])
              : null,
          color: isSelected ? null : Colors.white.withOpacity(0.07),
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.6)
                : Colors.white.withOpacity(0.15),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(
            color: colorValueBuilder(colors[0]).withOpacity(0.3),
            blurRadius: 14,
          )]
              : [],
        ),
        child: Row(
          children: [
            // Pawn images
            ...colors.map((c) => Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colorValueBuilder(c),
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(
                  color: colorValueBuilder(c).withOpacity(0.5),
                  blurRadius: 8,
                )]
                    : [],
                color: Colors.black26,
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    pawnImageBuilder(c),
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorValueBuilder(c),
                      ),
                    ),
                  ),
                ),
              ),
            )),

            const SizedBox(width: 8),

            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),

            const Spacer(),

            AnimatedScale(
              scale: isSelected ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.elasticOut,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFFD700),
                ),
                child: const Icon(Icons.check, size: 16, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// NAME FIELD
// ─────────────────────────────────────────────


class _NameField extends StatelessWidget {
  final TextEditingController controller;
  final int index;
  final String pawnImage;
  final Color accentColor;

  const _NameField({
    required this.controller,
    required this.index,
    required this.pawnImage,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accentColor, width: 2.5),
            boxShadow: [
              BoxShadow(color: accentColor.withOpacity(0.4), blurRadius: 10)
            ],
            color: Colors.black26,
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: Image.asset(
                pawnImage,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              hintText: 'Player ${index + 1}',
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: accentColor.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: accentColor, width: 2),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
            ),
          ),
        ),
      ],
    );
  }
}
