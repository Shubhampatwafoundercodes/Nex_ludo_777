import 'package:flutter/material.dart';
import 'package:nex_ludo_777/ludo_game/shared_common_widget/common/smooth_page_route.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/add_cash_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/wallet/withdraw_money_screen.dart';
import 'package:nex_ludo_777/ludo_game/ui/widget/transaction_history_screen.dart';
import 'package:provider/provider.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        final coins = '₹${profile.walletAmount.toStringAsFixed(2)}';
        final walletAmount = profile.walletAmount.toStringAsFixed(2);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          appBar: AppBar(
            backgroundColor: const Color(0xFFFFC107),
            elevation: 0,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF130E2E),
                size: 20,
              ),
            ),
            title: const Text(
              "Wallet",
              style: TextStyle(
                color: Color(0xFF130E2E),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // ── Total Balance Hero Section ─────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: Text(
                    coins,
                    style: const TextStyle(
                      color: Color(0xFF130E2E),
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Divider(height: 1, color: Color(0xFFEEEEEE)),

                // ── Balances Breakdown Container ───────────────────────────
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    children: [
                      // 1. Cash Balance
                      _buildBalanceRow(
                        title: "Cash Balance",
                        value: walletAmount,
                        subtitle: "Deposit Balance",
                        actionWidget: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(child: const AddCashScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFC107),
                            foregroundColor: const Color(0xFF130E2E),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            "Add Cash",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      const Divider(height: 24, color: Color(0xFFF0F0F0)),

                      // 2. Cashback Balance
                      _buildBalanceRow(
                        title: "Cashback Balance",
                        value: "0",
                        subtitle: "Free tournament & promo rewards",
                        actionWidget: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE7F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            "Use in games",
                            style: TextStyle(
                              color: Color(0xFF6C5CE7),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const Divider(height: 24, color: Color(0xFFF0F0F0)),

                      // 3. Winnings
                      _buildBalanceRow(
                        title: "Winnings",
                        value: "0",
                        actionWidget: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(child: const WithdrawMoneyScreen()),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF6C5CE7),
                            side: const BorderSide(color: Color(0xFF6C5CE7), width: 1.2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          icon: const Icon(Icons.north_east_rounded, size: 14),
                          label: const Text(
                            "Withdraw",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      const Divider(height: 24, color: Color(0xFFF0F0F0)),

                      // 4. Bonus
                      _buildBalanceRow(
                        title: "Bonus",
                        value: coins,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Transaction History Item ───────────────────────────────
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TransactionHistoryScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    color: Colors.white,
                    child: Row(
                      children: [
                        const Text(
                          "Transaction History",
                          style: TextStyle(
                            color: Color(0xFF130E2E),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),

                        // TDS Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFB74D)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded, size: 12, color: Color(0xFFE65100)),
                              SizedBox(width: 2),
                              Text(
                                "TDS",
                                style: TextStyle(
                                  color: Color(0xFFE65100),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // PDF Badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEE),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE57373)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded, size: 12, color: Color(0xFFD32F2F)),
                              SizedBox(width: 2),
                              Text(
                                "PDF",
                                style: TextStyle(
                                  color: Color(0xFFD32F2F),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFFC4C8D8),
                          size: 16,
                        ),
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

  Widget _buildBalanceRow({
    required String title,
    required String value,
    String? subtitle,
    Widget? actionWidget,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF8E8EA9),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF130E2E),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFB0B0C5),
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
          if (actionWidget != null) actionWidget,
        ],
      ),
    );
  }
}
