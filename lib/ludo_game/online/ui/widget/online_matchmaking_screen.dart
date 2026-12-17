import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/constant/game_helper/game_helper.dart';
import 'package:nex_ludo_777/ludo_game/constant/model/player.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_online_screen.dart';
import 'package:nex_ludo_777/ludo_game/res/api_urls.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

// ═════════════════════════════════════════════════════════════════════
// MatchTimedOutDialog — Screenshot 2 Exact Match
// ═════════════════════════════════════════════════════════════════════
class MatchTimedOutDialog extends StatelessWidget {
  final double entryAmount;
  const MatchTimedOutDialog({super.key, required this.entryAmount});

  static void show(BuildContext context, double entryAmount) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => MatchTimedOutDialog(entryAmount: entryAmount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amountText = entryAmount == 0 ? '0.00' : entryAmount.toStringAsFixed(2);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Bar: Close Button (X)
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                behavior: HitTestBehavior.opaque,
                child: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 22),
              ),
            ),

            // Timer Icon Circle Badge
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFEF3C7),
              ),
              child: const Icon(
                Icons.access_time_filled_rounded,
                color: Color(0xFFF59E0B),
                size: 38,
              ),
            ),
            const SizedBox(height: 18),

            // Title: MATCH TIMED OUT
            const Text(
              'MATCH TIMED OUT',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 20,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.8,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 8),

            // Description
            const Text(
              "We couldn't find an opponent for you this time.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                height: 1.4,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 20),

            // ENTRY FEE REFUNDED Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Color(0xFF6366F1),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ENTRY FEE REFUNDED',
                        style: TextStyle(
                          color: Color(0xFF818CF8),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        amountText,
                        style: const TextStyle(
                          color: Color(0xFF1E1B4B),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // GOT IT Button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1736),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0B1736).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'GOT IT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════
// OnlineMatchmakingScreen — Screenshot 1 Exact Match (No Back Button)
// ═════════════════════════════════════════════════════════════════════
class OnlineMatchmakingScreen extends StatefulWidget {
  final int playerCount;
  final int entryAmount;

  const OnlineMatchmakingScreen({
    super.key,
    required this.playerCount,
    required this.entryAmount,
  });

  @override
  State<OnlineMatchmakingScreen> createState() => _OnlineMatchmakingScreenState();
}

class _OnlineMatchmakingScreenState extends State<OnlineMatchmakingScreen> with TickerProviderStateMixin {
  late final AnimationController _arcAnimCtrl;
  late final AnimationController _pulseCtrl;

  // ── Frontend Managed 30-Second Countdown Timer ────────────────────────
  int _secondsRemaining = 30;
  Timer? _countdownTimer;
  
  // ── Fast Cycling Avatar Index (assets/uiImage/avtaar/1.png to 7.png) ──
  int _currentAvatarIndex = 1;
  Timer? _avatarCycleTimer;

  bool _isCancelled = false;
  bool _isGameNavigated = false;

  @override
  void initState() {
    super.initState();
    _arcAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Fast cycling avatar images (1.png to 7.png every 200ms) for empty searching slots
    _avatarCycleTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() {
        _currentAvatarIndex = (_currentAvatarIndex % 7) + 1;
      });
    });

    _startMatchmakingTimer();
  }

  void _startMatchmakingTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _performCancelAndPop();
      }
    });
  }

  // ── Automatic Cancel & Return Back on 30s Timeout (Exact Same as OnlineLobbyScreen!) ──
  void _performCancelAndPop() {
    if (_isCancelled) return;
    _isCancelled = true;
    _countdownTimer?.cancel();
    _avatarCycleTimer?.cancel();

    if (!mounted) return;

    final targetContext = context;
    final fee = widget.entryAmount.toDouble();
    final game = context.read<OnlineGameProvider>();
    final profile = context.read<ProfileProvider>();

    // 1. Emit leave_room (Keep socket active for instant next match join)
    if (game.roomCode.isNotEmpty) {
      game.leaveRoom(profile.userId);
    }

    // Pop back cleanly to Turbo / Previous screen
    Navigator.of(context).pop();

    // Show exact MATCH TIMED OUT Dialog (Screenshot 2) on return
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MatchTimedOutDialog.show(targetContext, fee);
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _avatarCycleTimer?.cancel();
    _arcAnimCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _formatAvatarUrl(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return '';
    if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
      return avatarUrl;
    }
    final cleanPath = avatarUrl.startsWith('/') ? avatarUrl.substring(1) : avatarUrl;
    return '${ApiUrls.baseUrl}$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<OnlineGameProvider>();
    final profile = context.watch<ProfileProvider>();

    // Check if game started from socket broadcast event (Single-push navigation guard)
    if (game.isGameStarted && !_isCancelled && !_isGameNavigated) {
      _isGameNavigated = true;
      _countdownTimer?.cancel();
      _avatarCycleTimer?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (_) => const OnlineLudoScreen()),
        );
      });
    }

    final numOtherSlots = widget.playerCount - 1;
    final otherPlayers = game.players.where((p) => !p.isLocalPlayer).toList();
    final localPlayer = game.localPlayer;
    final rawAvatar = localPlayer?.avatarUrl ?? profile.currentAvatarUrl;
    final formattedAvatarUrl = _formatAvatarUrl(rawAvatar);
    final userName = localPlayer?.name.isNotEmpty == true ? localPlayer!.name : profile.userName;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) {
        // System back gesture / back button completely disabled as requested
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF051336),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.2),
              radius: 1.5,
              colors: [Color(0xFF072159), Color(0xFF040F2D)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20), // Top spacing (No back button)

                const Spacer(),

                // ── Main Matching Content (YOU vs SEARCHING...) ────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ── YOU (Local Player Avatar with Animated Arc) ──
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RotationTransition(
                              turns: _arcAnimCtrl,
                              child: Container(
                                width: 90,
                                height: 90,
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFFF6500), Colors.transparent],
                                    stops: [0.0, 0.7, 1.0],
                                  ),
                                ),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF081B4B),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(50),
                                    child: formattedAvatarUrl.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: formattedAvatarUrl,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, __, ___) => _buildAvatarFallback(userName),
                                          )
                                        : _buildAvatarFallback(userName),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              constraints: const BoxConstraints(maxWidth: 120),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F265C),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFF1E3B8A)),
                              ),
                              child: Text(
                                userName.isNotEmpty ? userName : 'YOU',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                  fontFamily: 'Poppins',
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(width: 14),

                        // ── VS Badge ─────────────────────────────────────
                        const Text(
                          'VS',
                          style: TextStyle(
                            color: Color(0xFFFFC107),
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            fontFamily: 'Poppins',
                          ),
                        ),

                        const SizedBox(width: 14),

                        // ── SEARCHING OPPONENT SLOTS ─────────────────────
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(numOtherSlots, (index) {
                            final Player? matchedPlayer = index < otherPlayers.length ? otherPlayers[index] : null;

                            return Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: matchedPlayer != null
                                  ? _buildMatchedPlayer(matchedPlayer)
                                  : _buildSearchingOpponent(index),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                // ── SEARCHING FOR PLAYERS... Text ───────────────────────
                const Text(
                  'SEARCHING FOR PLAYERS...',
                  style: TextStyle(
                    color: Color(0xFF93C5FD),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.5,
                    fontFamily: 'Poppins',
                  ),
                ),

                const SizedBox(height: 20),

                // ── Countdown Timer Box: 13s ────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F265C),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.6), width: 1.5),
                  ),
                  child: Text(
                    '${_secondsRemaining}s',
                    style: const TextStyle(
                      color: Color(0xFFFFC107),
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'MATCH SEARCH OPENS IN',
                  style: TextStyle(
                    color: Color(0xFF60A5FA),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    fontFamily: 'Poppins',
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper: Avatar fallback when image is loading
  Widget _buildAvatarFallback(String name) {
    return Container(
      color: const Color(0xFF1E3B8A),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : 'Y',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  // Real Matched Player Slot UI
  Widget _buildMatchedPlayer(Player player) {
    final color = GameHelper.uiColorFromPlayerColor(player.color);
    final avatarUrl = _formatAvatarUrl(player.avatarUrl);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.2),
            border: Border.all(color: color, width: 3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: avatarUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: avatarUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _buildAvatarFallback(player.name),
                  )
                : _buildAvatarFallback(player.name),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0F265C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF1E3B8A)),
          ),
          child: Text(
            player.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Searching Opponent Slot UI (Fast Cycling assets/uiImage/avtaar/1.png to 7.png)
  Widget _buildSearchingOpponent(int slotIndex) {
    final avatarNumber = ((_currentAvatarIndex + slotIndex) % 7) + 1;
    final avatarAsset = 'assets/uiImage/avtaar/$avatarNumber.png';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 90,
          height: 90,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF3B82F6), width: 2.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withOpacity(0.3),
                blurRadius: 10,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Image.asset(
              avatarAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1E3B8A),
                child: const Icon(Icons.person_search_rounded, color: Color(0xFF60A5FA), size: 36),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0F265C),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF1E3B8A)),
          ),
          child: const Text(
            'SEARCHING...',
            style: TextStyle(
              color: Color(0xFF60A5FA),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      ],
    );
  }
}
