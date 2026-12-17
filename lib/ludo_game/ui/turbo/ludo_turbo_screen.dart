import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_game_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/provider/online_lobby_provider.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/ludo_online_screen.dart';
import 'package:nex_ludo_777/ludo_game/online/ui/widget/online_matchmaking_screen.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';
import 'package:nex_ludo_777/ludo_game/repo/model/tournament_model.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/app_toast.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';

class LudoTurboScreen extends StatefulWidget {
  const LudoTurboScreen({super.key});

  @override
  State<LudoTurboScreen> createState() => _LudoTurboScreenState();
}

class _LudoTurboScreenState extends State<LudoTurboScreen> with SingleTickerProviderStateMixin {
  int _selectedFilter = 0; // 0: ALL, 1: 2P, 2: 4P
  Timer? _countdownTimer;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  late List<TournamentModel> _contests;

  @override
  void initState() {
    super.initState();
    _initDefaultContests();
    _fetchTournamentsFromApi();
    _startTimer();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _initDefaultContests() {
    _contests = [
      TournamentModel.fromJson({
        'id': 1,
        'title': 'TURBO',
        'type': '2P',
        'players': 1,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': 'FREE',
        'entry_fee': 0,
        'timer': 56,
        'waiting_time': 30,
      }),
      TournamentModel.fromJson({
        'id': 2,
        'title': 'TURBO',
        'type': '2P',
        'players': 1,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': '5',
        'entry_fee': 3,
        'timer': 126,
        'waiting_time': 30,
      }),
      TournamentModel.fromJson({
        'id': 3,
        'title': 'TURBO',
        'type': '2P',
        'players': 5,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': '18',
        'entry_fee': 10,
        'timer': 50,
        'waiting_time': 30,
      }),
      TournamentModel.fromJson({
        'id': 4,
        'title': 'TURBO',
        'type': '2P',
        'players': 2,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': '45',
        'entry_fee': 25,
        'timer': 177,
        'waiting_time': 30,
      }),
      TournamentModel.fromJson({
        'id': 5,
        'title': 'TURBO',
        'type': '2P',
        'players': 8,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': '90',
        'entry_fee': 50,
        'timer': 95,
        'waiting_time': 30,
      }),
      TournamentModel.fromJson({
        'id': 6,
        'title': 'TURBO',
        'type': '2P',
        'players': 12,
        'max_players': 2,
        'mode': 'TURBO',
        'prize_pool': '180',
        'entry_fee': 100,
        'timer': 215,
        'waiting_time': 30,
      }),
    ];
  }

  Future<void> _fetchTournamentsFromApi() async {
    try {
      final response = await AuthRepository().getTournamentsApi(type: '2P');
      if (response.isSuccess && response.data != null) {
        final list = response.data is List
            ? response.data as List
            : (response.data is Map && response.data['data'] is List)
                ? response.data['data'] as List
                : [];

        if (list.isNotEmpty) {
          final parsed = list
              .map((e) => TournamentModel.fromJson(e as Map<String, dynamic>))
              .toList();

          if (mounted) {
            setState(() {
              _contests = parsed;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('fetchTournaments error: $e');
    }
  }

  void _startTimer() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        for (var contest in _contests) {
          if (contest.secondsLeft > 0) {
            contest.secondsLeft--;
          } else {
            contest.secondsLeft = 120 + (contest.entryFee * 5) % 90;
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '${minutes}m ${seconds}s';
  }

  bool _isNavigating = false;

  void _safeNavigate(VoidCallback action) {
    if (_isNavigating) return;
    _isNavigating = true;
    action();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _isNavigating = false;
    });
  }

  void _handleEntryTap(TournamentModel contest) {
    final lobbyProvider = context.read<OnlineLobbyProvider>();
    if (lobbyProvider.isLoading || _isNavigating) return;

    final profile = context.read<ProfileProvider>();

    // ── ACTIVE MATCH PROTECTION: Alert user if match is already running ──
    if (profile.hasActiveMatch && profile.activeMatchRoomCode != null) {
      _showActiveMatchRejoinDialog(profile.activeMatchRoomCode!);
      return;
    }

    final walletAmount = profile.walletAmount;

    if (contest.entryFee > 0 && walletAmount < contest.entryFee) {
      AppToast.showError(
        context,
        'Insufficient wallet balance (₹${walletAmount.toStringAsFixed(0)}). Please add cash to join ₹${contest.entryFeeLabel} match.',
      );
      return;
    }

    _safeNavigate(() async {
      final gameProvider = context.read<OnlineGameProvider>();

      final roomCode = await lobbyProvider.joinMatchmakingProcess(
        context: context,
        tournamentId: contest.id,
        playerId: profile.userId,
        gameProvider: gameProvider,
      );

      if (roomCode != null && mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OnlineMatchmakingScreen(
              playerCount: contest.maxPlayers,
              entryAmount: contest.entryFee,
            ),
          ),
        );
      }
    });
  }

  void _showActiveMatchRejoinDialog(String roomCode) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFEEF2FF),
                  ),
                  child: const Icon(
                    Icons.sports_esports_rounded,
                    color: Color(0xFF4F46E5),
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'MATCH IN PROGRESS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'You already have an active match running in Room #$roomCode. Would you like to rejoin it?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                    height: 1.4,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 22),

                // REJOIN MATCH Button
                GestureDetector(
                  onTap: () {
                    Navigator.pop(dialogCtx);
                    _rejoinActiveRoom(roomCode);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6366F1).withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'REJOIN MATCH',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _rejoinActiveRoom(String roomCode) {
    _safeNavigate(() {
      final gameProvider = context.read<OnlineGameProvider>();
      final profile = context.read<ProfileProvider>();

      AppToast.showSuccess(context, 'Rejoining ongoing match...');

      gameProvider.init();
      gameProvider.joinRoom(roomCode: roomCode, playerId: profile.userId);

      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => const OnlineLudoScreen()),
      );
    });
  }

  void _openWallet() {
    Navigator.push(
      context,
      SmoothPageRoute(child: const WalletScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final isLobbyLoading = context.watch<OnlineLobbyProvider>().isLoading;
    final walletDisplay = '₹${profile.walletAmount.toStringAsFixed(2)}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ── Top Header Bar ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      // Back Arrow Button
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF5E35B1),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),

                      // Title: Nexus Ludo
                      const Text(
                        'Nexus Ludo',
                        style: TextStyle(
                          color: Color(0xFF1F1C38),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),

                      const Spacer(),

                      // Colorful 4-Squares App Grid Icon
                      Container(
                        width: 32,
                        height: 32,
                        padding: const EdgeInsets.all(4),
                        child: GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 3,
                          crossAxisSpacing: 3,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            Container(decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(3))),
                            Container(decoration: BoxDecoration(color: const Color(0xFF22C55E), borderRadius: BorderRadius.circular(3))),
                            Container(decoration: BoxDecoration(color: const Color(0xFFEF4444), borderRadius: BorderRadius.circular(3))),
                            Container(decoration: BoxDecoration(color: const Color(0xFFEAB308), borderRadius: BorderRadius.circular(3))),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Wallet Balance Capsule
                      GestureDetector(
                        onTap: _openWallet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4A148C),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4A148C).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            walletDisplay,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Filter Bar (ALL, 2P, 4P) ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        _buildFilterTab(label: 'ALL', index: 0),
                        _buildFilterTab(label: '2P', index: 1, isHot: true),
                        _buildFilterTab(
                          label: '4P',
                          index: 2,
                          isMaintenance: true,
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Section Title Row: TURBO MATCHES
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 22, 20, 10),
                  child: Row(
                    children: [
                      Text(
                        'TURBO MATCHES',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 1.2,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Body Area: Match Cards List or 4P Under Maintenance ──
                Expanded(
                  child: _selectedFilter == 2
                      ? _buildUnderMaintenanceView()
                      : RefreshIndicator(
                          onRefresh: _fetchTournamentsFromApi,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                            itemCount: _contests.length,
                            itemBuilder: (context, index) {
                              return _buildContestCard(_contests[index]);
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),

          // ── Industry-Level Loading Overlay & Pointer Lock ─────────────────
          if (isLobbyLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.6),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1647),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.4), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        CupertinoActivityIndicator(
                          radius: 18,
                          color: Color(0xFFFFD700),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'JOINING MATCH...',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Connecting to matchmaking server...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Filter Tab Item Builder ─────────────────────────────────────────
  Widget _buildFilterTab({
    required String label,
    required int index,
    bool isHot = false,
    bool isMaintenance = false,
  }) {
    final isSelected = _selectedFilter == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = index;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.black : const Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
              if (isHot) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF3D00), Color(0xFFFF9100)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🔥', style: TextStyle(fontSize: 9)),
                      SizedBox(width: 2),
                      Text(
                        'HOT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (isMaintenance) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAB308),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.build_rounded,
                    size: 10,
                    color: Colors.black,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── 4P Under Maintenance View ──────────────────────────────────────
  Widget _buildUnderMaintenanceView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFDE68A)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Maintenance Animated Icon
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFEF3C7),
                    border: Border.all(color: const Color(0xFFFCD34D), width: 2),
                  ),
                  child: const Icon(
                    Icons.engineering_rounded,
                    size: 42,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              const Text(
                '4 PLAYERS UNDER MAINTENANCE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF92400E),
                  letterSpacing: 0.5,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 10),

              // Description
              const Text(
                '4-Player Turbo matches are currently undergoing scheduled maintenance for speed & server optimizations.\n\nPlease play 2-Player Turbo matches in the meantime!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF78350F),
                  height: 1.5,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 24),

              // Switch to 2P button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedFilter = 0; // Switch to ALL/2P
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00C853), Color(0xFF00E676)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C853).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'PLAY 2-PLAYER TURBO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Single Contest Card Widget ─────────────────────────────────────
  Widget _buildContestCard(TournamentModel contest) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header Row ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F4F9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 4),
                Text(
                  '${contest.joinedCount}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                    fontFamily: 'Poppins',
                  ),
                ),
                const Spacer(),
                Text(
                  '${contest.maxPlayers} PLAYERS • ${contest.winnersCount} WINNER',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    letterSpacing: 0.5,
                    fontFamily: 'Poppins',
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (contest.isHot) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF3D00), Color(0xFFFF9100)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🔥', style: TextStyle(fontSize: 10)),
                            SizedBox(width: 2),
                            Text(
                              'HOT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Text(
                      'TURBO ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF1E1B4B),
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE0F2FE),
                        border: Border.all(color: const Color(0xFF7DD3FC)),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        size: 13,
                        color: Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Details Row (Prize Pool, Timer, Entry) ────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // PRIZE POOL Column
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'PRIZE POOL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.5,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF1FD),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              contest.prizePoolLabel,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E293B),
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // COUNTDOWN TIMER Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFD6D6)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 15,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTimer(contest.secondsLeft),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFDC2626),
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),

                // ENTRY Column
                Expanded(
                  child: Column(
                    children: [
                      const Text(
                        'ENTRY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.5,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => _handleEntryTap(contest),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00C853).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            contest.entryFeeLabel,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
