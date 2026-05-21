import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/constant/enum/enum.dart';
import 'package:ludo_game/ludo_game/constant/model/player.dart';
import 'package:ludo_game/ludo_game/online/provider/online_game_provider.dart';
import 'package:ludo_game/ludo_game/online/ui/ludo_online_screen.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';
import 'package:ludo_game/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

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
  late final AnimationController _wheelCtrl;
  late final AnimationController _pulseCtrl;
  
  int _secondsRemaining = 30;
  Timer? _timer;
  
  final List<Player?> _matchedPlayers = [];
  bool _isGameStarting = false;

  final List<String> _searchingAvatars = [
    'assets/images/icon/p1.png',
    'assets/images/icon/p2.png',
    'assets/images/icon/p3.png',
    'assets/images/icon/p4.png',
  ];

  @override
  void initState() {
    super.initState();
    _wheelCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 2),
    )..repeat();
    
    _pulseCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    // Initial player (local)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileProvider>();
      setState(() {
        _matchedPlayers.add(
          Player.createOnline(
            id: profile.userId.toString(),
            name: profile.userName,
            color: PlayerColor.blue,
            socketId: 'local',
            myUserId: profile.userId.toString(),
            isLocalPlayer: true,
            isHost: true,
            avatarUrl: profile.currentAvatarUrl,
          )
        );
      });
      _startMatchmaking();
    });
  }

  void _startMatchmaking() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
        
        // Randomly "find" a player every few seconds
        if (_secondsRemaining % 7 == 0 && _matchedPlayers.length < widget.playerCount) {
          _addRandomPlayer();
        }
      } else {
        _timer?.cancel();
        _fillWithBots();
      }
    });
  }

  void _addRandomPlayer() {
    final names = ['LudoMaster', 'ProPlayer', 'NinjaDice', 'LuckyShot', 'Speedy'];
    final colors = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow];
    final availableColors = colors.where((c) => !_matchedPlayers.any((p) => p?.color == c)).toList();
    
    if (availableColors.isEmpty) return;

    setState(() {
      _matchedPlayers.add(
        Player.createOnline(
          id: 'random_${Random().nextInt(1000)}',
          name: names[Random().nextInt(names.length)],
          color: availableColors[Random().nextInt(availableColors.length)],
          socketId: 'remote',
          myUserId: 'remote',
          isLocalPlayer: false,
          avatarUrl: '', // Default
        )
      );
    });

    if (_matchedPlayers.length == widget.playerCount) {
      _timer?.cancel();
      _startGame();
    }
  }

  void _fillWithBots() {
    final colors = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow];
    final availableColors = colors.where((c) => !_matchedPlayers.any((p) => p?.color == c)).toList();

    for (var i = 0; i < availableColors.length && _matchedPlayers.length < widget.playerCount; i++) {
      _matchedPlayers.add(
        Player(
          id: 'bot_${Random().nextInt(1000)}',
          name: 'Bot ${i + 1}',
          color: availableColors[i],
          type: PlayerType.bot,
          isLocalPlayer: false,
          pieces: [], // Will be generated
          socketId: 'bot',
        )
      );
    }
    _startGame();
  }

  Future<void> _startGame() async {
    if (_isGameStarting) return;
    setState(() => _isGameStarting = true);
    
    await Future.delayed(const Duration(seconds: 2)); // Final suspense
    
    if (!mounted) return;
    
    // In a real online mode, we'd emit an event to the server here.
    // For this simulation/offline-online mix:
    // final game = context.read<OnlineGameProvider>();
    // We need to initialize the game state with these players.
    
    // Redirect to Game Screen
    // Note: You'll need to update OnlineGameProvider to accept these players 
    // or handle random matching properly in the backend.
    
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const OnlineLudoScreen()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _wheelCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFF16213E), Color(0xFF1A1A2E)],
            radius: 1.5,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const ConstText(
                text: "FINDING PLAYERS",
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFFD700),
                letterSpacing: 3,
              ),
              const SizedBox(height: 10),
              ConstText(
                text: "Matching for ₹${widget.entryAmount} match",
                color: Colors.white60,
                fontSize: 16,
              ),
              
              const Spacer(),

              // ── Search Animation Wheel ──
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer glow
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (context, child) => Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFFD700).withOpacity(0.15 * _pulseCtrl.value),
                              blurRadius: 50,
                              spreadRadius: 20 * _pulseCtrl.value,
                            )
                          ],
                        ),
                      ),
                    ),
                    
                    // Rotating wheel of avatars
                    RotationTransition(
                      turns: _wheelCtrl,
                      child: SizedBox(
                        width: 210,
                        height: 210,
                        child: Stack(
                          children: List.generate(12, (index) {
                            double angle = (index * 30) * pi / 180;
                            return Transform.translate(
                              offset: Offset(90 * cos(angle), 90 * sin(angle)),
                              child: Container(
                                width: 35,
                                height: 35,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 1),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.blue.withOpacity(0.2),
                                      blurRadius: 5,
                                    )
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/icon/p${(index % 4) + 1}.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    
                    // Rotating fast inner ring for more "scanning" feel
                    RotationTransition(
                      turns: Tween(begin: 1.0, end: 0.0).animate(_wheelCtrl),
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.3),
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const CircularProgressIndicator(
                          strokeWidth: 1,
                          valueColor: AlwaysStoppedAnimation(Color(0xFFFFD700)),
                        ),
                      ),
                    ),
                    
                    // Center Avatar (Local Player)
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFD700), width: 3),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)
                        ],
                      ),
                      child: ClipOval(
                        child: _matchedPlayers.isNotEmpty && _matchedPlayers[0]?.avatarUrl != null && _matchedPlayers[0]!.avatarUrl!.isNotEmpty
                          ? Image.network(_matchedPlayers[0]!.avatarUrl!, fit: BoxFit.cover)
                          : Image.asset('assets/images/icon/p1.png', fit: BoxFit.cover),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ── Matched Players Slots ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(widget.playerCount, (index) {
                    final player = index < _matchedPlayers.length ? _matchedPlayers[index] : null;
                    return _PlayerSlot(player: player);
                  }),
                ),
              ),

              const SizedBox(height: 50),
              
              // ── Timer ──
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, color: Color(0xFFFFD700), size: 20),
                    const SizedBox(width: 10),
                    ConstText(
                      text: "Searching: $_secondsRemaining s",
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerSlot extends StatelessWidget {
  final Player? player;

  const _PlayerSlot({this.player});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.05),
            border: Border.all(
              color: player != null ? Colors.green : Colors.white10,
              width: 2,
            ),
          ),
          child: player != null
            ? ClipOval(
                child: player!.avatarUrl != null && player!.avatarUrl!.isNotEmpty
                  ? Image.network(player!.avatarUrl!, fit: BoxFit.cover)
                  : Image.asset('assets/images/icon/p1.png', fit: BoxFit.cover),
              )
            : const Center(child: Icon(Icons.person, color: Colors.white10)),
        ),
        const SizedBox(height: 8),
        ConstText(
          text: player?.name ?? "Waiting...",
          fontSize: 10,
          color: player != null ? Colors.white : Colors.white24,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }
}
