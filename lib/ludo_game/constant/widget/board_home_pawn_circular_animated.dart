import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/model/piece.dart';

// ================================================================
// HomePawnAnimated — SHARED WIDGET
// Offline aur Online dono use karte hain
// File: lib/ludo_game/shared/widget/home_pawn_animated.dart
//
// Koi provider nahi — sirf piece, size, offsets, image
// ================================================================

class HomePawnAnimated extends StatefulWidget {
  final Piece piece;
  final double size;
  final Offset startOffset;
  final Offset endOffset;
  final String pawnImage;

  const HomePawnAnimated({
    super.key,
    required this.piece,
    required this.size,
    required this.startOffset,
    required this.endOffset,
    required this.pawnImage,
  });

  @override
  State<HomePawnAnimated> createState() => _HomePawnAnimatedState();
}

class _HomePawnAnimatedState extends State<HomePawnAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<Offset> position;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    position = Tween<Offset>(
      begin: widget.startOffset,
      end: widget.endOffset,
    ).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );
    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Positioned(
        left: position.value.dx,
        top: position.value.dy,
        child: Image.asset(
          widget.pawnImage,
          width: widget.size,
          height: widget.size,
        ),
      ),
    );
  }
}