import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';

class AppToast {
  static void show(
    BuildContext context,
    String message,
    Color color, {
    IconData? icon,
  }) {
    // Clear existing snackbars for a snappy feel
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: ConstText(
              text: message,
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  static void showSuccess(BuildContext context, String message) {
    show(
      context,
      message,
      Colors.green.shade600,
      icon: Icons.check_circle_rounded,
    );
  }

  static void showError(BuildContext context, String message) {
    show(
      context,
      message,
      Colors.red.shade600,
      icon: Icons.error_rounded,
    );
  }

  static void showInfo(BuildContext context, String message) {
    show(
      context,
      message,
      Colors.blue.shade600,
      icon: Icons.info_outline_rounded,
    );
  }
}