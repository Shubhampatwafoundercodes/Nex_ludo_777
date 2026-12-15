import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';

class TournamentView extends StatefulWidget {
  final VoidCallback? onBackTap;

  const TournamentView({
    super.key,
    this.onBackTap,
  });

  @override
  State<TournamentView> createState() => _TournamentViewState();
}

class _TournamentViewState extends State<TournamentView> {
  int _selectedTab = 2; // 0: LIVE, 1: UPCOMING, 2: COMPLETED (Default as per screenshot)

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        final coins = '₹${profile.walletAmount.toStringAsFixed(2)}';

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),

                // ── Top Bar Header (< Tournaments        [3.00]) ────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onBackTap,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Color(0xFF1B1C33),
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Tournaments",
                        style: TextStyle(
                          color: Color(0xFF1B1C33),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),

                      // Top Right Wallet Balance Pill
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(child: const WalletScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C5CE7),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            coins,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── Segmented Tab Switcher (LIVE | UPCOMING | COMPLETED) ──
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF1FA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _buildSubTab(0, "LIVE"),
                      _buildSubTab(1, "UPCOMING"),
                      _buildSubTab(2, "COMPLETED"),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Tab Content Area ─────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildEmptyStateCard(),
                        const SizedBox(height: 100), // Bottom padding for navbar overlay
                      ],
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

  Widget _buildSubTab(int index, String label) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF6C5CE7) : const Color(0xFF8E8EA9),
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    String emptyText;
    if (_selectedTab == 0) {
      emptyText = "NO LIVE TOURNAMENTS";
    } else if (_selectedTab == 1) {
      emptyText = "NO UPCOMING TOURNAMENTS";
    } else {
      emptyText = "NO COMPLETED TOURNAMENTS";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E6F2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Trophy Outline Icon
          const Icon(
            Icons.emoji_events_outlined,
            size: 64,
            color: Color(0xFFD2D8EA),
          ),
          const SizedBox(height: 16),
          Text(
            emptyText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF9EA3C1),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
