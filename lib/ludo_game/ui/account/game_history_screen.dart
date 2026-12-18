import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nex_ludo_777/ludo_game/repo/auth_repo.dart';

class GameHistoryScreen extends StatefulWidget {
  const GameHistoryScreen({super.key});

  @override
  State<GameHistoryScreen> createState() => _GameHistoryScreenState();
}

class _GameHistoryScreenState extends State<GameHistoryScreen> {
  final AuthRepository _repo = AuthRepository();

  bool _isLoading = true;
  List<Map<String, dynamic>> _matches = [];
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchGameHistory();
  }

  Future<void> _fetchGameHistory() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final res = await _repo.getGameHistoryApi(limit: 20, offset: 0, status: "all");
      if (!mounted) return;

      if (res.isSuccess && res.data != null) {
        final dataMap = res.data is Map ? res.data['data'] ?? res.data : null;
        if (dataMap is Map && dataMap['matches'] is List) {
          final List rawMatches = dataMap['matches'] as List;
          _matches = rawMatches.map((m) => Map<String, dynamic>.from(m as Map)).toList();
        }
      } else {
        _errorMsg = res.message.isNotEmpty ? res.message : 'Failed to fetch game history';
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching game history: $e');
      _errorMsg = 'Error loading game history: $e';
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDateTime(String? raw) {
    if (raw == null || raw.isEmpty) return 'Recent';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E2640),
              size: 20,
            ),
          ),
        ),
        title: const Text(
          "Game History",
          style: TextStyle(
            color: Color(0xFF1E2640),
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchGameHistory,
        color: const Color(0xFF536DFE),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF536DFE)),
              )
            : _errorMsg != null
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(30),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            _errorMsg!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontFamily: 'Poppins'),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchGameHistory,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF536DFE)),
                            child: const Text('Retry', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  )
                : _matches.isEmpty
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEFF2FE),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.sports_esports_outlined,
                                  size: 48,
                                  color: Color(0xFF536DFE),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "NO GAME HISTORY YET",
                                style: TextStyle(
                                  color: Color(0xFF1E2640),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Play matches to view your game results and details here.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _matches.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final match = _matches[index];
                          final roomCode = match['room_code']?.toString() ?? '-';
                          final betAmount = match['bet_amount'] ?? 0;
                          final winAmount = match['win_amount'] ?? 0;
                          final resultStr = match['result']?.toString().toLowerCase() ?? '';
                          final isWin = resultStr == 'win' || resultStr == 'won';
                          final formattedDate = _formatDateTime(match['date_time']?.toString());

                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: isWin
                                        ? const Color(0xFFDCFCE7)
                                        : const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    isWin ? Icons.emoji_events_rounded : Icons.sports_esports_rounded,
                                    color: isWin ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Room #$roomCode',
                                        style: const TextStyle(
                                          color: Color(0xFF1E2640),
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        formattedDate,
                                        style: const TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 11,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isWin ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isWin ? 'WON' : 'LOSS',
                                        style: TextStyle(
                                          color: isWin ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isWin ? '+₹$winAmount' : 'Bet: ₹$betAmount',
                                      style: TextStyle(
                                        color: isWin ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
