import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 📳 Game Haptics Service for tactile gaming feedback
class GameHaptics {
  GameHaptics._internal();
  static final GameHaptics instance = GameHaptics._internal();
  factory GameHaptics() => instance;

  static const String _prefKey = 'haptics_enabled';
  bool _enabled = true;

  bool get enabled => _enabled;

  /// Initialize and load saved preference
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefKey) ?? true;
    } catch (_) {
      _enabled = true;
    }
  }

  /// Toggle vibration on/off
  Future<void> toggleHaptics() async {
    _enabled = !_enabled;
    if (_enabled) {
      await HapticFeedback.mediumImpact();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, _enabled);
    } catch (_) {}
  }

  /// Dice roll vibration
  static void diceRoll() {
    if (!instance._enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Single step hop vibration
  static void step() {
    if (!instance._enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Entering safe spot (star/start cell)
  static void safeSpot() {
    if (!instance._enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Killing an opponent token
  static void kill() {
    if (!instance._enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Reaching home or winning game
  static void win() {
    if (!instance._enabled) return;
    HapticFeedback.vibrate();
  }

  /// UI Button tap
  static void buttonTap() {
    if (!instance._enabled) return;
    HapticFeedback.lightImpact();
  }
}
