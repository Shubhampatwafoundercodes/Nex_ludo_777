// ignore_for_file: deprecated_member_use

import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/provider/online_lobby_provider.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_common_widget.dart';
import 'package:ludo_game/ludo_game/online/ui/widget/online_lobby_screen.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:ludo_game/ludo_game/shared_common_widget/common/app_common_bottom_sheet.dart';
import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';



class OnlineFriendsSheet extends StatefulWidget {
  const OnlineFriendsSheet({super.key});

  @override
  State<OnlineFriendsSheet> createState() => _OnlineFriendsSheetState();
}

class _OnlineFriendsSheetState extends State<OnlineFriendsSheet> with SingleTickerProviderStateMixin {
  late final TabController _tab;

  final _codeCtrl     = TextEditingController();
  int _selectedAmount = 0;
  bool _navigated      = false;


  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final game = context.read<OnlineGameProvider>();
      // final lobby = context.read<OnlineLobbyProvider>();
      //
      // game.addListener(() {
      //   if (!mounted) return;
      //   if (game.state == OnlineProviderState.inLobby) {
      //
      //     Navigator.pop(context);
      //
      //     Navigator.push(
      //       context,
      //       CupertinoPageRoute(
      //         builder: (_) => ChangeNotifierProvider.value(
      //           value: game,
      //           child: OnlineLobbyScreen(
      //             isCreator: _tab.index == 0,
      //             entryAmount: _selectedAmount,
      //           ),
      //         ),
      //       ),
      //     );
      //   }
      //
      //   // ❌ ERROR
      //   if (game.errorMsg != null) {
      //     // lobby.onSocketError(game.errorMsg!);
      //     //
      //     // ScaffoldMessenger.of(context).showSnackBar(
      //     //   SnackBar(content: Text(game.errorMsg!)),
      //     // );
      //   }
      // });
    });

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

  Future<void> _proceed(BuildContext context) async {
    final game  = context.read<OnlineGameProvider>();
    final lobby = context.read<OnlineLobbyProvider>();

    void onSuccess() {
      if (!mounted) return;
      Navigator.pop(context); // sheet band
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: game,
            child: OnlineLobbyScreen(
              isCreator:   _tab.index == 0,
              entryAmount: _selectedAmount,
            ),
          ),
        ),
      );
    }

    if (_tab.index == 0) {
      await lobby.proceed(
        type: 'create',
        gameProvider: game,
        amount: _selectedAmount == 0 ? "0" : _selectedAmount.toString(),
        onSuccess: onSuccess
      );
    } else {
      final code = _codeCtrl.text.trim().toUpperCase();
      if (code.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Enter valid 6-digit room code'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      await lobby.proceed(
        type: 'join',
        gameProvider: game,
        roomCode: code,
          onSuccess: onSuccess

      );
    }
  }



  void _handleStateChange(BuildContext context, OnlineGameProvider game) {
    if (!mounted || _navigated) return;

    if (game.state == OnlineProviderState.inLobby) {
      _navigated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pop(context); // sheet band
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: game,
              child: OnlineLobbyScreen(
                isCreator: _tab.index == 0,
                entryAmount: _selectedAmount,
              ),
            ),
          ),
        );
      });
    }

  }

  @override
  Widget build(BuildContext context) {
    final kb = MediaQuery.of(context).viewInsets.bottom;
    final lobby = context.watch<OnlineLobbyProvider>();
    final game = context.watch<OnlineGameProvider>();

    _handleStateChange(context, game);
    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title ──
           ConstText(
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
            isLoading: lobby.isLoading,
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
    final profile = context.watch<ProfileProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OnlineSheetSectionLabel(label: 'ENTRY AMOUNT'),
        const SizedBox(height: 10),

        // 🔥 API DATA USE
        OnlineSheetAmountChips(
          selected: selectedAmount,
          onSelect: onAmountSelect,
          amounts: profile.betValueModel ?? [], // safe
        ),

        const SizedBox(height: 16),
        const OnlineSheetInfoCard(
          icon: '🏠',
          title: 'Create a private room',
          subtitle: 'Share the room code with friends to play together',
        ),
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