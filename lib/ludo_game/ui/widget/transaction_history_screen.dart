import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nex_ludo_777/ludo_game/ui/provider/profile_provider.dart';
import 'package:provider/provider.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchTransactionHistory(reset: true);
      }
    });
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent * 0.8) {
      context.read<ProfileProvider>().fetchTransactionHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'TRANSACTIONS',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [Color(0xFF1A1A35), Color(0xFF0F0F1E)],
          ),
        ),
        child: Consumer<ProfileProvider>(
          builder: (_, provider, __) {
            if (provider.txLoading && provider.transactionHistory == null) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFFFD700)));
            }

            final list = provider.transactionHistory?.transactions ?? [];

            if (list.isEmpty && !provider.txLoading) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              color: const Color(0xFFFFD700),
              onRefresh: () => context.read<ProfileProvider>().fetchTransactionHistory(reset: true),
              child: ListView.separated(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                itemCount: list.length + (provider.txHasMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  if (i == list.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(color: Color(0xFFFFD700), strokeWidth: 2),
                      ),
                    );
                  }

                  final tx = list[i];
                  return ModernTxCard(
                    title: tx.title ?? "Transaction",
                    subtitle: tx.subtitle ?? tx.transactionType ?? "Wallet Update",
                    amount: tx.amount?.toString() ?? "0",
                    amountType: tx.amountType ?? "amount",
                    time: tx.createdAt != null
                        ? DateFormat('dd MMM yyyy • hh:mm a').format(tx.createdAt!)
                        : "",
                    isCredit: tx.type == "credit" || tx.type == "win",
                    type: tx.type ?? "",
                    status: tx.status,
                    remark: tx.remark,
                    upiId: tx.upiId,
                    bankName: tx.bankName,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_rounded, size: 80, color: Colors.white.withOpacity(0.05)),
          const SizedBox(height: 16),
          Text(
            "NO RECENT ACTIVITY",
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ModernTxCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final String amountType;
  final String time;
  final String type;
  final String? status;
  final String? remark;
  final String? upiId;
  final String? bankName;
  final bool isCredit;

  const ModernTxCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountType,
    required this.time,
    required this.isCredit,
    required this.type,
    this.status,
    this.remark,
    this.upiId,
    this.bankName,
  });

  Color _getStatusColor(String? statusStr) {
    switch (statusStr?.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'rejected':
      case 'failed':
        return const Color(0xFFEF4444);
      case 'success':
      case 'completed':
      case 'approved':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF818CF8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCoin = amountType == "coins";
    final Color themeColor = isCoin
        ? const Color(0xFFFFD700)
        : (isCredit ? const Color(0xFF00FF88) : const Color(0xFFFF4B4B));
    final statusColor = _getStatusColor(status);
    final statusText = status?.toUpperCase() ?? '';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.03)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: themeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: themeColor.withOpacity(0.25)),
                  ),
                  child: Icon(_getIcon(type, status), color: themeColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        time,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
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
                    Text(
                      "${isCredit ? '+' : '-'} ₹$amount",
                      style: TextStyle(
                        color: themeColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    if (statusText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withOpacity(0.4)),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (remark != null && remark!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                ),
                child: Text(
                  'Remark: $remark',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String typeStr, String? statusStr) {
    if (statusStr?.toLowerCase() == 'rejected') return Icons.cancel_outlined;
    if (statusStr?.toLowerCase() == 'pending') return Icons.hourglass_top_rounded;

    switch (typeStr.toLowerCase()) {
      case 'win':
        return Icons.emoji_events_rounded;
      case 'lose':
      case 'loss':
        return Icons.close_rounded;
      case 'credit':
        return Icons.add_circle_outline_rounded;
      case 'debit':
        return Icons.remove_circle_outline_rounded;
      default:
        return Icons.account_balance_wallet_rounded;
    }
  }
}
