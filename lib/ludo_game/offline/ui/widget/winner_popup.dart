// ═══════════════════════════════════════════════════
// WINNER OVERLAY — full screen popup with rankings
// ═══════════════════════════════════════════════════
import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:ludo_game/ludo_game/ui/ludo_set_up_screen.dart';
import 'package:ludo_game/main.dart';
import 'package:ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

class GameOfflineWinnerPopUp extends StatefulWidget {
  const GameOfflineWinnerPopUp({super.key});

  @override
  State<GameOfflineWinnerPopUp> createState() => _WinnerOverlayState();
}

class _WinnerOverlayState extends State<GameOfflineWinnerPopUp>
    with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();

    // Build full ranking list:
    // 1. Ranked players (getRankOf != null), sorted by rank
    // 2. Active remaining (shouldn't be, but fallback)
    final allPlayers = game.players;

    final ranked = allPlayers
        .where((p) => game.getRankOf(p.color) != null)
        .toList()
      ..sort((a, b) =>
          game.getRankOf(a.color)!.compareTo(game.getRankOf(b.color)!));

    final unranked = allPlayers
        .where((p) => game.getRankOf(p.color) == null && !p.hasLeft)
        .toList();

    final leftPlayers = allPlayers.where((p) => p.hasLeft).toList();

    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: Colors.black.withAlpha(150),
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A3A7A), Color(0xFF0D1E4A)],
                ),
                border: Border.all(
                  color: const Color(0xFF3D72C8).withAlpha(110),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E88E5).withAlpha(60),
                    blurRadius: 40,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Trophy header ──
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFFD700).withAlpha(30),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(
                      children: [
                        const ConstText(text:
                        '🏆',
                            fontSize: 48
                        ),
                        const SizedBox(height: 6),
                        ConstText(text:
                        'GAME OVER',
                          color: Color(0xFFFFD700),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                        if (ranked.isNotEmpty)
                          ConstText(text:
                          '${ranked.first.name} wins!',
                            color: Colors.white.withAlpha(120),
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                      ],
                    ),
                  ),

                  Divider(
                    color: Colors.white.withAlpha(20),
                    height: 1,
                  ),

                  // ── Rankings ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstText(text:
                        'RANKINGS',
                          color: Colors.white.withAlpha(80),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.5,
                        ),
                        SizedBox(height: screenHeight*0.015),

                        ...ranked.map((p) => _RankRow(
                          player: p,
                          rank: game.getRankOf(p.color)!,
                          completedCount:
                          p.pieces.where((pc) => pc.isCompleted).length,
                          totalPieces: 4,
                        )),

                        ...unranked.map((p) => _RankRow(
                          player: p,
                          rank: null,
                          completedCount:
                          p.pieces.where((pc) => pc.isCompleted).length,
                          totalPieces: 4,
                        )),

                        if (leftPlayers.isNotEmpty) ...[
                          SizedBox(height: screenHeight*0.015),
                          Divider(color: Colors.white.withAlpha(20)),
                          SizedBox(height: screenHeight*0.01),
                          ...leftPlayers.map((p) => _RankRow(
                            player: p,
                            rank: null,
                            completedCount: 0,
                            totalPieces: 4,
                            isLeft: true,
                          )),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: screenHeight*0.012),
                  Divider(color: Colors.white.withAlpha(10), height: 1),

                  // ── Action buttons ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Row(
                      children: [
                        // Rematch
                        Expanded(
                          child: GestureDetector(
                            onTap: () => game.resetGame(),
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF1E88E5),
                                    Color(0xFF1565C0)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1E88E5)
                                        .withAlpha(80),
                                    blurRadius: 12,
                                  )
                                ],
                              ),
                              child: const Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.replay_rounded,
                                        color: Colors.white, size: 18),
                                    SizedBox(width: 6),
                                    ConstText(text:
                                    'Rematch',
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth*0.015),
                        // Home
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context)=>LudoHomeScreen()));
                            },
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(80),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withAlpha(20),
                                ),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.home_rounded,
                                        color: Colors.white.withAlpha(70),
                                        size: 18),
                                    SizedBox(width: 6),
                                    ConstText(text:
                                    'Home',
                                      color: Colors.white.withAlpha(140),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Rank row in winner popup ──
class _RankRow extends StatelessWidget {
  final Player player;
  final int? rank;
  final int completedCount;
  final int totalPieces;
  final bool isLeft;

  const _RankRow({
    required this.player,
    required this.rank,
    required this.completedCount,
    required this.totalPieces,
    this.isLeft = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    // Rank badge
    Widget rankBadge;
    if (isLeft) {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(30),
        ),
        child: const Icon(Icons.directions_run,
            color: Colors.redAccent, size: 16),
      );
    } else if (rank == 1) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥇', fontSize: 22)),
      );
    } else if (rank == 2) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥈', fontSize: 22)),
      );
    } else if (rank == 3) {
      rankBadge = const SizedBox(
        width: 32,
        height: 32,
        child: Center(child: ConstText(text: '🥉', fontSize: 22)),
      );
    } else {
      rankBadge = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(20),
        ),
        child: Center(
          child: ConstText(text:
          rank != null ? '#$rank' : '-',
            color: Colors.white.withAlpha(100),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: rank == 1
            ? const Color(0xFFFFD700).withOpacity(0.08)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: rank == 1
              ? const Color(0xFFFFD700).withOpacity(0.3)
              : color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          rankBadge,
          const SizedBox(width: 12),

          // Color dot
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 4)
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Name
          Expanded(
            child: Text(
              isLeft ? '${player.name} (Left)' : player.name,
              style: TextStyle(
                color: isLeft
                    ? Colors.white.withOpacity(0.4)
                    : Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight:
                rank == 1 ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),

          // Pieces completed
          if (!isLeft)
            Row(
              children: List.generate(totalPieces, (i) {
                final done = i < completedCount;
                return Container(
                  margin: const EdgeInsets.only(left: 3),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? color
                        : color.withAlpha(40),
                    border: Border.all(
                      color: color.withAlpha(90),
                      width: 1,
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

// ── GameStatusBar (unchanged, kept for reference) ──
class GameStatusBar extends StatelessWidget {
  const GameStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    if (!game.isGameStarted) return  ConstText(text: 'Starting game...');
    if (game.phase == GamePhase.gameOver) return const SizedBox();
    return const SizedBox();
  }
}