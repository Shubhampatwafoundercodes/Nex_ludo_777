import 'dart:ui';

import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:ludo_game/generated/assets.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart'
    show OfflineGameProvider;

import 'package:ludo_game/ludo_game/offline/provider/set_up_provider.dart';
import 'package:ludo_game/ludo_game/offline/ui/ludo_offline_screen.dart';

import 'package:ludo_game/ludo_game/offline/ui/widget/setup_offline_player_select_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/service/bot_ai_service/bot_ai.dart';
import 'package:ludo_game/ludo_game/ui/common/animation/animation_ludo_home_screen_common.dart';
import 'package:ludo_game/ludo_game/ui/common/app_common_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/ui/common/common_action_btn.dart';
import 'package:ludo_game/ludo_game/ui/widget/exit_app_bottom_sheet.dart';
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
      label: 'Play Online',
      imagePath: 'assets/uiImage/four.png',
      accentColor: const Color(0xFF2255DD),
    ),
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
            width: size.width * 0.4,
            height: size.height*0.16,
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





class PlayWithComputerSheet extends StatefulWidget {
  const PlayWithComputerSheet({super.key});

  @override
  State<PlayWithComputerSheet> createState() => _PlayWithComputerSheetState();
}

class _PlayWithComputerSheetState extends State<PlayWithComputerSheet> {
  BotDifficulty? _difficulty;
  int? _playerCount; // 2 or 4

  // ── Build players based on selection ──
  List<Player> _buildPlayers() {
    final d = _difficulty!;
    if (_playerCount == 2) {
      return [
        Player.create(
          id: 'p1',
          name: 'You',
          color: PlayerColor.blue,
          type: PlayerType.human,
          isLocalPlayer: true,
        ),
        Player.create(
          id: 'p2',
          name: 'Computer',
          color: PlayerColor.green,
          type: PlayerType.bot,
          isLocalPlayer: false,
          botDifficulty: d,
        ),
      ];
    }
    // 4P
    return [
      Player.create(
        id: 'p1',
        name: 'You',
        color: PlayerColor.blue,
        type: PlayerType.human,
        isLocalPlayer: true,
      ),
      Player.create(
        id: 'p2',
        name: 'Computer 1',
        color: PlayerColor.green,
        type: PlayerType.bot,
        isLocalPlayer: false,
        botDifficulty: d,
      ),
      Player.create(
        id: 'p3',
        name: 'Computer 2',
        color: PlayerColor.yellow,
        type: PlayerType.bot,
        isLocalPlayer: false,
        botDifficulty: d,
      ),
      Player.create(
        id: 'p4',
        name: 'Computer 3',
        color: PlayerColor.red,
        type: PlayerType.bot,
        isLocalPlayer: false,
        botDifficulty: d,
      ),
    ];
  }

  void _startGame(BuildContext context) {
    if (_difficulty == null || _playerCount == null) return;
    final players = _buildPlayers();
    Navigator.pop(context);
    context.read<OfflineGameProvider>().startGame(players);
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const LudoOfflineScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canStart = _difficulty != null && _playerCount != null;

    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Title ──
          const Center(
            child: ConstText(
              text: '🤖  Play with Computer',
              color: Color(0xFFFFD700),
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 16),

          // ── Step 1: Difficulty ──
          _StepLabel(number: '1', text: 'Choose Difficulty', done: _difficulty != null),
          const SizedBox(height: 10),
          _DifficultyRow(
            selected: _difficulty,
            onSelect: (d) => setState(() => _difficulty = d),
          ),

          const SizedBox(height: 16),

          // ── Step 2: Player Count (visible always, disabled until step1 done) ──
          _StepLabel(number: '2', text: 'Choose Players', done: _playerCount != null),
          const SizedBox(height: 10),
          AnimatedOpacity(
            opacity: _difficulty != null ? 1.0 : 0.35,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: _difficulty == null,
              child: _PlayerCountRow(
                selected: _playerCount,
                onSelect: (c) => setState(() => _playerCount = c),
              ),
            ),
          ),

          // ── Preview (after both selected) ──
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            child: canStart
                ? Padding(
              padding: const EdgeInsets.only(top: 18),
              child: _PlayerPreview(players: _buildPlayers()),
            )
                : const SizedBox.shrink(),
          ),

          const SizedBox(height: 18),

          // ── Start button ──
          GameActionButton(
            text: 'START GAME',
            enabled: canStart,
            onTap: canStart ? () => _startGame(context) : null,
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
        ],
      ),
    );
  }
}

