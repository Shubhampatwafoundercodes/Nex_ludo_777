// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/main.dart';

class GameWinnerPopUp extends StatefulWidget {
  final List<Player> ranked;
  final List<Player> unranked;
  final List<Player> leftPlayers;
  final int? Function(Player) getRank;
  final bool showHostBadge;
  final double winningAmount;

  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimary;
  final VoidCallback? onHome;

  const GameWinnerPopUp({
    super.key,
    required this.ranked,
    required this.unranked,
    required this.leftPlayers,
    required this.getRank,
    required this.onHome,
    this.winningAmount = 0.0,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimary,
    this.showHostBadge = false,
  });

  @override
  State<GameWinnerPopUp> createState() => _GameWinnerPopUpState();
}

class _GameWinnerPopUpState extends State<GameWinnerPopUp> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;
  late AnimationController _confettiCtrl;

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

    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isWinnerLocal = widget.ranked.isNotEmpty && widget.ranked.first.isLocalPlayer;

    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: Colors.black.withAlpha(160),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Celebration Confetti Overlay ──
            if (isWinnerLocal)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _confettiCtrl,
                  builder: (_, __) => CustomPaint(
                    painter: _ConfettiCelebrationPainter(animValue: _confettiCtrl.value),
                  ),
                ),
              ),

            Center(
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
                      _buildHeader(isWinnerLocal),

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
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isWinnerLocal) {
    final winnerName = widget.ranked.isNotEmpty ? widget.ranked.first.name : 'Player';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFD700).withAlpha(40),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Text(
            isWinnerLocal ? '🎉 🏆 🎉' : '🏆',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 6),
          Text(
            isWinnerLocal ? 'CONGRATULATIONS!' : 'GAME OVER',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isWinnerLocal
                ? 'You won the match!'
                : '$winnerName wins the match!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
          if (widget.winningAmount > 0 && isWinnerLocal) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Text(
                'PRIZE WON: ₹${widget.winningAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ],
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
          if (widget.onPrimary != null &&
              widget.primaryLabel != null &&
              widget.primaryIcon != null) ...[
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
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.primaryIcon!, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        ConstText(
                          text: widget.primaryLabel!,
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
          ],

          Expanded(
            child: GestureDetector(
              onTap: widget.onHome,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.home_rounded, color: Colors.blue, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Home',
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        ),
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
    final uiColor = GameHelper.uiColorFromPlayerColor(player.color);

    String rankText = '-';
    if (rank != null) rankText = '#$rank';
    if (isLeft) rankText = 'LEFT';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: uiColor.withAlpha(40),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: uiColor.withAlpha(120)),
            ),
            alignment: Alignment.center,
            child: Text(
              rankText,
              style: TextStyle(
                color: rank == 1 ? const Color(0xFFFFD700) : Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Row(
              children: [
                Text(
                  player.isLocalPlayer ? 'You' : player.name,
                  style: TextStyle(
                    color: player.isLocalPlayer ? const Color(0xFFFFD700) : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (showHostBadge && player.isHost) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'HOST',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          Text(
            '⭐ ${player.score}',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiCelebrationPainter extends CustomPainter {
  final double animValue;
  _ConfettiCelebrationPainter({required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFF2A55), // Festive Red/Pink
      const Color(0xFF00E676), // Neon Green
      const Color(0xFF00E5FF), // Cyan
      const Color(0xFFE040FB), // Magenta
      const Color(0xFFFF9100), // Orange
    ];

    final random = math.Random(12345);

    for (int i = 0; i < 75; i++) {
      final color = colors[i % colors.length];
      final paint = Paint()
        ..color = color.withOpacity((1.0 - animValue * 0.2).clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      final startX = random.nextDouble() * size.width;
      final startY = (random.nextDouble() * 0.3) * size.height;
      final speed = 180.0 + random.nextDouble() * 320.0;
      final y = (startY + (animValue * speed)) % size.height;
      final x = startX + math.sin(animValue * 6 + i) * 35;
      final rotation = (animValue * 10 + i) * (i % 2 == 0 ? 1 : -1);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);

      final shapeType = i % 3;

      if (shapeType == 0) {
        // ── 1. Twisting Ribbon Confetti Strip ──
        final stripWidth = 4.0 + (i % 4);
        final stripHeight = 10.0 + (i % 8);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-stripWidth / 2, -stripHeight / 2, stripWidth, stripHeight),
            const Radius.circular(2),
          ),
          paint,
        );
      } else if (shapeType == 1) {
        // ── 2. Sparkling Golden Star ──
        final starPath = Path();
        const double radius = 6.0;
        for (int s = 0; s < 5; s++) {
          final double angle = (s * 4 * math.pi / 5) - (math.pi / 2);
          final double sx = math.cos(angle) * radius;
          final double sy = math.sin(angle) * radius;
          if (s == 0) {
            starPath.moveTo(sx, sy);
          } else {
            starPath.lineTo(sx, sy);
          }
        }
        starPath.close();
        canvas.drawPath(starPath, paint);
      } else {
        // ── 3. Glowing Glitter Circle ──
        canvas.drawCircle(Offset.zero, 3.0 + (i % 3), paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiCelebrationPainter oldDelegate) => true;
}
