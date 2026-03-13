import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/game_helper/game_helper.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/offline/provider/offline_game_provider.dart';
import 'package:ludo_game/ludo_game/service/audio/audio_service.dart';
import 'package:ludo_game/ludo_game/ui/ludo_set_up_screen.dart';
import 'package:ludo_game/main.dart';
import 'package:ludo_game/res/const_text.dart';
import 'package:provider/provider.dart';

class GameOfflineSettingMenuBtn extends StatelessWidget {
  final VoidCallback onTap;
  const GameOfflineSettingMenuBtn({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: screenWidth*0.09,
        height:  screenWidth*0.09,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(100),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withAlpha(50),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(30),
              blurRadius: 8,
            ),
          ],
        ),
        child:  Icon(
          Icons.more_vert,
          color: Colors.white,
          size: screenWidth*0.06,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// GAME OPTIONS BOTTOM SHEET
// ─────────────────────────────────────────────
class GameOfflineSettingSheet extends StatefulWidget {
  const GameOfflineSettingSheet({super.key});

  @override
  State<GameOfflineSettingSheet> createState() => _GameOfflineSettingSheetState();
}

class _GameOfflineSettingSheetState extends State<GameOfflineSettingSheet> {

  final _audio = AudioService.instance;


  @override
  Widget build(BuildContext context) {
    final game = context.watch<OfflineGameProvider>();
    final activePlayers = game.players
        .where((p) => !p.hasLeft && !p.hasWon)
        .toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF162955), Color(0xFF0A1628)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(50),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E88E5).withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:  Icon(
                  Icons.settings_rounded,
                  color: Color(0xFF64B5F6),
                  size: screenWidth*0.06,
                ),
              ),
              const SizedBox(width: 12),
              const ConstText(text:
                'Game Options',
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
              ),
            ],
          ),

          SizedBox(height: screenHeight*0.01),

          // ── PLAYER LEAVE SECTION ──
          if (activePlayers.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: ConstText(text:
              'PLAYER LEAVE',
                color: Colors.white.withAlpha(120),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: screenHeight*0.015),
            ...activePlayers.map((p) => _PlayerLeaveRow(player: p)),
            SizedBox(height: screenHeight*0.007),
            Divider(color: Colors.white.withAlpha(30)),
            SizedBox(height: screenHeight*0.006),
          ],

          // ── SOUND SECTION ──
          Align(
            alignment: Alignment.centerLeft,
            child: ConstText(
              text: 'SOUND',
              color: Colors.white.withAlpha(90),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: screenHeight * 0.01),
          _AudioToggleTile(
            icon: _audio.bgMusicEnabled
                ? Icons.music_note_rounded
                : Icons.music_off_rounded,
            iconColor: const Color(0xFF7C6AF7),
            label: 'Background Music',
            isEnabled: _audio.bgMusicEnabled,
            onToggle: () async {
              AudioService.instance.playButtonSound();
              await _audio.toggleBgMusic();
              setState(() {});
            },
          ),

          SizedBox(height: screenHeight * 0.01),

          // Sound Effects toggle
          _AudioToggleTile(
            icon: _audio.soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            iconColor: const Color(0xFF4CAF50),
            label: 'Sound Effects',
            isEnabled: _audio.soundEnabled,
            onToggle: () async {
              // Sound band hone se pehle ek baar sound bajao
              if (!_audio.soundEnabled) {
                // already off tha — on ho raha hai
                await _audio.toggleSound();
                AudioService.instance.playButtonSound();
              } else {
                // on tha — band ho raha hai, pehle sound phir band
                AudioService.instance.playButtonSound();
                await Future.delayed(const Duration(milliseconds: 150));
                await _audio.toggleSound();
              }
              setState(() {});
            },
          ),

          SizedBox(height: screenHeight * 0.011),
          Divider(color: Colors.white.withAlpha(30)),
          SizedBox(height: screenHeight * 0.006),




          Align(
            alignment: Alignment.centerLeft,
            child: ConstText(text:
            'ACTIONS',
              color: Colors.white.withAlpha(90),
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          SizedBox(height: screenHeight*0.01),

          // Restart
          _OptionTile(
            icon: Icons.restart_alt_rounded,
            label: 'Restart Game',
            color: const Color(0xFF42A5F5),
            onTap: () {
              Navigator.pop(context);
              game.resetGame();
            },
          ),

          SizedBox(height: screenHeight*0.015),

          // Exit to home
          _OptionTile(
            icon: Icons.home_rounded,
            label: 'Exit to Home',
            color: const Color(0xFFEF5350),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context)=>LudoHomeScreen()));
              // Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),

        ],
      ),
    );
  }
}

// ── Player leave row ──
class _PlayerLeaveRow extends StatelessWidget {
  final Player player;
  const _PlayerLeaveRow({required this.player});

  @override
  Widget build(BuildContext context) {
    final game = context.read<OfflineGameProvider>();
    final color = GameHelper.uiColorFromPlayerColor(player.color);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 08),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 6)
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstText(text:
          player.name,
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          const Spacer(),
          // Leave button
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              game.playerLeave(player.color);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.red.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.exit_to_app_rounded,
                      color: Colors.redAccent, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Leave',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: "Poppins"
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Option tile ──
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _OptionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 07),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(08),
          border: Border.all(color: color.withOpacity(0.25), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFamily: "Poppins"
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                color: color.withOpacity(0.5), size: 20),
          ],
        ),
      ),
    );
  }
}


class _AudioToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isEnabled;
  final VoidCallback onToggle;

  const _AudioToggleTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        decoration: BoxDecoration(
          color: isEnabled
              ? iconColor.withOpacity(0.08)
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isEnabled
                ? iconColor.withOpacity(0.35)
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isEnabled
                    ? iconColor.withOpacity(0.15)
                    : Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isEnabled ? iconColor : Colors.white38,
                size: 18,
              ),
            ),

            const SizedBox(width: 12),

            // Label
            Expanded(
              child: ConstText(text:
                label,
                  color: isEnabled ? Colors.white : Colors.white54,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
              ),
            ),

            // Switch
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: isEnabled,
                onChanged: (_) => onToggle(),
                activeColor: iconColor,
                activeTrackColor: iconColor.withOpacity(0.3),
                inactiveThumbColor: Colors.white38,
                inactiveTrackColor: Colors.white12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}