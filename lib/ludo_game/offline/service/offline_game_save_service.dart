import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nex_ludo_777/ludo_game/constant/enum/enum.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/bot_ai_service/bot_ai.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/piece.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';

/// 💾 Service for persisting and resuming offline games
class OfflineGameSaveService {
  static const String _key = 'saved_offline_game_state';

  /// Save active offline game state to SharedPreferences
  static Future<void> saveGame({
    required List<Player> players,
    required int currentPlayerIndex,
    required OfflineLudoMode gameMode,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'gameMode': gameMode.name,
        'currentPlayerIndex': currentPlayerIndex,
        'players': players.map((p) => {
          'id': p.id,
          'name': p.name,
          'color': p.color.name,
          'type': p.type.name,
          'isLocalPlayer': p.isLocalPlayer,
          'eliminated': p.eliminated,
          'score': p.score,
          'kills': p.kills,
          'botDifficulty': p.botDifficulty.name,
          'pieces': p.pieces.map((pc) => {
            'id': pc.id,
            'playerId': pc.playerId,
            'color': pc.color.name,
            'position': pc.position,
            'homeSlotIndex': pc.homeSlotIndex,
            'isCompleted': pc.isCompleted,
          }).toList(),
        }).toList(),
      };
      await prefs.setString(_key, jsonEncode(data));
    } catch (_) {}
  }

  /// Check if an in-progress game is saved
  static Future<bool> hasSavedGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_key);
    } catch (_) {
      return false;
    }
  }

  /// Load and parse saved game
  static Future<SavedOfflineGameState?> loadSavedGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;

      final Map<String, dynamic> data = jsonDecode(raw);
      final modeStr = data['gameMode'] as String? ?? 'classic';
      final mode = modeStr == 'quick' ? OfflineLudoMode.quick : OfflineLudoMode.classic;
      final currentIdx = data['currentPlayerIndex'] as int? ?? 0;

      final rawPlayers = data['players'] as List<dynamic>? ?? [];
      final List<Player> players = [];

      for (final rp in rawPlayers) {
        final colorName = rp['color'] as String;
        final color = PlayerColor.values.firstWhere(
          (c) => c.name == colorName,
          orElse: () => PlayerColor.blue,
        );
        final typeName = rp['type'] as String? ?? 'human';
        final type = typeName == 'bot' ? PlayerType.bot : PlayerType.human;
        final diffName = rp['botDifficulty'] as String? ?? 'medium';
        final botDiff = BotDifficulty.values.firstWhere(
          (d) => d.name == diffName,
          orElse: () => BotDifficulty.medium,
        );

        final rawPieces = rp['pieces'] as List<dynamic>? ?? [];
        final List<Piece> pieces = [];
        for (final rpc in rawPieces) {
          pieces.add(Piece(
            id: rpc['id'] as String,
            playerId: rpc['playerId'] as String,
            color: color,
            position: rpc['position'] as int,
            homeSlotIndex: rpc['homeSlotIndex'] as int,
            isCompleted: rpc['isCompleted'] as bool? ?? false,
          ));
        }

        players.add(Player(
          id: rp['id'] as String,
          name: rp['name'] as String,
          color: color,
          type: type,
          isLocalPlayer: rp['isLocalPlayer'] as bool? ?? true,
          pieces: pieces,
          eliminated: rp['eliminated'] as bool? ?? false,
          score: rp['score'] as int? ?? 0,
          kills: rp['kills'] as int? ?? 0,
          botDifficulty: botDiff,
        ));
      }

      if (players.isEmpty) return null;

      return SavedOfflineGameState(
        players: players,
        currentPlayerIndex: currentIdx,
        gameMode: mode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Clear saved game (call when game ends or user exits)
  static Future<void> clearSavedGame() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}

class SavedOfflineGameState {
  final List<Player> players;
  final int currentPlayerIndex;
  final OfflineLudoMode gameMode;

  const SavedOfflineGameState({
    required this.players,
    required this.currentPlayerIndex,
    required this.gameMode,
  });
}
