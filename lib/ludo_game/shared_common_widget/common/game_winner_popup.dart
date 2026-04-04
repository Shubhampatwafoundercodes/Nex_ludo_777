// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:ludo_game/main.dart';


class GameWinnerPopUp extends StatefulWidget {
  /// Players in rank order (1st, 2nd, ...)
  final List<Player> ranked;

  /// Players who haven't finished yet (edge case)
  final List<Player> unranked;

  /// Players who left mid-game
  final List<Player> leftPlayers;

  /// Rank of a player — caller provides this function
  /// Offline: (p) => game.getRankOf(p.color)
  /// Online:  (p) => game.getRankOf(p.color)  ← same now (unified model)
  final int? Function(Player) getRank;

  /// Show HOST badge next to name (online only)
  final bool showHostBadge;

  /// Primary button label — "Rematch" (offline) / "Play Again" (online)
  final String primaryLabel;

  /// Primary button icon
  final IconData primaryIcon;

  /// Primary button action
  final VoidCallback onPrimary;

  /// Home button action
  final VoidCallback onHome;

  const GameWinnerPopUp({
    super.key,
    required this.ranked,
    required this.unranked,
    required this.leftPlayers,
    required this.getRank,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.onHome,
    this.showHostBadge = false,
  });

  @override
  State<GameWinnerPopUp> createState() => _GameWinnerPopUpState();
}

class _GameWinnerPopUpState extends State<GameWinnerPopUp>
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
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                  _buildHeader(),

                  Divider(color: Colors.white.withAlpha(20), height: 1),

                  // ── Rankings ──
                  _buildRankings(),

                  SizedBox(height: screenHeight * 0.012),
                  Divider(color: Colors.white.withAlpha(10), height: 1),

                  // ── Buttons ──
                  _buildButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
          const ConstText(text: '🏆', fontSize: 48),
          const SizedBox(height: 6),
          const ConstText(
            text: 'GAME OVER',
            color: Color(0xFFFFD700),
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
          if (widget.ranked.isNotEmpty)
            ConstText(
              text: '${widget.ranked.first.name} wins!',
              color: Colors.white.withAlpha(120),
              fontSize: 14,
              letterSpacing: 0.5,
            ),
        ],
      ),
    );
  }

  Widget _buildRankings() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstText(
            text: 'RANKINGS',
            color: Colors.white.withAlpha(80),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
          SizedBox(height: screenHeight * 0.015),

          ...widget.ranked.map((p) => _RankRow(
            player: p,
            rank: widget.getRank(p),
            completedCount: p.pieces.where((pc) => pc.isCompleted).length,
            totalPieces: 4,
            showHostBadge: widget.showHostBadge,
          )),

          ...widget.unranked.map((p) => _RankRow(
            player: p,
            rank: null,
            completedCount: p.pieces.where((pc) => pc.isCompleted).length,
            totalPieces: 4,
            showHostBadge: widget.showHostBadge,
          )),

          if (widget.leftPlayers.isNotEmpty) ...[
            SizedBox(height: screenHeight * 0.015),
            Divider(color: Colors.white.withAlpha(20)),
            SizedBox(height: screenHeight * 0.01),
            ...widget.leftPlayers.map((p) => _RankRow(
              player: p,
              rank: null,
              completedCount: 0,
              totalPieces: 4,
              isLeft: true,
              showHostBadge: widget.showHostBadge,
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Row(
        children: [
          // Primary button (Rematch / Play Again)
          Expanded(
            child: GestureDetector(
              onTap: widget.onPrimary,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E88E5).withAlpha(80),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.primaryIcon,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      ConstText(
                        text: widget.primaryLabel,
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

          SizedBox(width: screenWidth * 0.015),

          // Home button
          Expanded(
            child: GestureDetector(
              onTap: widget.onHome,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(80),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withAlpha(20)),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.home_rounded,
                          color: Colors.white.withAlpha(70), size: 18),
                      const SizedBox(width: 6),
                      ConstText(
                        text: 'Home',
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
    );
  }
}

// ════════════════════════════════════════════════════════════════

// showHostBadge: online mein true, offline mein false (default)

// ════════════════════════════════════════════════════════════════
class _RankRow extends StatelessWidget {
  final Player player;
  final int? rank;
  final int completedCount;
  final int totalPieces;
  final bool isLeft;
  final bool showHostBadge;

  const _RankRow({
    required this.player,
    required this.rank,
    required this.completedCount,
    required this.totalPieces,
    this.isLeft = false,
    this.showHostBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    final Widget rankBadge = _buildRankBadge();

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
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Name + optional host badge
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    isLeft ? '${player.name} (Left)' : player.name,
                    style: TextStyle(
                      color: isLeft
                          ? Colors.white.withOpacity(0.4)
                          : Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight:
                      rank == 1 ? FontWeight.w800 : FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Online: HOST badge
                if (showHostBadge && player.isHost) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const ConstText(
                      text: 'HOST',
                      color: Color(0xFFFFD700),
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Piece completion dots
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
                    color: done ? color : color.withAlpha(40),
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

  Widget _buildRankBadge() {
    if (isLeft) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha(30),
        ),
        child: const Icon(Icons.directions_run,
            color: Colors.redAccent, size: 16),
      );
    }
    if (rank == 1) {
      return const SizedBox(
          width: 32,
          height: 32,
          child: Center(child: ConstText(text: '🥇', fontSize: 22)));
    }
    if (rank == 2) {
      return const SizedBox(
          width: 32,
          height: 32,
          child: Center(child: ConstText(text: '🥈', fontSize: 22)));
    }
    if (rank == 3) {
      return const SizedBox(
          width: 32,
          height: 32,
          child: Center(child: ConstText(text: '🥉', fontSize: 22)));
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(20),
      ),
      child: Center(
        child: ConstText(
          text: rank != null ? '#$rank' : '-',
          color: Colors.white.withAlpha(100),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// HOW TO USE:
//
// Offline screen mein:
//   import 'offline_winner_popup.dart';
//   if (game.phase == GamePhase.gameOver) const GameOfflineWinnerPopUp()
//
// Online screen mein:
//   import 'online_winner_popup.dart';
//   if (game.phase == GamePhase.gameOver) const OnlineWinnerPopUp()
//
// Dono ke wrappers alag files mein hain:
//   offline_winner_popup.dart  → GameOfflineWinnerPopUp
//   online_winner_popup.dart   → OnlineWinnerPopUp
// ════════════════════════════════════════════════════════════════