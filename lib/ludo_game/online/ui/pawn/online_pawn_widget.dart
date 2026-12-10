import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/piece.dart';

class OnlinePawnWidget extends StatefulWidget {
  final double pawnSize;
  final Piece piece;
  final bool isActive;
  final VoidCallback? onTap;
  final String pawnImagePath;
  final double counterRotation;

  const OnlinePawnWidget({
    super.key,
    required this.pawnSize,
    required this.piece,
    required this.pawnImagePath,
    this.isActive = false,
    this.onTap,
    this.counterRotation = 0.0,
  });

  @override
  State<OnlinePawnWidget> createState() => _OnlinePawnWidgetState();
}

class _OnlinePawnWidgetState extends State<OnlinePawnWidget> with TickerProviderStateMixin {
  late AnimationController _moveController;
  late Animation<double> _jump;
  late Animation<double> _scale;
  late AnimationController _borderRotation;

  int _lastPosition = -1;

  @override
  void initState() {
    super.initState();

    _moveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _jump = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -(widget.pawnSize * 0.6)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -(widget.pawnSize * 0.6), end: 0.0),
        weight: 50,
      ),
    ]).animate(_moveController);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.4).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.4, end: 1.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_moveController);

    _borderRotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _lastPosition = widget.piece.position;
  }

  @override
  void didUpdateWidget(covariant OnlinePawnWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.piece.isBeingKilled) {
      _moveController.stop();
      _moveController.reset();
      return;
    }

    if (widget.piece.position != _lastPosition) {
      _lastPosition = widget.piece.position;
      _moveController.forward(from: 0);
    }

    if (widget.isActive) {
      if (!_borderRotation.isAnimating) {
        _borderRotation.repeat();
      }
    } else {
      _borderRotation.stop();
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    _borderRotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseSize = widget.pawnSize * 0.6;
    final angle = widget.counterRotation;

    return IgnorePointer(
      ignoring: !widget.isActive,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.isActive ? () => widget.onTap?.call() : null,
        child: AnimatedBuilder(
          animation: _moveController,
          builder: (context, child) {
            final double jumpY = _jump.value;
            
            // 🔥 Rotation-aware jump offset: always jump "up" on screen regardless of board rotation
            final Offset jumpOffset = angle == 0.0
                ? Offset(0, jumpY)
                : Offset(
                    -math.sin(angle) * jumpY,
                    math.cos(angle) * jumpY,
                  );

            double highlightScale = widget.isActive ? 1.1 : 1.0;

            return Transform.translate(
              offset: jumpOffset,
              child: Transform.scale(
                scale: _scale.value * highlightScale,
                child: _buildPawn(baseSize),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPawn(double baseSize) {
    return Transform.rotate(
      angle: widget.counterRotation,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.isActive)
            Positioned(
              bottom: -widget.pawnSize * 0.15,
              child: RotationTransition(
                turns: _borderRotation,
                child: CustomPaint(
                  size: Size(baseSize * 1.2, baseSize * 1.2),
                  painter: _DottedCirclePainter(
                    color: GameHelper.uiColorFromPlayerColor(widget.piece.color),
                    strokeWidth: 4,
                    dashCount: 15,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: -widget.pawnSize * 0.10,
            child: Container(
              width: baseSize,
              height: baseSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.isActive
                      ? GameHelper.uiColorFromPlayerColor(widget.piece.color)
                      : Colors.black87,
                  width: 2,
                ),
              ),
            ),
          ),
          Image.asset(
            widget.pawnImagePath,
            width: widget.pawnSize,
            height: widget.pawnSize,
            filterQuality: FilterQuality.high,
          ),
        ],
      ),
    );
  }
}

class _DottedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashCount;

  _DottedCirclePainter({
    required this.color,
    this.strokeWidth = 2,
    this.dashCount = 20,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final dashAngle = (2 * math.pi) / dashCount;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(radius, radius),
          radius: radius,
        ),
        startAngle,
        dashAngle * 0.4,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
