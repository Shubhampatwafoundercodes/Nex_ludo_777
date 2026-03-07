import 'dart:math';

import 'package:flutter/material.dart';

class AnimatedFloat extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double offset;

  const AnimatedFloat({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 2200),
    this.offset = 8,
  });

  @override
  State<AnimatedFloat> createState() => _AnimatedFloatState();
}

class _AnimatedFloatState extends State<AnimatedFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: -widget.offset,
      end: widget.offset,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, _animation.value), child: child),
      child: widget.child,
    );
  }
}






class PremiumPressEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color glowColor;

  const PremiumPressEffect({
    super.key,
    required this.child,
    required this.onTap,
    required this.glowColor,
  });

  @override
  State<PremiumPressEffect> createState() => _PremiumPressEffectState();
}

class _PremiumPressEffectState extends State<PremiumPressEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );

    _scale = Tween(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _glow = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDown(TapDownDetails _) {
    setState(() => _pressed = true);
    _controller.forward();
  }

  void _onUp(TapUpDetails _) {
    setState(() => _pressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _onCancel() {
    setState(() => _pressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onDown,
      onTapUp: _onUp,
      onTapCancel: _onCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          return Transform.scale(
            scale: _scale.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(90),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: widget.glowColor.withOpacity(
                      0.35 + _glow.value * 0.25,
                    ),
                    blurRadius: 24 + _glow.value * 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  child!,
                  if (_pressed)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}




class AnimatedShimmerText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const AnimatedShimmerText({
    super.key,
    required this.text,
    required this.style,
  });

  @override
  State<AnimatedShimmerText> createState() => _AnimatedShimmerTextState();
}

class _AnimatedShimmerTextState extends State<AnimatedShimmerText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _animation = Tween(begin: -1.0, end: 2.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                Color(0xFFFFD700),
                Colors.white,
                Color(0xFFFFD700),
              ],
              stops: [
                (_animation.value - 0.3).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.3).clamp(0.0, 1.0),
              ],
            ).createShader(bounds);
          },
          child: Text(widget.text, style: widget.style),
        );
      },
    );
  }
}



class AnimatedRotationWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AnimatedRotationWidget({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 3000),
  });

  @override
  State<AnimatedRotationWidget> createState() =>
      _AnimatedRotationWidgetState();
}

class _AnimatedRotationWidgetState extends State<AnimatedRotationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: widget.duration)
      ..repeat();

    _animation = Tween(begin: 0.0, end: 2 * pi).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, child) =>
          Transform.rotate(angle: _animation.value, child: child),
      child: widget.child,
    );
  }
}




class AutoTicker extends StatefulWidget {
  final List<String> messages;
  final TextStyle style;

  const AutoTicker({
    super.key,
    required this.messages,
    required this.style,
  });

  @override
  State<AutoTicker> createState() => _AutoTickerState();
}

class _AutoTickerState extends State<AutoTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(seconds: 3));

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _index = (_index + 1) % widget.messages.length;
        });
        _controller.forward(from: 0);
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Text(
        widget.messages[_index],
        key: ValueKey(_index),
        style: widget.style,
      ),
    );
  }
}