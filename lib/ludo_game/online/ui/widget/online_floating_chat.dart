import 'package:flutter/material.dart';

class OnlineFloatingChat extends StatefulWidget {
  final String message;
  final Color color;
  final bool isTopSide;

  const OnlineFloatingChat({
    super.key,
    required this.message,
    required this.color,
    this.isTopSide = false,
  });

  @override
  State<OnlineFloatingChat> createState() => _OnlineFloatingChatState();
}

class _OnlineFloatingChatState extends State<OnlineFloatingChat> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _moveUp;
  late Animation<double> _scale;
  late Animation<double> _wobble;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
    ]).animate(_controller);

    // Bottom players float UP (-100), Top players float DOWN (+80)
    _moveUp = Tween<double>(
      begin: 0.0,
      end: widget.isTopSide ? 80.0 : -100.0,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.4).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 70),
    ]).animate(_controller);

    _wobble = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 5.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: -5.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: -5.0, end: 5.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 5.0, end: 0.0), weight: 25),
    ]).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEmoji = widget.message.length <= 2;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_wobble.value, _moveUp.value),
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: isEmoji
                  ? Text(
                      widget.message,
                      style: TextStyle(
                        fontSize: 45,
                        shadows: [
                          Shadow(color: widget.color.withOpacity(0.5), blurRadius: 15),
                          const Shadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4))
                        ],
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: widget.color.withOpacity(0.5),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          )
                        ],
                        border: Border.all(color: widget.color, width: 2.5),
                      ),
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
