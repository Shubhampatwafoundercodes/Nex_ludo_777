// ignore_for_file: deprecated_member_use

import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_common_widget.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_lobby_screen.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/app_common_bottom_sheet.dart';
import 'package:ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

// ════════════════════════════════════════════════════════════════
// OnlineFriendsSheet — "Play with Friends" bottom sheet
//
// NOTE: Name field removed — random name generate hoga
// TODO: Baad mein profile API se naam aayega
//
// TABS:
//   ➕ Create Room  (default)
//   🔑 Join Room
// ════════════════════════════════════════════════════════════════

// ── Random name generator — profile API lagane tak ──
String generateRandomName() {
  const adjectives = ['Lucky', 'Swift', 'Bold', 'Cool', 'Brave', 'Sharp', 'Wild', 'Calm'];
  const nouns      = ['Tiger', 'Eagle', 'Wolf', 'Lion', 'Hawk', 'Bear', 'Fox', 'Panda'];
  final rng        = Random();
  final adj        = adjectives[rng.nextInt(adjectives.length)];
  final noun       = nouns[rng.nextInt(nouns.length)];
  final num        = rng.nextInt(99) + 1;
  return '$adj$noun$num';
}

class OnlineFriendsSheet extends StatefulWidget {
  const OnlineFriendsSheet({super.key});

  @override
  State<OnlineFriendsSheet> createState() => _OnlineFriendsSheetState();
}

class _OnlineFriendsSheetState extends State<OnlineFriendsSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  late final String _playerName; // random — profile API aane tak

  final _codeCtrl     = TextEditingController();
  int _selectedAmount = 0;

  @override
  void initState() {
    super.initState();
    _playerName = generateRandomName();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  bool get _canProceed {
    if (_tab.index == 1 && _codeCtrl.text.trim().length != 6) return false;
    return true;
  }

  void _proceed(BuildContext context) {
    final game = context.read<OnlineGameProvider>();

    if (_tab.index == 0) {
      // Create Room
      game.createRoom(playerName: _playerName);
      Navigator.pop(context);
      Navigator.push(context, CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: game,
          child: OnlineLobbyScreen(isCreator: true, entryAmount: _selectedAmount),
        ),
      ));
    } else {
      // Join Room
      final code = _codeCtrl.text.trim().toUpperCase();
      if (code.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Enter valid 6-digit room code'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      game.joinRoom(playerName: _playerName, roomCode: code);
      Navigator.pop(context);
      Navigator.push(context, CupertinoPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: game,
          child: OnlineLobbyScreen(isCreator: false, entryAmount: _selectedAmount),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;

    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title ──
          const ConstText(
            text: 'PLAY WITH FRIENDS',
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
          const SizedBox(height: 12),

          // ── Tab chips ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OnlineSheetTabBtn(
                label: '➕  Create Room',
                isSelected: _tab.index == 0,
                onTap: () => _tab.animateTo(0),
              ),
              const SizedBox(width: 10),
              OnlineSheetTabBtn(
                label: '🔑  Join Room',
                isSelected: _tab.index == 1,
                onTap: () => _tab.animateTo(1),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Content ──
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _tab.index == 0
                    ? _CreateRoomContent(
                  key: const ValueKey('create'),
                  selectedAmount: _selectedAmount,
                  onAmountSelect: (v) => setState(() => _selectedAmount = v),
                )
                    : _JoinRoomContent(
                  key: const ValueKey('join'),
                  codeCtrl: _codeCtrl,
                  onChanged: () => setState(() {}),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Action Button ──
          OnlineSheetActionBtn(
            label: _tab.index == 0 ? '🏠  CREATE ROOM' : '🚪  JOIN ROOM',
            enabled: _canProceed,
            onTap: () => _proceed(context),
          ),

          SizedBox(height: kb > 0 ? 8 : MediaQuery.of(context).padding.bottom + 12),
        ],
      ),
    );
  }
}

// ── CREATE ROOM content ──────────────────────────────────────
class _CreateRoomContent extends StatelessWidget {
  final int selectedAmount;
  final ValueChanged<int> onAmountSelect;

  const _CreateRoomContent({
    super.key,
    required this.selectedAmount,
    required this.onAmountSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnlineSheetSectionLabel(label: 'ENTRY AMOUNT'),
        const SizedBox(height: 10),
        OnlineSheetAmountChips(selected: selectedAmount, onSelect: onAmountSelect),
        const SizedBox(height: 16),
        const OnlineSheetInfoCard(
          icon: '🏠',
          title: 'Create a private room',
          subtitle: 'Share the room code with friends to play together',
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── JOIN ROOM content ─────────────────────────────────────────
class _JoinRoomContent extends StatelessWidget {
  final TextEditingController codeCtrl;
  final VoidCallback onChanged;

  const _JoinRoomContent({
    super.key,
    required this.codeCtrl,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnlineSheetSectionLabel(label: 'ROOM CODE'),
        const SizedBox(height: 8),
        OnlineSheetRoomCodeField(
          controller: codeCtrl,
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 16),
        const OnlineSheetInfoCard(
          icon: '🔑',
          title: "Join a friend's room",
          subtitle: 'Enter the 6-digit room code shared by your friend',
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}