import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_common_widget.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_matchmaking_screen.dart';
import 'package:nex_ludo_777/ludo_game/res/const_text.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_common_bottom_sheet.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class OnlineMatchmakingSheet extends StatefulWidget {
  const OnlineMatchmakingSheet({super.key});

  @override
  State<OnlineMatchmakingSheet> createState() => _OnlineMatchmakingSheetState();
}

class _OnlineMatchmakingSheetState extends State<OnlineMatchmakingSheet> {
  int _selectedAmount = 0;
  int _playerCount = 4; // Default 4 players

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return AppCommonBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ConstText(
            text: 'PLAY ONLINE',
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
          const SizedBox(height: 20),

          const OnlineSheetSectionLabel(label: 'SELECT PLAYERS'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PlayerCountChip(
                label: '2 Players',
                isSelected: _playerCount == 2,
                onTap: () => setState(() => _playerCount = 2),
              ),
              const SizedBox(width: 15),
              _PlayerCountChip(
                label: '4 Players',
                isSelected: _playerCount == 4,
                onTap: () => setState(() => _playerCount = 4),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const OnlineSheetSectionLabel(label: 'SELECT COINS'),
          const SizedBox(height: 10),

          OnlineSheetAmountChips(
            selected: _selectedAmount,
            onSelect: (v) => setState(() => _selectedAmount = v),
            amounts: profile.betValueModel ?? [],
          ),

          const SizedBox(height: 20),
          const OnlineSheetInfoCard(
            icon: '🌍',
            title: 'Random Matchmaking',
            subtitle: 'You will be matched with available players online',
          ),

          const SizedBox(height: 20),
          OnlineSheetActionBtn(
            label: '🚀  FIND MATCH',
            enabled: true,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (_) => OnlineMatchmakingScreen(
                    playerCount: _playerCount,
                    entryAmount: _selectedAmount,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PlayerCountChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlayerCountChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFD700) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white24,
            width: 1.5,
          ),
        ),
        child: ConstText(
          text: label,
          color: isSelected ? Colors.black : Colors.white70,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
