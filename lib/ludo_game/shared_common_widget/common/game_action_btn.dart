// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';

class GameActionButton extends StatefulWidget {
  final String text;
  final VoidCallback? onTap;
  final bool enabled;
  final bool isLoading;

  const GameActionButton({
    super.key,
    required this.text,
    this.onTap,
    this.enabled = true,
    this.isLoading = false,
  });

  @override
  State<GameActionButton> createState() => _GameActionButtonState();
}

class _GameActionButtonState extends State<GameActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = !widget.enabled || widget.isLoading;

    return GestureDetector(
      onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
      onTapUp: isDisabled ? null : (_) => setState(() => _isPressed = false),
      onTapCancel: isDisabled ? null : () => setState(() => _isPressed = false),
      onTap: isDisabled ? null : widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: isDisabled
                ? LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.12),
                      Colors.white.withOpacity(0.06),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFEE55), // Bright Gold
                      Color(0xFFFF9900), // Rich Orange
                      Color(0xFFFF6600), // Deep Orange
                    ],
                    stops: [0.0, 0.6, 1.0],
                  ),
            border: Border.all(
              color: isDisabled
                  ? Colors.white.withOpacity(0.15)
                  : Colors.white.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: isDisabled
                ? []
                : [
                    BoxShadow(
                      color: const Color(0xFFFF9900).withOpacity(0.5),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              // Glossy highlight overlay
              if (!isDisabled)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 26,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.35),
                          Colors.white.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2.8,
                        ),
                      )
                    : ConstText(
                        text: widget.text,
                        color: isDisabled ? Colors.white38 : Colors.black,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}