import 'package:flutter/material.dart';
import 'package:ludo_game/ludo_game/res/const_text.dart';


enum TxType { credit, debit, win, lose, entry }

class TxModel {
  final String title, subtitle, amount, time;
  final TxType type;
  const TxModel({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.time,
    required this.type,
  });
}

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState
    extends State<TransactionHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // TODO: Replace with actual API data
  final List<TxModel> _all = [
    TxModel(
      title: 'Game Win',
      subtitle: 'Ludo vs 3 players',
      amount: '+₹150',
      time: '2 hrs ago',
      type: TxType.win,
    ),
    TxModel(
      title: 'Game Entry',
      subtitle: 'Room: AB12CD',
      amount: '-₹50',
      time: '2 hrs ago',
      type: TxType.entry,
    ),
    TxModel(
      title: 'Added Money',
      subtitle: 'UPI Payment',
      amount: '+₹500',
      time: 'Yesterday',
      type: TxType.credit,
    ),
    TxModel(
      title: 'Game Loss',
      subtitle: 'Ludo vs 2 players',
      amount: '-₹100',
      time: 'Yesterday',
      type: TxType.lose,
    ),
    TxModel(
      title: 'Withdrawal',
      subtitle: 'Bank Transfer',
      amount: '-₹300',
      time: '3 days ago',
      type: TxType.debit,
    ),
  ];

  List<TxModel> get _filtered {
    if (_tabCtrl.index == 0) return _all;
    if (_tabCtrl.index == 1) {
      return _all
          .where((t) =>
      t.type == TxType.credit || t.type == TxType.win)
          .toList();
    }
    return _all
        .where((t) =>
    t.type == TxType.debit ||
        t.type == TxType.lose ||
        t.type == TxType.entry)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        title: const ConstText(
          text: '📋 Transactions',
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)]),
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800,fontFamily: "Poppins"),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Credits'),
                Tab(text: 'Debits'),
              ],
            ),
          ),
        ),
      ),
      body: _filtered.isEmpty
          ? _emptyState()
          : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: _filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _TxCard(tx: _filtered[i]),
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('📭', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        ConstText(
          text: 'No transactions found',
          color: Colors.white.withOpacity(0.35),
          fontSize: 14,
        ),
      ],
    ),
  );
}

// ── Transaction Card ──
class _TxCard extends StatelessWidget {
  final TxModel tx;
  const _TxCard({required this.tx});

  Color get _color {
    switch (tx.type) {
      case TxType.win:
      case TxType.credit:
        return const Color(0xFF4CAF50);
      case TxType.lose:
      case TxType.debit:
      case TxType.entry:
        return Colors.redAccent;
    }
  }

  String get _icon {
    switch (tx.type) {
      case TxType.win:    return '🏆';
      case TxType.lose:   return '💔';
      case TxType.credit: return '💰';
      case TxType.debit:  return '🏦';
      case TxType.entry:  return '🎮';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Row(
        children: [
          // Icon circle
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: _color.withOpacity(0.25)),
            ),
            child: Center(
              child: Text(_icon, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 14),
          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstText(
                  text: tx.title,
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 3),
                ConstText(
                  text: tx.subtitle,
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 12,
                ),
              ],
            ),
          ),
          // Amount + time
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ConstText(
                text: tx.amount,
                color: _color,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
              const SizedBox(height: 3),
              ConstText(
                text: tx.time,
                color: Colors.white.withOpacity(0.3),
                fontSize: 11,
              ),
            ],
          ),
        ],
      ),
    );
  }
}