// ================================================================
// Difficulty Row
// ================================================================
class _DifficultyRow extends StatelessWidget {
  final BotDifficulty? selected;
  final ValueChanged<BotDifficulty> onSelect;

  const _DifficultyRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const configs = [
      (BotDifficulty.easy,   '😊', 'Easy',   Color(0xFF4CAF50)),
      (BotDifficulty.medium, '🎯', 'Medium', Color(0xFFFFB300)),
      (BotDifficulty.hard,   '🔥', 'Hard',   Color(0xFFEF5350)),
    ];

    return Row(
      children: configs.map((cfg) {
        final (diff, emoji, label, color) = cfg;
        final isSelected = selected == diff;

        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(diff),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(vertical: 07),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isSelected
                    ? color.withOpacity(0.18)
                    : Colors.white.withOpacity(0.06),
                border: Border.all(
                  color: isSelected ? color : Colors.white.withOpacity(0.12),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: color.withOpacity(0.30), blurRadius: 12)]
                    : [],
              ),
              child: Column(
                children: [
                  ConstText(text: emoji,fontSize: 22),
                  const SizedBox(height: 4),
                  ConstText(text:
                    label,
                      color: isSelected ? color : Colors.white54,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ================================================================
// Player Count Row: 2P / 4P
// ================================================================
class _PlayerCountRow extends StatelessWidget {
  final int? selected;
  final ValueChanged<int> onSelect;

  const _PlayerCountRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CountCard(
          count: 2,
          subtitle: 'You  vs  1 Bot',
          isSelected: selected == 2,
          onTap: () => onSelect(2),
        ),
        const SizedBox(width: 12),
        _CountCard(
          count: 4,
          subtitle: 'You  vs  3 Bots',
          isSelected: selected == 4,
          onTap: () => onSelect(4),
        ),
      ],
    );
  }
}

class _CountCard extends StatelessWidget {
  final int count;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _CountCard({
    required this.count,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: isSelected
                ? const LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
            )
                : null,
            color: isSelected ? null : Colors.white.withOpacity(0.06),
            border: Border.all(
              color: isSelected ? Colors.transparent : Colors.white.withOpacity(0.12),
              width: 1,
            ),
            boxShadow: isSelected
                ? [BoxShadow(
              color: const Color(0xFFFFD700).withOpacity(0.35),
              blurRadius: 14,
            )]
                : [],
          ),
          child: Column(
            children: [
              ConstText(text:
                '${count}P',
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
              ),
              const SizedBox(height: 4),
              ConstText(text:
                subtitle,
                  color: isSelected ? Colors.black54 : Colors.white38,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// ================================================================
// Player Preview — players ka list
// ================================================================
class _PlayerPreview extends StatelessWidget {
  final List<Player> players;
  const _PlayerPreview({required this.players});

  String _pawnImg(PlayerColor c) {
    switch (c) {
      case PlayerColor.red:    return Assets.pawnsPawnRed;
      case PlayerColor.green:  return Assets.pawnsPawnGreen;
      case PlayerColor.blue:   return Assets.pawnsPawnBlue;
      case PlayerColor.yellow: return Assets.pawnsPawnYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        children: players.map((p) {
          final accent = GameHelper.uiColorFromPlayerColor(p.color);
          final isBot = p.type == PlayerType.bot;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Pawn
                Container(
                  width: 34,
                  height: 34,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withOpacity(0.15),
                    border: Border.all(color: accent.withOpacity(0.5), width: 1.5),
                  ),
                  child: Image.asset(_pawnImg(p.color), fit: BoxFit.contain),
                ),
                const SizedBox(width: 10),
                // Name
                Expanded(
                  child: ConstText(text:
                    p.name,
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                  ),
                ),
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isBot
                        ? Colors.orange.withOpacity(0.12)
                        : Colors.blue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isBot
                          ? Colors.orange.withOpacity(0.4)
                          : Colors.blueAccent.withOpacity(0.5),
                    ),
                  ),
                  child: ConstText(text:
                    isBot ? '🤖 Bot' : '👤 You',
                      color: isBot ? Colors.orangeAccent : Colors.lightBlueAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ================================================================
// Step label widget
// ================================================================
class _StepLabel extends StatelessWidget {
  final String number;
  final String text;
  final bool done;

  const _StepLabel({
    required this.number,
    required this.text,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? const Color(0xFFFFD700) : Colors.white24,
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.black)
                : ConstText(text:
              number,
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
          ),
        ),
        const SizedBox(width: 8),
        ConstText(text:
          text,
            color: done ? Colors.white : Colors.white60,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
      ],
    );
  }
}